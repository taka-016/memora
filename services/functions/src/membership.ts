import { createHash, randomUUID } from 'node:crypto';
import type { Auth } from 'firebase-admin/auth';
import type {
  DocumentReference, DocumentSnapshot, Firestore, Transaction,
} from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';

const LOCK_DURATION_MS = 120_000;

export type Caller = { uid: string; token: { email_verified?: boolean; email?: string } } | undefined;
export type Input = {
  operationId: string;
  targetId: string;
  changes: Record<string, unknown>;
  expectedVersion?: number;
};

export type Plan = {
  invitationCode?: string;
  targetId: string;
  changes: { uid: string; add?: string[]; remove?: string[] }[];
  write(tx: Transaction): void;
};

export type Action = {
  name: string;
  versionedCollection?: 'groups' | 'members';
  authorizeAndPlan(context: {
    uid: string;
    input: Input;
    tx: Transaction;
    target?: DocumentSnapshot;
  }): Promise<Plan>;
};

export function verifiedUid(caller: Caller) {
  if (!caller?.uid) throw new HttpsError('unauthenticated', 'ログインしてください。');
  if (caller.token.email_verified !== true) {
    throw new HttpsError('permission-denied', 'メール確認が必要です。');
  }
  return caller.uid;
}

export function checkId(id: string) {
  if (typeof id !== 'string' || !id.trim() || id.includes('/') ||
    /^\.{1,2}$|^__.*__$/.test(id) || Buffer.byteLength(id) > 1500) {
    throw new HttpsError('invalid-argument', 'IDが不正です。');
  }
}

function digest(...values: unknown[]) {
  const json = JSON.stringify(values, (_, value) =>
    value && typeof value === 'object' && !Array.isArray(value)
      ? Object.fromEntries(Object.keys(value).sort().map(key => [key, value[key]]))
      : value);
  return createHash('sha256').update(json).digest('hex');
}

type Operation = {
  invitationCode?: string;
  operationId: string;
  targetId: string;
  fingerprint: string;
  uids: string[];
};

export class Membership {
  constructor(
    private db: Firestore,
    private auth: Pick<Auth, 'getUser' | 'setCustomUserClaims'>,
  ) { }

  private operation(uid: string, id: string) {
    checkId(id);
    return this.db.collection('membership_operations').doc(digest(uid, id));
  }

  private pending(operation: DocumentReference, uid: string) {
    return this.db.collection('pending_membership_updates').doc(digest(operation.id, uid));
  }

  private async groups(tx: Transaction, uid: string) {
    const members = await tx.get(this.db.collection('members').where('accountId', '==', uid));
    const ids = new Set<string>();
    for (const member of members.docs) {
      const links = await tx.get(this.db.collection('group_members').where('memberId', '==', member.id));
      for (const link of links.docs) ids.add(link.get('groupId'));
    }
    if (!ids.size) return new Set<string>();
    const groups = await tx.getAll(...Array.from(ids, id => this.db.collection('groups').doc(id)));
    return new Set(groups.filter(group => group.exists).map(group => group.id));
  }

  private async claims(uid: string, ids: Set<string>) {
    const user = await this.auth.getUser(uid);
    const claims = { ...user.customClaims, groupIds: [...ids].sort() };
    if (Buffer.byteLength(JSON.stringify(claims)) > 1000) {
      throw new HttpsError('resource-exhausted', '所属の反映に必要な容量が上限を超えます。');
    }
    return claims;
  }

  private async affected(tx: Transaction, plan: Plan) {
    const updates = new Map<string, { before: Set<string>; ids: Set<string> }>();
    for (const { uid, add, remove } of plan.changes) {
      if (!uid) continue;
      let update = updates.get(uid);
      if (!update) {
        const before = await this.groups(tx, uid);
        update = { before, ids: new Set(before) };
        updates.set(uid, update);
      }
      for (const id of remove ?? []) update.ids.delete(id);
      for (const id of add ?? []) update.ids.add(id);
    }
    const affected: string[] = [];
    for (const [uid, { before, ids }] of updates) {
      if (ids.size === before.size && [...ids].every(id => before.has(id))) continue;
      await this.claims(uid, ids);
      affected.push(uid);
    }
    return affected;
  }

  async save(caller: Caller, input: Input, action: Action) {
    const uid = verifiedUid(caller);
    const ref = this.operation(uid, input?.operationId);
    checkId(input.targetId);
    if (!input.changes || typeof input.changes !== 'object' || Array.isArray(input.changes) ||
      (action.versionedCollection && (!Number.isSafeInteger(input.expectedVersion) ||
        (input.expectedVersion ?? 0) < 1))) {
      throw new HttpsError('invalid-argument', '変更内容または期待バージョンが不正です。');
    }
    const fingerprint = digest(action.name, input);
    const operation = await this.db.runTransaction(async tx => {
      const previous = (await tx.get(ref)).data() as Operation | undefined;
      if (previous) {
        if (previous.fingerprint !== fingerprint) {
          throw new HttpsError('already-exists', '別の要求で使用済みの操作IDです。');
        }
        return previous;
      }
      const target = action.versionedCollection
        ? await tx.get(this.db.collection(action.versionedCollection).doc(input.targetId))
        : undefined;
      if (target && (!target.exists || target.get('version') !== input.expectedVersion)) {
        throw new HttpsError('aborted', '対象が変更されています。');
      }
      const plan = await action.authorizeAndPlan({ uid, input, tx, target });
      const uids = await this.affected(tx, plan);
      const saved = { ...(plan.invitationCode ? { invitationCode: plan.invitationCode } : {}), operationId: input.operationId, targetId: plan.targetId, fingerprint, uids };
      plan.write(tx);
      tx.create(ref, saved);
      for (const account of uids) {
        tx.create(this.pending(ref, account), { operationId: input.operationId, uid: account });
      }
      return saved;
    });

    await Promise.allSettled(operation.uids.map(account => this.apply(this.pending(ref, account))));
    try {
      return await this.status(uid, ref, operation);
    } catch {
      return { operationId: operation.operationId, targetId: operation.targetId, status: 'pending' };
    }
  }

  async result(caller: Caller, input: { operationId: string }) {
    const uid = verifiedUid(caller);
    const ref = this.operation(uid, input?.operationId);
    const operation = (await ref.get()).data() as Operation | undefined;
    if (!operation) throw new HttpsError('not-found', '操作が見つかりません。');
    return this.status(uid, ref, operation);
  }

  private async status(uid: string, ref: DocumentReference, operation: Operation) {
    const { operationId, targetId, uids } = operation;
    const pending = uids.length && (await this.db.getAll(...uids.map(id => this.pending(ref, id))))
      .some(doc => doc.exists);
    if (pending) return { operationId, targetId, status: 'pending' };
    const result = { ...(operation.invitationCode ? { invitationCode: operation.invitationCode } : {}), operationId, targetId, status: 'completed' };
    if (!uids.includes(uid)) return result;
    const user = await this.auth.getUser(uid);
    return { ...result, groupIds: user.customClaims?.groupIds };
  }

  async apply(ref: DocumentReference) {
    const owner = randomUUID();
    const update = await this.db.runTransaction(async tx => {
      const pending = await tx.get(ref);
      if (!pending.exists) return;
      const uid: string = pending.get('uid');
      const lock = this.db.collection('membership_update_locks').doc(uid);
      if ((await tx.get(lock)).get('expiresAt') > Date.now()) {
        throw new Error('所属を反映中です。');
      }
      tx.set(lock, { owner, expiresAt: Date.now() + LOCK_DURATION_MS });
      return { uid, operationId: pending.get('operationId') };
    });
    if (!update) return;
    const { uid } = update;
    const lock = this.db.collection('membership_update_locks').doc(uid);
    let success = false;
    try {
      const ids = await this.db.runTransaction(tx => this.groups(tx, uid));
      const claims = await this.claims(uid, ids);
      await this.db.runTransaction(async tx => {
        const lease = await tx.get(lock);
        if (lease.get('owner') !== owner || lease.get('expiresAt') <= Date.now()) {
          throw new Error('排他期限が切れました。');
        }
        tx.update(lock, { expiresAt: Date.now() + LOCK_DURATION_MS });
      });
      await this.auth.setCustomUserClaims(uid, claims);
      success = true;
    } finally {
      const released = await this.db.runTransaction(async tx => {
        if ((await tx.get(lock)).get('owner') !== owner) {
          // 新しい処理が完了した後に古い反映が届いた場合も再計算する。
          if (!(await tx.get(ref)).exists) tx.create(ref, update);
          return false;
        }
        if (success) tx.delete(ref);
        tx.delete(lock);
        return true;
      });
      if (!released) throw new Error('所属の再反映が必要です。');
    }
  }

  async retryPending() {
    const pending = await this.db.collection('pending_membership_updates').get();
    let failures = 0;
    for (const doc of pending.docs) {
      try {
        await this.apply(doc.ref);
      } catch {
        failures++;
      }
    }
    if (failures) throw new Error(`未反映が${failures}件あります。`);
  }
}
