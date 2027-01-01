# 買い物リストの初回購入日時を補完する

Node.js と Firebase Admin SDK が必要です。未導入の場合は `npm install --prefix tools/migrations --no-save firebase-admin` でインストールします。対象プロジェクトの Firestore にアクセスできる Application Default Credentials を用意してください。

1. 対象件数と、初回購入日時を特定できない品物（`unknown`）を確認します。

   ```sh
   node tools/migrations/backfill_shopping_list_first_purchased_at.cjs --project PROJECT_ID
   ```

2. 対象プロジェクトに `firstPurchasedAt` を許可する Firestore ルールを反映してから補完します。

   ```sh
   node tools/migrations/backfill_shopping_list_first_purchased_at.cjs --project PROJECT_ID --apply
   ```

3. 確認コマンドを再実行し、`updates` が 0 件であることを確認します。`unknown` は初回購入日時を確認できる記録があるか利用者に確認してください。

補完で更新するフィールドは `firstPurchasedAt` だけです。初回購入日時のフィールドが未設定で、購入回数が明示的に 1 なら最終購入日時で補完します。購入回数が未設定でも最終購入日時がなければ、未購入として `null` で補完します。購入回数が未設定で最終購入日時がある場合や、購入済みで初回購入日時が明示的に `null` の場合は確認対象です。読み取り後に品物が変更された場合は該当の一括更新が失敗するため、確認からやり直してください。先に補完済みの品物は再実行時に除外されます。
