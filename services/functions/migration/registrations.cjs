const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { FieldValue, getFirestore } = require('firebase-admin/firestore');

function plan(members, registrations, accounts) {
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
    if (accounts.has(id) && memberId === undefined) changes.push({uid: id, memberId: expected, create: false});
    ids.delete(id);
  }
  for (const [uid, memberId] of ids) {
    if (accounts.has(uid)) changes.push({uid, memberId, create: true});
  }
  return changes;
}

async function main(projectId, mode) {
  if (!projectId || !['--check', '--apply'].includes(mode)) throw new Error('プロジェクトIDと --check または --apply を指定してください');
  process.env.GOOGLE_CLOUD_QUOTA_PROJECT ||= projectId;
  const app = initializeApp({projectId});
  const accounts = new Set();
  let pageToken;
  do {
    const page = await getAuth(app).listUsers(1000, pageToken);
    for (const user of page.users) accounts.add(user.uid);
    pageToken = page.pageToken;
  } while (pageToken);

  const db = getFirestore(app);
  await db.runTransaction(async tx => {
    const members = await tx.get(db.collection('members'));
    const registrations = db.collection('member_account_registrations');
    const existing = await tx.get(registrations);
    const changes = plan(
      members.docs.map(doc => ({id:doc.id, accountId:doc.get('accountId')})),
      existing.docs.map(doc => ({id:doc.id, memberId:doc.get('memberId')})),
      accounts,
    );
    console.info({projectId, mode, checked:existing.size, pending:changes.length, creating:changes.filter(change => change.create).length});
    if (mode === '--apply') {
      for (const {uid, memberId, create} of changes) {
        const ref = registrations.doc(uid);
        if (create) {
          tx.create(ref, {
            memberId,
            createdAt: FieldValue.serverTimestamp(),
            updatedAt: FieldValue.serverTimestamp(),
          });
        } else {
          tx.update(ref, {memberId});
        }
      }
    }
  });
}

module.exports = {plan};
if (require.main === module) main(...process.argv.slice(2)).catch(error => {
  console.error(error);
  process.exitCode = 1;
});
