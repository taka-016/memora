import { membership } from './service';

async function main() {
  await membership.retryPending();
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
