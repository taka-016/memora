const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

function plan(members, registrations) {
  const ids = new Map();
  for (const {id, accountId} of members) {
    if (!accountId) continue;
    if (ids.has(accountId)) throw new Error(`本人の重複: ${accountId}`);
    ids.set(accountId, id);
  }
  const changes = [];
  for (const {id, memberId} of registrations) {
    const expected = ids.get(id);
    if (!expected || (memberId !== undefined && memberId !== expected)) {
      throw new Error(`本人と登録文書の不一致: ${id}`);
    }
    if (memberId === undefined) changes.push([id, expected]);
    ids.delete(id);
  }
  if (ids.size) throw new Error(`登録文書なし: ${[...ids.keys()].join(',')}`);
  return changes;
}

async function main(projectId, mode) {
  if (!projectId || !['--check', '--apply'].includes(mode)) throw new Error('プロジェクトIDと --check または --apply を指定してください');
  const db = getFirestore(initializeApp({projectId}));
  await db.runTransaction(async tx => {
    const members = await tx.get(db.collection('members'));
    const registrations = db.collection('member_account_registrations');
    const existing = await tx.get(registrations);
    const changes = plan(
      members.docs.map(doc => ({id:doc.id, accountId:doc.get('accountId')})),
      existing.docs.map(doc => ({id:doc.id, memberId:doc.get('memberId')})),
    );
    console.info({projectId, mode, checked:existing.size, pending:changes.length});
    if (mode === '--apply') {
      for (const [uid, memberId] of changes) tx.update(registrations.doc(uid), {memberId});
    }
  });
}

module.exports = {plan};
if (require.main === module) main(...process.argv.slice(2)).catch(error => {
  console.error(error);
  process.exitCode = 1;
});
