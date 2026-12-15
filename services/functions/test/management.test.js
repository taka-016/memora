const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const { randomUUID } = require('node:crypto');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getAuth } = require('firebase-admin/auth');

assert.ok(process.env.FIRESTORE_EMULATOR_HOST && process.env.FIREBASE_AUTH_EMULATOR_HOST);
const app = initializeApp({ projectId: 'demo-membership' });
const db = getFirestore(app);
const auth = getAuth(app);
const functions = require('../dist/index');
before(async () => {
  for (const uid of ['owner', 'guest', 'other']) await auth.createUser({ uid });
});
after(() => db.terminate());

async function call(uid, name, targetId, changes = {}, expectedVersion) {
  return functions[name].run({
    auth: { uid, token: { email_verified: true, email: uid + '@example.org' } },
    data: { operationId: randomUUID(), targetId, changes, expectedVersion },
  });
}
const read = async path => (await db.doc(path).get()).data();
const groups = async uid => (await auth.getUser(uid)).customClaims.groupIds;
const denied = { code: 'permission-denied' };
const link = (memberId, isAdministrator = false) => ({
  memberId, color: '#123456', textColor: '#FFFFFF', isAdministrator,
});
const group = (...members) => ({ name: '家族', color: '#123456', members });

test('本人登録と招待受理は競合を防ぎ、更新前・期限切れの招待を拒否して全所属を反映する', async () => {
  await assert.rejects(call('owner', 'registerMember', 'm', { displayName: 'owner@example.org' }), { code: 'invalid-argument' });
  await call('owner', 'registerMember', 'm', { displayName: '太郎@東京' });
  await call('owner', 'saveMember', 'n', { displayName: '花子', email: 'private@example.org' });
  assert.equal((await read('members/n')).ownerId, 'm');
  assert.equal((await read('members/n')).accountId, null);
  for (const id of ['g', 'h']) {
    await call('owner', 'createGroup', id, group(link('m'), link('n')));
  }
  const issue = () => call('owner', 'issueInvitation', 'n');
  const accept = (code, uid = 'guest') => call(uid, 'acceptInvitation', 'invitation', { invitationCode: code });
  const first = await issue();
  const recovered = await functions.getMembershipOperation.run({auth: {uid: 'owner', token: {email_verified: true}}, data: {operationId: first.operationId}});
  assert.equal(recovered.invitationCode, first.invitationCode);
  const second = await issue();
  await assert.rejects(accept(first.invitationCode));
  await db.doc('member_invitations/' + second.invitationCode).update({ updatedAt: new Date(0) });
  await assert.rejects(accept(second.invitationCode));
  const { invitationCode } = await issue();
  await assert.rejects(accept(invitationCode, 'owner'));
  await accept(invitationCode);
  assert.deepEqual(await groups('guest'), ['g', 'h']);
  assert.equal((await db.collection('member_invitations').get()).size, 0);
  await assert.rejects(call('guest', 'registerMember', 'again', { displayName: '重複' }));
  await assert.rejects(issue());
  await assert.rejects(call('guest', 'getMemberDetail', 'm'), denied);
  await assert.rejects(call('guest', 'deleteGroup', 'g', {}, 1), denied);
  await assert.rejects(call('guest', 'saveMember', 'n', { accountId: 'other' }, 2));
  await call('guest', 'saveMember', 'n', { displayName: '花', gender: '女性', birthday: 123 }, 2);
  for (const id of ['g', 'h']) {
    const saved = await read('group_members/' + id + ':n');
    assert.equal(saved.displayName, '花');
    assert.equal(saved.birthday.toMillis(), 123);
    assert.equal(saved.gender, '女性');
    for (const key of ['accountId', 'email', 'phoneNumber']) assert.ok(!(key in saved));
  }
  assert.equal((await call('owner', 'getManagedMembers', 'm')).length, 1);
  await call('owner', 'updateGroup', 'g', group(link('n', true), link('m')), 1);
  assert.equal((await read('group_members/g:n')).orderIndex, 0);
  assert.equal((await call('guest', 'getMemberDetail', 'm')).displayName, '太郎@東京');
  await assert.rejects(call('guest', 'updateGroup', 'g', group(link('n')), 2));
  await call('guest', 'deleteGroup', 'g', {}, 2);
  assert.equal((await read('deleted_groups/g')).ownerId, 'm');
  assert.deepEqual(await groups('guest'), ['h']);
  await call('owner', 'deleteMember', 'n', {}, 3);
  assert.deepEqual(await groups('guest'), []);
  assert.equal(await read('member_account_registrations/guest'), undefined);
  assert.equal((await read('deleted_members/n')).accountId, 'guest');
  for (const id of ['g', 'h']) {
    const saved = await read('group_members/' + id + ':n');
    assert.equal(saved.memberId, 'n');
    assert.ok(!('displayName' in saved));
  }
  const hidden = await read('group_members/h:n');
  await call('owner', 'saveMember', 'added', { displayName: '追加' });
  for (const version of [1, 2]) {
    await call('owner', 'updateGroup', 'h', group(link('m'), link('added')), version);
    assert.deepEqual(await read('group_members/h:n'), hidden);
    assert.equal((await read('group_members/h:added')).displayName, '追加');
  }
  await assert.rejects(call('owner', 'saveMember', 'n', { displayName: '再利用' }));
});

test('追加権限と所有者を確認し、管理者自身の所属解除後は再編集を拒否する', async () => {
  await call('other', 'registerMember', 'admin', { displayName: '管理者' });
  await call('other', 'saveMember', 'child', { displayName: '家族' });
  await auth.createUser({ uid: 'unrelated' });
  await call('unrelated', 'registerMember', 'stranger', { displayName: '別の人' });
  await assert.rejects(call('other', 'createGroup', 'private', group(link('stranger'))), denied);
  assert.equal(await read('groups/private'), undefined);
  await call('other', 'createGroup', 'new', group(link('child', true)));
  assert.equal((await read('group_members/new:admin')).displayName, '管理者');
  const { invitationCode } = await call('other', 'issueInvitation', 'child');
  const registration = await auth.createUser({ uid: 'participant' });
  await call(registration.uid, 'acceptInvitation', 'invitation', { invitationCode });
  const onlyOwner = group(link('admin'));
  await assert.rejects(call('participant', 'updateGroup', 'new', {
    ...onlyOwner, ownerId: 'child',
  }, 1), { code: 'invalid-argument' });
  await call('participant', 'updateGroup', 'new', onlyOwner, 1);
  assert.deepEqual(await groups('participant'), []);
  assert.equal(await read('group_members/new:child'), undefined);
  await assert.rejects(call('participant', 'updateGroup', 'new', onlyOwner, 2), denied);
});
