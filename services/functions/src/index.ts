import { getApps, initializeApp } from 'firebase-admin/app';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { membershipService } from './service';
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

const membership = membershipService(getApps()[0] ?? initializeApp());

export const getMembershipOperation = onCall(request =>
  membership.result(request.auth, request.data));

export const retryMembershipUpdate = onDocumentCreated({
  document: 'pending_membership_updates/{id}',
  retry: true,
}, async event => {
  if (event.data) await membership.apply(event.data.ref);
});
