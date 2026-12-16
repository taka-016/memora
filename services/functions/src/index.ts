import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { onDocumentWritten, onDocumentDeleted } from 'firebase-functions/v2/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { store, syncMemberDisplay } from './firebase_store';
import { changedMembers } from './membership';
import { reconcile } from './reconcile';
import { setGlobalOptions } from 'firebase-functions/v2';
import { HttpsError, onCall } from 'firebase-functions/v2/https';

setGlobalOptions({
  region: 'asia-northeast1',
  minInstances: 0,
  maxInstances: 2,
  serviceAccount: `memora-functions@${process.env.GCLOUD_PROJECT}.iam.gserviceaccount.com`,
});

export const checkFunctions = onCall((request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'ログインしてください。');
  }
  return { ok: true };
});

initializeApp();

export const syncGroupMembership = onDocumentWritten(
  { document: 'group_members/{id}', retry: true },
  async ({ data }) => {
    const link = (doc?: FirebaseFirestore.DocumentSnapshot) => doc?.exists
      ? { memberId: doc.get('memberId'), groupId: doc.get('groupId') }
      : undefined;
    const ids = changedMembers(link(data?.before), link(data?.after));
    if (ids.length) await reconcile(store, ids);
  },
);

export const syncMemberAccount = onDocumentWritten(
  { document: 'members/{id}', retry: true },
  async ({ data, params }) => {
    if (!data) return;
    await syncMemberDisplay(params.id);
    const before = data.before.get('accountId');
    const after = data.after.get('accountId');
    if (data.before.exists === data.after.exists && before === after) return;
    await reconcile(store, [params.id], [...new Set([before, after].filter(Boolean))]);
  },
);

export const syncDeletedGroup = onDocumentDeleted(
  { document: 'groups/{id}', retry: true },
  async ({ params }) => {
    const links = await getFirestore().collection('group_members').where('groupId', '==', params.id).get();
    await reconcile(store, [...new Set(links.docs.map(doc => doc.get('memberId')))]);
  },
);

export const reconcileMemberships = onSchedule(
  { schedule: 'every 24 hours', retryCount: 3, timeoutSeconds: 1800 },
  async () => reconcile(store),
);
