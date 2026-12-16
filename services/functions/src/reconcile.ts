import { isDeepStrictEqual } from 'node:util';
import { ClaimsTooLargeError, type projectMemberships } from './membership';

type Projection = ReturnType<typeof projectMemberships>;
type Store = {
  read(members?: string[], accounts?: string[]): Promise<Projection>;
  users(): AsyncIterable<string>;
  saveCount(id: string, count: number): Promise<void>;
  saveClaims(uid: string, value: ReturnType<Projection['accounts']['get']>): Promise<void>;
};

export async function reconcile(store: Store, members?: string[], accounts: string[] = []) {
  const initial = await store.read(members, accounts);
  const failures: Error[] = [];
  async function attempt(target: string, operation: () => Promise<void>) {
    try {
      await operation();
    } catch (cause) {
      const error = new Error(target, { cause });
      console.error(error);
      if (!(cause instanceof ClaimsTooLargeError)) failures.push(error);
    }
  }

  for (const [id, count] of initial.counts) {
    await attempt(`members/${id}`, async () => {
      await store.saveCount(id, count);
      if ((await store.read([id])).counts.has(id)) {
        throw new Error('所属数が反映中に変わりました。');
      }
    });
  }

  const targets = members ? new Set([...accounts, ...initial.accounts.keys()]) : accountIds(store);
  for await (const uid of targets) {
    await attempt(`Authentication/${uid}`, async () => {
      let value = initial.accounts.get(uid);
      // 古い処理が後から書き込んだ場合も、現在の本人と所属に戻す。
      for (let i = 0; i < 3; i++) {
        await store.saveClaims(uid, value);
        const latest = (await store.read([], [uid])).accounts.get(uid);
        if (isDeepStrictEqual(value, latest)) return;
        value = latest;
      }
      throw new Error('所属が反映中に繰り返し変わりました。');
    });
  }
  if (failures.length) throw new AggregateError(failures, '所属の反映に失敗しました。');
}

async function* accountIds(store: Store) {
  try {
    yield* store.users();
  } catch (cause) {
    throw new Error('Authenticationのアカウント一覧取得に失敗しました。', { cause });
  }
}
