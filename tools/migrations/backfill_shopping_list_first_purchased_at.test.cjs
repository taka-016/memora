const { test } = require('node:test');
const assert = require('node:assert/strict');
const { planBackfill } = require('./backfill_shopping_list_first_purchased_at.cjs');

test('未購入と初回購入だけを補完し、初回購入日時が不明な品物を報告する', () => {
  const purchasedAt = { seconds: 1798761600, nanoseconds: 123000 };
  const fields = [
    ['unbought', { purchaseCount: 0, purchasedAt: null }],
    ['first', { purchaseCount: 1, purchasedAt }],
    ['legacy', { purchasedAt }],
    ['legacyWithNull', { purchaseCount: 1, purchasedAt, firstPurchasedAt: null }],
    ['unboughtLegacy', { purchasedAt: null }],
    ['unknown', { purchaseCount: 2, purchasedAt }],
    ['cleared', { purchaseCount: 1, purchasedAt: null }],
    ['known', { purchaseCount: 2, purchasedAt, firstPurchasedAt: purchasedAt }],
    ['alreadyNull', { purchaseCount: 0, purchasedAt: null, firstPurchasedAt: null }],
  ];
  const docs = fields.map(([id, data]) => ({ id, data: () => data }));
  const { updates, unknown } = planBackfill(docs);
  assert.deepEqual(updates.map(({ doc, firstPurchasedAt }) => [doc.id, firstPurchasedAt]), [
    ['unbought', null],
    ['first', purchasedAt],
    ['unboughtLegacy', null],
  ]);
  assert.deepEqual(unknown.map(({ id }) => id), ['legacy', 'legacyWithNull', 'unknown', 'cleared']);
});
