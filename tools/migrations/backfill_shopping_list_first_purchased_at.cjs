const COLLECTION = 'shopping_list_items';
const BATCH_SIZE = 500;

function planBackfill(docs) {
  const updates = [];
  const unknown = [];
  for (const doc of docs) {
    const { groupId, name, purchasedAt, firstPurchasedAt, purchaseCount } = doc.data();
    if (firstPurchasedAt != null) continue;
    if (purchaseCount === 1 && purchasedAt != null && firstPurchasedAt === undefined) {
      updates.push({ doc, firstPurchasedAt: purchasedAt });
    } else if ((purchaseCount ?? 0) === 0 && purchasedAt == null) {
      if (firstPurchasedAt === undefined) updates.push({ doc, firstPurchasedAt: null });
    } else {
      unknown.push({ id: doc.id, groupId, name, purchaseCount: purchaseCount ?? null });
    }
  }
  return { updates, unknown };
}

async function main() {
  const { parseArgs } = require('node:util');
  const { values } = parseArgs({
    options: { project: { type: 'string' }, apply: { type: 'boolean' } },
  });
  if (!values.project) throw new Error('--project で対象のプロジェクトIDを指定してください');

  const { initializeApp, applicationDefault, deleteApp } = require('firebase-admin/app');
  const { getFirestore } = require('firebase-admin/firestore');
  const app = initializeApp({ projectId: values.project, credential: applicationDefault() });
  try {
    const db = getFirestore(app);
    const { docs } = await db.collection(COLLECTION).get();
    const { updates, unknown } = planBackfill(docs);
    console.log(JSON.stringify({
      project: values.project,
      mode: values.apply ? '適用' : '確認のみ',
      scanned: docs.length,
      updates: updates.length,
      unknown,
    }, null, 2));

    if (!values.apply) return;
    for (let offset = 0; offset < updates.length; offset += BATCH_SIZE) {
      const batch = db.batch();
      for (const { doc, firstPurchasedAt } of updates.slice(offset, offset + BATCH_SIZE)) {
        batch.update(doc.ref, { firstPurchasedAt }, { lastUpdateTime: doc.updateTime });
      }
      await batch.commit();
      console.log(`補完済み ${Math.min(offset + BATCH_SIZE, updates.length)}件`);
    }
  } finally {
    await deleteApp(app);
  }
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}

module.exports = { planBackfill };
