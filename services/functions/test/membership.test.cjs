const { test } = require('node:test');
const assert = require('node:assert/strict');
const { projectMemberships, claimsFor, changedMembers } = require('../dist/membership');

test('有効な所属を重複なく整列し、未紐づけと所属なしも差分だけ補正する', () => {
  const members = [
    { id: 'a', accountId: 'u', groupCount: 1 },
    { id: 'b' }, { id: 'c' }, { id: 'd', groupCount: 0 },
  ];
  const links = ['z', 'deleted', 'x', 'z'].map(groupId => ({ memberId: 'a', groupId }));
  links.push({ memberId: 'b', groupId: 'z' }, { memberId: 'gone', groupId: 'x' });
  const result = projectMemberships(members, new Set(['x', 'z']), links);
  assert.deepEqual([...result.counts], [['a', 2], ['b', 1], ['c', 0]]);
  assert.deepEqual([...result.accounts], [['u', { memberId: 'a', groupIds: ['x', 'z'] }]]);
});

test('解除時は本人と所属だけを消し、再登録時は新しい本人を使う', () => {
  const old = { role: 'user', memberId: 'a', groupIds: ['x'] };
  assert.deepEqual(claimsFor(old), { role: 'user', groupIds: [] });
  const next = { memberId: 'b', groupIds: [] };
  assert.deepEqual(claimsFor(old, next), { role: 'user', ...next });
  assert.throws(() => claimsFor({ role: 'あ'.repeat(340) }, next), /1000/);
});

test('所属の付け替えでは変更前後を対象にし、表示や管理者の変更は無視する', () => {
  const link = { memberId: 'a', groupId: 'x' };
  assert.deepEqual(changedMembers(link, { ...link, color: 1, isAdmin: true }), []);
  assert.deepEqual(changedMembers(link, { ...link, memberId: 'b' }), ['a', 'b']);
  assert.deepEqual(changedMembers(link), ['a']);
});

test('日次補正は全ページを処理し、同時変更で古くなった反映を再計算する', async () => {
  const { reconcile } = require('../dist/reconcile');
  const writes = [];
  let group = 'x';
  const store = {
    async read() {
      return projectMemberships([{ id: 'a', accountId: 'u', groupCount: 1 }],
        new Set([group]), [{ memberId: 'a', groupId: group }]);
    },
    async *users() { yield 'u'; yield 'removed'; },
    async saveClaims(uid, value) {
      writes.push([uid, value?.groupIds]);
      group = 'y';
    },
  };
  await reconcile(store);
  assert.deepEqual(writes.filter(([id]) => id === 'u'), [['u', ['x']], ['u', ['y']]]);
  assert.ok(writes.some(([id, value]) => id === 'removed' && value === undefined));
});

test('取得失敗時に所属を消さず再試行に回す', async () => {
  const { reconcile } = require('../dist/reconcile');
  let saved = false;
  await assert.rejects(reconcile({
    async read() { throw new Error('取得失敗'); },
    async saveClaims() { saved = true; },
  }, ['a'], ['u']), /取得失敗/);
  assert.equal(saved, false);
});

test('容量超過は対象を記録し、他のアカウントを再試行しない', async t => {
  const { reconcile } = require('../dist/reconcile');
  const log = t.mock.method(console, 'error', () => {});
  await reconcile({
    async read() { return projectMemberships([], new Set(), []); },
    async saveClaims() { claimsFor({ role: 'あ'.repeat(340) }); },
  }, [], ['too-large']);
  assert.match(log.mock.calls[0].arguments[0].message, /too-large/);
});

test('認証一覧の取得失敗は取得元と原因を残す', async () => {
  const { reconcile } = require('../dist/reconcile');
  await assert.rejects(reconcile({
    async read() { return projectMemberships([], new Set(), []); },
    async *users() { throw new Error('接続失敗'); },
  }), { message: /Authentication/, cause: new Error('接続失敗') });
});

test('所属の表示項目だけを差分補正し、削除したメンバーの表示項目を消す', () => {
  const { displayChanges } = require('../dist/membership');
  const link = { memberId: 'a', color: 'red', displayName: '旧', gender: null };
  const person = { displayName: '新', gender: null, birthday: 1, email: '非公開' };
  assert.deepEqual(displayChanges(link, person), { displayName: '新', birthday: 1 });
  assert.deepEqual(displayChanges({ ...link, ...person }, person), {});
  assert.deepEqual(displayChanges(link), { displayName: undefined, gender: undefined });
});

test('日次補正は変更なしと容量超過を区別し、対象別に件数を記録する', async t => {
  const { reconcile } = require('../dist/reconcile');
  const log = t.mock.method(console, 'info', () => {});
  t.mock.method(console, 'error', () => {});
  await reconcile({
    async read() { return projectMemberships([{id:'m',groupCount:0}],new Set(),[]); },
    async *users() { yield 'unchanged'; yield 'large'; yield 'changed'; },
    async saveClaims(uid) {
      if (uid === 'large') claimsFor({ role: 'あ'.repeat(340) });
      return uid === 'changed';
    },
  });
  assert.deepEqual(log.mock.calls.at(-1).arguments[0], {
    groupCount:{checked:1,updated:0,failed:0},
    display:{checked:0,updated:0,failed:0},
    claims:{checked:3,updated:1,failed:1},
  });
});

test('移行は認証アカウントが存在する本人だけを補完し、補完済みは更新しない', () => {
  const { plan } = require('../migration/registrations.cjs');
  const members = [{id:'m',accountId:'u'}, {id:'old',accountId:'deleted'}, {id:'n',accountId:null}];
  const accounts = new Set(['u', 'unlinked']);
  assert.deepEqual(plan(members,[],accounts),[{uid:'u',memberId:'m',create:true}]);
  assert.deepEqual(plan(members,[{id:'u'}],accounts),[{uid:'u',memberId:'m',create:false}]);
  assert.deepEqual(plan(members,[{id:'u',memberId:'m'}],accounts),[]);
  assert.throws(()=>plan(members,[{id:'u',memberId:'n'}],accounts));
  assert.throws(()=>plan([...members,{id:'x',accountId:'u'}],[],accounts));
  assert.throws(()=>plan(members,[{id:'unlinked'}],accounts));
});
