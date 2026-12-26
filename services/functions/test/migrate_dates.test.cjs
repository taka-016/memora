const {test} = require('node:test');
const assert = require('node:assert/strict');
const {Timestamp} = require('firebase-admin/firestore');
const {dateUpdates} = require('../scripts/migrate_dates.cjs');

test('日本の年越しを境に旅行の年月日を変換し、再実行時は対象外にする', () => {
  const data = {
    startDate: Timestamp.fromDate(new Date('2025-12-31T14:59:59Z')),
    endDate: Timestamp.fromDate(new Date('2025-12-31T15:00:00Z')),
  };
  const updates = dateUpdates('trip_entries', data);
  assert.deepEqual(updates, {startDate: '2025-12-31', endDate: '2026-01-01'});
  assert.deepEqual(dateUpdates('trip_entries', updates), {});
});

test('誕生日の未設定値と他の日時を維持する', () => {
  for (const collection of ['members', 'deleted_members', 'group_members']) {
    const timestamp = Timestamp.fromDate(new Date('2000-02-28T15:00:00Z'));
    assert.deepEqual(dateUpdates(collection, {birthday: null}), {});
    assert.deepEqual(dateUpdates(collection, {createdAt: timestamp}), {});
    assert.deepEqual(dateUpdates(collection, {birthday: timestamp}), {birthday: '2000-02-29'});
  }
});
