import { initializeApp } from 'firebase-admin/app';
import { membershipService } from './service';

async function main() {
  const projectId = process.argv[2];
  if (!projectId || !/^[a-z][a-z0-9-]*[a-z0-9]$/.test(projectId)) {
    throw new Error('プロジェクトIDを指定してください。');
  }
  const membership = membershipService(initializeApp({ projectId }));
  await membership.retryPending();
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
