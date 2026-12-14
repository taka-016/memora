import { getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { Membership } from './membership';

const app = getApps()[0] ?? initializeApp();
export const membership = new Membership(getFirestore(app), getAuth(app));
