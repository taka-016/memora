# 買い物リストの初回購入日時を補完する

Node.js と Firebase Admin SDK が必要です。未導入の場合は `npm install --prefix tools/migrations --no-save firebase-admin` でインストールします。対象プロジェクトの Firestore にアクセスできる Application Default Credentials を用意してください。

1. 対象件数と、初回購入日時を特定できない品物（`unknown`）を確認します。

   ```sh
   node tools/migrations/backfill_shopping_list_first_purchased_at.cjs --project PROJECT_ID
   ```

2. 対象プロジェクトを確認して補完します。

   ```sh
   node tools/migrations/backfill_shopping_list_first_purchased_at.cjs --project PROJECT_ID --apply
   ```

3. 確認コマンドを再実行し、`updates` が 0 件であることを確認します。`unknown` は初回購入日時を確認できる記録があるか利用者に確認してください。

補完で更新するフィールドは `firstPurchasedAt` だけです。購入回数がない既存データは、アプリと同様に最終購入日時があれば 1 回、なければ 0 回と扱います。読み取り後に品物が変更された場合は該当の一括更新が失敗するため、確認からやり直してください。先に補完済みの品物は再実行時に除外されます。
