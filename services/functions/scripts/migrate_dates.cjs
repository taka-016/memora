const {initializeApp, deleteApp} = require('firebase-admin/app');
const {getFirestore, Timestamp} = require('firebase-admin/firestore');
const {readFileSync} = require('node:fs');
const {resolve} = require('node:path');

const fields = {
  trip_entries: ['startDate', 'endDate'],
  members: ['birthday'],
  deleted_members: ['birthday'],
  group_members: ['birthday'],
};
const japanDate = new Intl.DateTimeFormat('sv-SE', {
  timeZone: 'Asia/Tokyo', year: 'numeric', month: '2-digit', day: '2-digit',
});

function dateUpdates(collection, data) {
  const updates = {};
  for (const key of fields[collection]) {
    const value = data[key];
    if (value instanceof Timestamp) {
      updates[key] = japanDate.format(value.toDate());
    }
  }
  return updates;
}

async function main(args) {
  const config = JSON.parse(readFileSync(resolve(__dirname, '../../../.firebaserc'), 'utf8'));
  const projectId = config.projects.default;
  const apply = args.length === 2 && args[0] === '--apply' && args[1] === projectId;
  if (!projectId || (args.length && !apply)) {
    throw new Error('更新時は --apply に既定のプロジェクトIDを指定してください');
  }
  console.log(projectId, apply ? '更新' : '対象件数の確認');
  const app = initializeApp({projectId});
  try {
    const db = getFirestore(app);
    for (const [collection, keys] of Object.entries(fields)) {
      const query = db.collection(collection).select(...keys).limit(200);
      let cursor;
      let count = 0;
      do {
        const page = await (cursor ? query.startAfter(cursor) : query).get();
        for (const doc of page.docs) {
          const updates = dateUpdates(collection, doc.data());
          if (!Object.keys(updates).length) continue;
          if (apply) await doc.ref.update(updates, {lastUpdateTime: doc.updateTime});
          count++;
        }
        cursor = page.docs.at(-1);
      } while (cursor);
      console.log(collection, count, '件');
    }
  } finally {
    await deleteApp(app);
  }
}

module.exports = {dateUpdates};
if (require.main === module) {
  main(process.argv.slice(2)).catch(error => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
