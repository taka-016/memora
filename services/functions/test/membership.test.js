const { test, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { Membership } = require('../dist/membership');

assert.ok(process.env.FIRESTORE_EMULATOR_HOST);
const db = getFirestore(initializeApp({ projectId: 'demo-membership' }));
after(() => db.terminate());
const caller = { uid: 'a', token: { email_verified: true, groupIds: ['fake'] } };
const data = {
  operationId: 'op', targetId: 'g', expectedVersion: 1,
  changes: { email: 'private@example.org', code: 'secret' }
};
const target = db.doc('groups/g');
const pending = db.collection('pending_membership_updates');
let service, claims, failures, writes;

beforeEach(async () => {
  for (const collection of await db.listCollections()) {
    for (const doc of (await collection.get()).docs) await doc.ref.delete();
  }
  claims = { a: { role: '一般' }, b: {} };
  failures = new Set();
  writes = [];
  service = new Membership(db, {
    async getUser(uid) { return { customClaims: claims[uid] }; },
    async setCustomUserClaims(uid, value) {
      if (failures.has(uid)) throw Error('反映失敗');
      writes.push(uid);
      claims[uid] = value;
    },
  });
  await target.set({ version: 1, ownerId: 'a' });
  for (const uid of ['a', 'b']) await db.doc('members/' + uid).set({ accountId: uid });
});

function save(request = data, auth = caller, accounts = ['a', 'b']) {
  return service.save(auth, request, {
    name: 'saveGroup', versionedCollection: 'groups',
    async authorizeAndPlan({ uid, target }) {
      assert.equal(uid, target.get('ownerId'));
      return {
        targetId: target.id,
        changes: accounts.map(uid => ({ uid, add: ['g'] })),
        write(tx) {
          tx.update(target.ref, { version: 2 });
          for (const uid of accounts) tx.create(db.doc('group_members/g:' + uid),
            { memberId: uid, groupId: 'g' });
        },
      };
    },
  });
}

test('一部失敗後は同じ要求を再保存せず、未反映の本人だけ最新の全所属で復旧する', async () => {
  failures.add('a');
  const waiting = { operationId: 'op', targetId: 'g', status: 'pending' };
  assert.deepEqual(await save(), waiting);
  assert.deepEqual(claims.b, { groupIds: ['g'] });
  const docs = (await pending.get()).docs;
  assert.equal(docs.length, 1);
  const operations = await db.collection('membership_operations').get();
  for (const doc of [...docs, ...operations.docs]) {
    assert.doesNotMatch(JSON.stringify(doc.data()), /secret|private/);
  }
  await db.doc('groups/c').set({ version: 1 });
  for (const groupId of ['c', 'missing', 'g']) {
    await db.collection('group_members').add({ memberId: 'a', groupId });
  }
  failures.clear();
  const done = { ...waiting, status: 'completed', groupIds: ['c', 'g'] };
  assert.deepEqual(await save({ ...data, changes: { code: 'secret', email: data.changes.email } }), done);
  await service.apply(docs[0].ref);
  assert.deepEqual(writes, ['b', 'a']);
  assert.deepEqual(claims.a, { role: '一般', groupIds: ['c', 'g'] });
  assert.deepEqual(await service.result(caller, { operationId: 'op' }), done);
  await assert.rejects(service.result({ ...caller, uid: 'b' }, data), { code: 'not-found' });
  await assert.rejects(save({ ...data, changes: {} }), { code: 'already-exists' });
});

test('メール未確認・未認証・期待バージョンの欠落や競合を拒否する', async () => {
  await assert.rejects(save(data, null), { code: 'unauthenticated' });
  await assert.rejects(save(data, { uid: 'a', token: {} }), { code: 'permission-denied' });
  await assert.rejects(save({ ...data, expectedVersion: null }), { code: 'invalid-argument' });
  await assert.rejects(save({ ...data, expectedVersion: 2 }), { code: 'aborted' });
  assert.equal((await target.get()).get('version'), 1);
});

test('既存クレーム込みで1000バイトを超える場合は全体を保存しない', async () => {
  claims.b = { memo: 'あ'.repeat(330) };
  await assert.rejects(save(), { code: 'resource-exhausted' });
  assert.equal((await target.get()).get('version'), 1);
  assert.ok((await pending.get()).empty);
  assert.ok((await db.collection('membership_operations').get()).empty);
});

test('所属変更がなければ反映せず、他人の所属は返さない', async () => {
  const done = { operationId: 'op', targetId: 'g', status: 'completed' };
  assert.deepEqual(await save(data, caller, []), done);
  assert.deepEqual(writes, []);
  await target.update({ version: 1 });
  assert.deepEqual(await save({ ...data, operationId: 'other' }, caller, ['b']),
    { ...done, operationId: 'other' });
  assert.deepEqual(writes, ['b']);
});

test('排他中の反映は再試行対象に残し、期限後に退避済みメンバーの所属を空にする', async () => {
  const lock = db.doc('membership_update_locks/a');
  await lock.set({ expiresAt: Date.now() + 60000 });
  assert.equal((await save()).status, 'pending');
  const ref = (await pending.get()).docs[0].ref;
  await assert.rejects(service.apply(ref));
  await db.doc('members/a').delete();
  await lock.update({ expiresAt: 0 });
  await service.retryPending();
  assert.deepEqual(claims.a.groupIds, []);
  assert.ok((await pending.get()).empty);
});

test('未反映文書の作成トリガーで復旧し、Callableで本人の反映結果を取得できる', async () => {
  assert.ok(process.env.FIREBASE_AUTH_EMULATOR_HOST);
  const { getAuth } = require('firebase-admin/auth');
  const { getMembershipOperation, retryMembershipUpdate } = require('../dist/index');
  failures.add('a');
  await save();
  const doc = (await pending.get()).docs[0];
  const request = { auth: caller, data: { operationId: 'op' } };
  assert.equal((await getMembershipOperation.run(request)).status, 'pending');
  await assert.rejects(retryMembershipUpdate.run({ data: doc }));
  const auth = getAuth();
  await auth.createUser({ uid: 'a' });
  try {
    await retryMembershipUpdate.run({ data: doc });
    assert.deepEqual(await getMembershipOperation.run(request), {
      operationId: 'op', targetId: 'g', status: 'completed', groupIds: ['g'],
    });
  } finally {
    await auth.deleteUser('a');
  }
});

test('運用再処理は環境の既定値より引数のプロジェクトを優先する', async () => {
  assert.ok(process.env.FIREBASE_AUTH_EMULATOR_HOST);
  const { execFileSync } = require('node:child_process');
  const { getAuth } = require('firebase-admin/auth');
  const auth = getAuth();
  failures.add('a');
  await save();
  await auth.createUser({ uid: 'a' });
  try {
    execFileSync(process.execPath, [require.resolve('../dist/retry_pending'), 'demo-membership'], {
      env: { ...process.env, GOOGLE_CLOUD_PROJECT: 'demo-other',
        FIREBASE_CONFIG: JSON.stringify({ projectId: 'demo-other' }) },
    });
    assert.deepEqual((await auth.getUser('a')).customClaims.groupIds, ['g']);
    assert.ok((await pending.get()).empty);
  } finally {
    await auth.deleteUser('a');
  }
});

test('反映前に排他期限が切れたら書き込まず、反映中に所有権を失ったら再試行に戻す', async () => {
  failures.add('a');
  await save();
  const ref = (await pending.get()).docs[0].ref;
  const lock = db.doc('membership_update_locks/a');
  const expired = new Membership(db, {
    async getUser() {
      await lock.update({ expiresAt: 0 });
      return {};
    },
    async setCustomUserClaims() { writes.push('a'); },
  });
  await assert.rejects(expired.apply(ref));
  assert.deepEqual(writes, ['b']);
  const replaced = new Membership(db, {
    async getUser() { return {}; },
    async setCustomUserClaims() {
      await lock.set({ owner: 'other', expiresAt: Date.now() + 60000 });
      await ref.delete();
    },
  });
  await assert.rejects(replaced.apply(ref));
  assert.equal((await lock.get()).get('owner'), 'other');
  assert.equal((await ref.get()).get('uid'), 'a');
});
