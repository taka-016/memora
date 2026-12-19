import { isDeepStrictEqual } from 'node:util';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { displayChanges, claimsFor, projectMemberships } from './membership';
import type { reconcile, Stats } from './reconcile';

export const store: Parameters<typeof reconcile>[0] = {
  async read(ids, accounts = [], display) {
    const db = getFirestore();
    const members = db.collection('members');
    const groups = db.collection('groups');
    const links = db.collection('group_members');
    const docs = ids ? [
      ...await Promise.all(ids.map(id => members.doc(id).get())),
      ...(await Promise.all(accounts.map(uid => members.where('accountId', '==', uid).get())))
        .flatMap(result => result.docs),
    ] : (await readAll(members)).docs;
    const people = [...new Map(docs.filter(doc => doc.exists).map(doc => [
      doc.id, { id: doc.id, accountId: doc.get('accountId'), groupCount: doc.get('groupCount') },
    ])).values()];
    const rows = ids
      ? (await Promise.all(people.map(m => links.where('memberId', '==', m.id).get())))
        .flatMap(result => result.docs)
      : (await readAll(links)).docs;
    if (!ids) await syncDisplay(docs, rows, display);
    const memberships = rows.map(doc => ({
      memberId: doc.get('memberId'), groupId: doc.get('groupId'),
    }));
    const groupDocs = ids
      ? await Promise.all([...new Set(memberships.map(m => m.groupId))].map(id => groups.doc(id).get()))
      : (await readAll(groups)).docs;
    return projectMemberships(people, new Set(groupDocs.filter(d => d.exists).map(d => d.id)), memberships);
  },

  async *users() {
    let token: string | undefined;
    do {
      const page = await getAuth().listUsers(1000, token);
      for (const user of page.users) yield user.uid;
      token = page.pageToken;
    } while (token);
  },

  async saveCount(id, groupCount) {
    await getFirestore().collection('members').doc(id).update({ groupCount });
  },

  async saveClaims(uid, membership) {
    const auth = getAuth();
    try {
      const user = await auth.getUser(uid);
      const claims = claimsFor(user.customClaims, membership);
      if (isDeepStrictEqual(user.customClaims, claims)) return false;
      await auth.setCustomUserClaims(uid, claims);
      return true;
    } catch (error) {
      if ((error as { code?: string }).code !== 'auth/user-not-found') throw error;
      return false;
    }
  },
};

async function readAll(collection: FirebaseFirestore.CollectionReference) {
  try {
    return await collection.get();
  } catch (cause) {
    throw new Error(`${collection.path}の全件取得に失敗しました。`, { cause });
  }
}

export async function syncMemberDisplay(id: string) {
  const db = getFirestore();
  const [member, links] = await Promise.all([
    db.collection('members').doc(id).get(),
    db.collection('group_members').where('memberId', '==', id).get(),
  ]);
  await syncDisplay([member], links.docs);
}

async function syncDisplay(members: FirebaseFirestore.DocumentSnapshot[],
  links: FirebaseFirestore.QueryDocumentSnapshot[], stats?: Stats) {
  const people = new Map(members.map(doc => [doc.id, doc.data()]));
  for (const link of links) {
    if (stats) stats.checked++;
    const changes = displayChanges(link.data(), people.get(link.get('memberId')));
    if (!Object.keys(changes).length) continue;
    for (const key in changes) {
      if (changes[key] === undefined) changes[key] = FieldValue.delete();
    }
    try {
      await link.ref.update(changes, { lastUpdateTime: link.updateTime });
      if (stats) stats.updated++;
    } catch (error) {
      if (stats) stats.failed++;
      throw error;
    }
  }
}
