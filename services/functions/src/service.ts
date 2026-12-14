import { type App } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { Membership } from './membership';

export function membershipService(app: App) {
  return new Membership(getFirestore(app), getAuth(app));
}
