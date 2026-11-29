import {expectCommit, raw, remove, write} from './firestore_rules_fixture.mjs';

function withMetadata(path, data, create = true) {
  return {
    ...write(path, data),
    updateTransforms: [
      ...(create ? [{fieldPath: 'createdAt', setToServerValue: 'REQUEST_TIME'}] : []),
      {fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'},
    ],
  };
}

const uid = 'metadata-user';
const registration = `member_account_registrations/${uid}`;
await expectCommit(uid, [write(registration, {})], 200, '配布済みアプリの空の登録記録も作成できる');
await expectCommit(uid, [remove(registration)], 200, '登録記録を片付ける');
await expectCommit(uid, [withMetadata(registration, {})], 200, '共通日時付きの登録記録を作成できる');
await expectCommit(uid, [withMetadata(registration, {})], 403, '日時が付いていても登録の重複を拒否する');
await expectCommit('another-user', [withMetadata(registration, {})], 403, '別アカウントからの登録を拒否する');

const item = 'shopping_list_items/metadata-item';
const data = {id: 'item', groupId: 'group', name: '牛乳', quantity: '', isListed: true, purchasedAt: null, version: 1};
await expectCommit(uid, [withMetadata(item, data)], 200, '買い物リストに共通日時を付けて保存できる');
const createdAt = raw({timestampValue: '2026-11-29T00:00:00Z'});
await expectCommit('owner', [write(item, {...data, createdAt})], 200, '購入前の記録を準備する');
await expectCommit(uid, [withMetadata(item, {...data, quantity: '2本', createdAt, version: 2}, false)], 200, '更新日時を付けて買い物リストを編集できる');

const label = 'calendar_labels/metadata-label';
await expectCommit('owner', [write(label, {version: 1, groupId: 'group', eventCount: 0, createdAt})], 200, 'ラベルを準備する');
await expectCommit(uid, [withMetadata(label, {version: 1, groupId: 'group', eventCount: 1, createdAt}, false)], 200, '参照数と更新日時を編集バージョンを変えずに保存できる');
