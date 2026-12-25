# 旅行日と誕生日の一括変換

リポジトリのルートで Node.js 24 を使う。対象は `.firebaserc` の既定プロジェクトの既定データベース。旅行の開始日・終了日と、メンバー・削除済みメンバー・グループ所属情報の誕生日のタイムスタンプを日本時間の YYYY-MM-DD に変換する。

1. `npm ci --prefix services/functions` で依存を用意し、対象を更新できるアカウントで `gcloud auth application-default login` を実行する。
2. メンテナンスを開始し、書き込みを停止してバックアップを取る。
3. `node services/functions/scripts/migrate_dates.cjs` でプロジェクトと対象件数を確認する。
4. `node services/functions/scripts/migrate_dates.cjs --apply PROJECT_ID` の PROJECT_ID を確認した値に置き換えて実行する。
5. 手順3で各対象が0件になったことを確認し、新形式に対応するアプリへの切り替え後にメンテナンスを解除する。

途中で失敗した場合は原因を解消して手順3から再開する。更新はドキュメント単位で行い、変換済みの値と未設定値は維持する。旧版の旅行期間検索は変換後のデータを取得できない。
