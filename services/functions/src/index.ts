import { Management } from './management';
import { getFirestore } from 'firebase-admin/firestore';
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

const app = getApps()[0] ?? initializeApp();
const membership = membershipService(app);

export const getMembershipOperation = onCall(request =>
  membership.result(request.auth, request.data));

export const retryMembershipUpdate = onDocumentCreated({
  document: 'pending_membership_updates/{id}',
  retry: true,
}, async event => {
  if (event.data) await membership.apply(event.data.ref);
});

const management = new Management(getFirestore(app), membership);
export const getManagedMembers = onCall(req => management.read(req.auth));
export const getMemberDetail = onCall(req => management.read(req.auth, req.data?.targetId ?? ''));
export const issueInvitation = onCall(req => management.issue(req.auth, req.data));
export const registerMember = onCall(req => management.save(req.auth, req.data, 'registerMember'));
export const saveMember = onCall(req => management.save(req.auth, req.data, 'saveMember'));
export const deleteMember = onCall(req => management.save(req.auth, req.data, 'deleteMember'));
export const acceptInvitation = onCall(req => management.save(req.auth, req.data, 'acceptInvitation'));
export const createGroup = onCall(req => management.save(req.auth, req.data, 'createGroup'));
export const updateGroup = onCall(req => management.save(req.auth, req.data, 'updateGroup'));
export const deleteGroup = onCall(req => management.save(req.auth, req.data, 'deleteGroup'));
