import { randomUUID } from 'node:crypto';
import {
  DocumentData, DocumentReference, DocumentSnapshot, FieldValue, Firestore, Timestamp, Transaction,
} from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { Action, Caller, checkId, Input, Membership, Plan, verifiedUid } from './membership';

const INVITATION_DURATION_MS = 24 * 60 * 60 * 1000;

type Context = Parameters<Action['authorizeAndPlan']>[0];
const created = () => ({ createdAt: FieldValue.serverTimestamp(), updatedAt: FieldValue.serverTimestamp() });
const updated = (doc: DocumentSnapshot) => ({
  version: doc.get('version') + 1, updatedAt: FieldValue.serverTimestamp(),
});

function requireAccess(ok: unknown): asserts ok {
  if (!ok) throw new HttpsError('permission-denied', 'この操作は許可されていません。');
}

function valid(ok: unknown): asserts ok {
  if (!ok) throw new HttpsError('invalid-argument', '入力内容を確認してください。');
}

function entityId(id: string) {
  checkId(id);
  valid(!id.includes(':'));
  return id;
}

function publicFields(data: DocumentData, loginEmail?: string) {
  const { displayName, birthday = null, gender = null } = data;
  valid(typeof displayName === 'string' && displayName.trim());
  const name = displayName.trim().toLowerCase();
  valid(name !== loginEmail?.trim().toLowerCase() && name !== data.email?.trim().toLowerCase());
  return { displayName, birthday, gender };
}

function memberFields(changes: DocumentData) {
  const fields = ['displayName', 'email', 'phoneNumber', 'gender', 'type',
    'firstName', 'lastName', 'kanjiFirstName', 'kanjiLastName',
    'hiraganaFirstName', 'hiraganaLastName'];
  const data: DocumentData = {};
  for (const [key, value] of Object.entries(changes)) {
    if (key === 'birthday') {
      valid(value === null || (Number.isSafeInteger(value) && value >= -62135596800000 && value < 253402300800000));
      data[key] = value === null ? null : Timestamp.fromMillis(value);
    } else {
      valid(fields.includes(key) && (value === null || typeof value === 'string'));
      data[key] = value;
    }
  }
  return data;
}

function detail(member: DocumentSnapshot) {
  const { createdAt, updatedAt, birthday, ...fields } = member.data()!;
  return { ...fields, id: member.id, birthday: birthday?.toMillis() ?? null };
}

export class Management {
  constructor(private db: Firestore, private membership: Membership) {}

  private async self(tx: Transaction, uid: string) {
    const result = await tx.get(this.db.collection('members').where('accountId', '==', uid));
    requireAccess(result.size === 1);
    return result.docs[0].id;
  }

  private async links(tx: Transaction, field: 'memberId' | 'groupId', id: string) {
    return (await tx.get(this.db.collection('group_members').where(field, '==', id))).docs;
  }

  private async canManage(tx: Transaction, self: string, member: DocumentSnapshot) {
    requireAccess(member.exists);
    if (member.id === self || member.get('ownerId') === self) return;
    for (const link of await this.links(tx, 'memberId', member.id)) {
      const id = link.get('groupId');
      const group = await tx.get(this.db.collection('groups').doc(id));
      if (!group.exists) continue;
      if (group.get('ownerId') === self) return;
      const admin = await tx.get(this.db.collection('group_members').doc(id + ':' + self));
      if (admin.get('isAdministrator') === true) return;
    }
    requireAccess(false);
  }

  async read(caller: Caller, id?: string) {
    const uid = verifiedUid(caller);
    return this.db.runTransaction(async tx => {
      const self = await this.self(tx, uid);
      const members = this.db.collection('members');
      if (id === undefined) {
        return (await tx.get(members.where('ownerId', '==', self))).docs.map(detail);
      }
      const member = await tx.get(members.doc(entityId(id)));
      await this.canManage(tx, self, member);
      return detail(member);
    });
  }

  private async registration(tx: Transaction, uid: string) {
    const ref = this.db.collection('member_account_registrations').doc(uid);
    if ((await tx.get(ref)).exists ||
        !(await tx.get(this.db.collection('members').where('accountId', '==', uid))).empty) {
      throw new HttpsError('already-exists', '本人登録済みです。');
    }
    return ref;
  }

  private async unused(tx: Transaction, collection: 'groups' | 'members', id: string) {
    const ref = this.db.collection(collection).doc(entityId(id));
    if ((await tx.get(ref)).exists || (await tx.get(this.db.collection('deleted_' + collection).doc(id))).exists) {
      throw new HttpsError('already-exists', '使用済みのIDです。');
    }
    return ref;
  }

  private async member({ tx, uid, input, target }: Context, register: boolean, loginEmail?: string): Promise<Plan> {
    const { targetId, changes } = input;
    const fields = memberFields(changes);
    if (!target) {
      const ref = await this.unused(tx, 'members', targetId);
      const registration = register ? await this.registration(tx, uid) : null;
      const ownerId = register ? null : await this.self(tx, uid);
      publicFields(fields, loginEmail);
      return { targetId, changes: [], write(tx) {
        if (registration) tx.create(registration, created());
        tx.create(ref, { ...fields, ownerId, accountId: register ? uid : null, version: 1, ...created() });
      }};
    }
    await this.canManage(tx, await this.self(tx, uid), target);
    const display = publicFields({ ...target.data(), ...fields });
    const links = await this.links(tx, 'memberId', targetId);
    return { targetId, changes: [], write(tx) {
      tx.update(target.ref, { ...fields, ...updated(target) });
      for (const link of links) tx.update(link.ref, { ...display, updatedAt: FieldValue.serverTimestamp() });
    }};
  }

  private async deleteMember({ tx, uid, target }: Context): Promise<Plan> {
    const member = target!;
    requireAccess(member.get('ownerId') === await this.self(tx, uid));
    const targetId = member.id;
    const account = member.get('accountId');
    const links = await this.links(tx, 'memberId', targetId);
    const remove = links.map(link => link.get('groupId'));
    return { targetId, changes: account ? [{ uid: account, remove }] : [], write: tx => {
      tx.create(this.db.collection('deleted_members').doc(targetId), member.data()!);
      tx.delete(member.ref);
      if (account) tx.delete(this.db.collection('member_account_registrations').doc(account));
      for (const link of links) tx.update(link.ref, {
        displayName: FieldValue.delete(), birthday: FieldValue.delete(), gender: FieldValue.delete(),
        updatedAt: FieldValue.serverTimestamp(),
      });
    }};
  }

  private invitations(id: string) {
    return this.db.collection('member_invitations').where('inviteeId', '==', id);
  }

  async issue(caller: Caller, input: Input) {
    const code = randomUUID().replaceAll('-', '');
    const result = await this.membership.save(caller, input, {
      name: 'issueInvitation',
      authorizeAndPlan: async ({ tx, uid }) => {
        const inviterId = await this.self(tx, uid);
        const inviteeId = entityId(input.targetId);
        const member = await tx.get(this.db.collection('members').doc(inviteeId));
        requireAccess(inviteeId !== inviterId && member.get('ownerId') === inviterId && !member.get('accountId'));
        const old = await tx.get(this.invitations(inviteeId));
        return { invitationCode: code, targetId: inviteeId, changes: [], write: tx => {
          for (const doc of old.docs) tx.delete(doc.ref);
          tx.create(this.db.collection('member_invitations').doc(code), {
            inviterId, inviteeId, invitationCode: code, version: 1, ...created(),
          });
        }};
      },
    });
    return this.db.runTransaction(async tx => {
      const self = await this.self(tx, verifiedUid(caller));
      const current = (await tx.get(this.invitations(result.targetId))).docs[0];
      requireAccess(current && current.get('inviterId') === self);
      return { ...result, invitationCode: current.id };
    });
  }

  private async accept({ tx, uid, input }: Context): Promise<Plan> {
    const code = input.changes.invitationCode;
    valid(typeof code === 'string' && /^[a-f0-9]{32}$/.test(code));
    const invitation = await tx.get(this.db.collection('member_invitations').doc(code));
    const issued = invitation.get('updatedAt') ?? invitation.get('createdAt');
    requireAccess(issued instanceof Timestamp && Date.now() - issued.toMillis() <= INVITATION_DURATION_MS &&
      invitation.get('invitationCode') === code);
    const targetId = invitation.get('inviteeId');
    const member = await tx.get(this.db.collection('members').doc(targetId));
    requireAccess(member.exists && !member.get('accountId') &&
      member.get('ownerId') === invitation.get('inviterId'));
    const registration = await this.registration(tx, uid);
    const invitations = await tx.get(this.invitations(targetId));
    const add = [];
    for (const link of await this.links(tx, 'memberId', targetId)) {
      const id = link.get('groupId');
      if ((await tx.get(this.db.collection('groups').doc(id))).exists) add.push(id);
    }
    return { targetId, changes: [{ uid, add }], write(tx) {
      tx.create(registration, created());
      tx.update(member.ref, { accountId: uid, ...updated(member) });
      for (const doc of invitations.docs) tx.delete(doc.ref);
    }};
  }

  private async group({ tx, uid, input, target }: Context, deleting: boolean): Promise<Plan> {
    const self = await this.self(tx, uid);
    const id = entityId(input.targetId);
    const ref = target?.ref ?? await this.unused(tx, 'groups', id);
    const links = await this.links(tx, 'groupId', id);
    const before = new Map(links.map(link => [link.get('memberId') as string, link]));
    const ownerId = target ? target.get('ownerId') : self;
    requireAccess(ownerId === self || before.get(self)?.get('isAdministrator') === true);
    const changes: Plan['changes'] = [];
    const members = this.db.collection('members');
    const remove = async (memberId: string) => {
      const member = await tx.get(members.doc(memberId));
      const account = member.get('accountId');
      if (account) changes.push({ uid: account, remove: [id] });
      return member.exists;
    };
    if (deleting) {
      for (const memberId of before.keys()) await remove(memberId);
      return { targetId: id, changes, write: tx => {
        tx.create(this.db.collection('deleted_groups').doc(id), target!.data()!);
        tx.delete(ref);
      }};
    }
    const data = input.changes;
    const { name, memo = null, color, textColor = null } = data;
    valid(typeof name === 'string' && name.trim() && (memo === null || typeof memo === 'string'));
    valid(data.ownerId === undefined || data.ownerId === ownerId);
    validColors(color, textColor);
    valid(Array.isArray(data.members));
    const rows = [...data.members];
    if (!target && !rows.some(row => row?.memberId === self)) {
      rows.push({ memberId: self, color: '#2196F3', isAdministrator: false });
    }
    const after = new Map<string, DocumentData>();
    for (const row of rows) {
      const memberId = entityId(row?.memberId);
      valid(!after.has(memberId) && typeof row.isAdministrator === 'boolean');
      validColors(row.color, row.textColor);
      const member = await tx.get(members.doc(memberId));
      requireAccess(member.exists);
      if (!before.has(memberId)) {
        await this.canManage(tx, self, member);
        const account = member.get('accountId');
        if (account) changes.push({ uid: account, add: [id] });
      }
      after.set(memberId, {
        memberId, groupId: id, isAdministrator: row.isAdministrator,
        color: row.color, textColor: row.textColor ?? null, orderIndex: after.size,
        ...publicFields(member.data()!),
      });
    }
    const removed: DocumentReference[] = [];
    for (const [memberId, link] of before) {
      if (!after.has(memberId) && await remove(memberId)) {
        requireAccess(memberId !== ownerId);
        removed.push(link.ref);
      }
    }
    const group = { ownerId, name, memo, color, textColor };
    return { targetId: id, changes, write: tx => {
      if (target) tx.update(ref, { ...group, ...updated(target) });
      else tx.create(ref, { ...group, version: 1, ...created() });
      for (const link of removed) tx.delete(link);
      for (const [memberId, fields] of after) {
        const old = before.get(memberId);
        if (old) tx.update(old.ref, { ...fields, updatedAt: FieldValue.serverTimestamp() });
        else tx.create(this.db.collection('group_members').doc(id + ':' + memberId), { ...fields, ...created() });
      }
    }};
  }

  save(caller: Caller, input: Input, name: 'registerMember' | 'saveMember' | 'deleteMember' |
    'acceptInvitation' | 'createGroup' | 'updateGroup' | 'deleteGroup') {
    const actions: Record<typeof name, Omit<Action, 'name'>> = {
      registerMember: { authorizeAndPlan: ctx => this.member(ctx, true, caller?.token.email) },
      saveMember: {
        versionedCollection: input?.expectedVersion === undefined ? undefined : 'members',
        authorizeAndPlan: ctx => this.member(ctx, false),
      },
      deleteMember: { versionedCollection: 'members', authorizeAndPlan: ctx => this.deleteMember(ctx) },
      acceptInvitation: { authorizeAndPlan: ctx => this.accept(ctx) },
      createGroup: { authorizeAndPlan: ctx => this.group(ctx, false) },
      updateGroup: { versionedCollection: 'groups', authorizeAndPlan: ctx => this.group(ctx, false) },
      deleteGroup: { versionedCollection: 'groups', authorizeAndPlan: ctx => this.group(ctx, true) },
    };
    return this.membership.save(caller, input, { name, ...actions[name] });
  }
}

function validColors(color: unknown, textColor: unknown) {
  const hex = (value: unknown) => typeof value === 'string' && /^#[0-9a-fA-F]{6}$/.test(value);
  valid(hex(color) && (textColor == null || hex(textColor)));
}
