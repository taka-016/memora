import {expectCommit, raw, token, write} from './firestore_rules_fixture.mjs';

function withMetadata(path, data, create = true) {
  return {
    ...write(path, data),
    updateTransforms: [
      ...(create ? [{fieldPath: 'createdAt', setToServerValue: 'REQUEST_TIME'}] : []),
      {fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'},
    ],
  };
}

const uid = token('metadata-user', true, {groupIds:['group']});
const registration = 'member_account_registrations/metadata-user';
await expectCommit(uid, [withMetadata(registration, {})], 403, '登録文書だけの作成を拒否する');

const item = 'shopping_list_items/metadata-item';
const data = {id: 'item', groupId: 'group', name: '牛乳', quantity: '', isListed: true, purchasedAt: null, version: 1};
await expectCommit(uid, [withMetadata(item, data)], 200, '買い物リストに共通日時を付けて保存できる');
const createdAt = raw({timestampValue: '2026-11-29T00:00:00Z'});
await expectCommit('owner', [write(item, {...data, createdAt})], 200, '購入前の記録を準備する');
await expectCommit(uid, [withMetadata(item, {...data, quantity: '2本', createdAt, version: 2}, false)], 200, '更新日時を付けて買い物リストを編集できる');


const purchase = {...data, createdAt, version: 3, isListed: false,
  purchasedAt: createdAt, firstPurchasedAt: createdAt, purchaseCount: 1};
await expectCommit(uid, [withMetadata(item, {...purchase, firstPurchasedAt: '不正な日時'}, false)], 403, '初回購入日時は日時型に限る');
await expectCommit(uid, [withMetadata(item, purchase, false)], 200, '初回購入日時を保存できる');
await expectCommit(uid, [withMetadata(item, {...data, createdAt, version: 4, firstPurchasedAt: null, purchaseCount: 0}, false)], 200, '取り消しで初回購入日時を解除できる');

const label = 'calendar_labels/metadata-label';
await expectCommit('owner', [write(label, {version: 1, groupId: 'group', eventCount: 0, createdAt})], 200, 'ラベルを準備する');
await expectCommit(uid, [withMetadata(label, {version: 1, groupId: 'group', eventCount: 1, createdAt}, false)], 200, '参照数と更新日時を編集バージョンを変えずに保存できる');
