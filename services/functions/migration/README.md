# 登録文書へのメンバーIDの補完

既存のオンライン環境で、所属制限の適用前に一度実行する。本人登録・招待受理・メンバー削除を停止してから作業する。Firestoreの読み書きとFirebase Authenticationのアカウント一覧取得ができるアカウントでアプリケーションのデフォルト認証情報を設定し、対象のプロジェクトIDを確認する。

1. リポジトリ直下から `cd services/functions` を実行し、Node.js 24で `npm ci` を実行する。
2. `node migration/registrations.cjs <プロジェクトID> --check` で登録文書数と補完対象数を確認する。
3. `node migration/registrations.cjs <プロジェクトID> --apply` でFirebase Authenticationに存在するアカウントに紐づいたメンバーについて、不足するドキュメントの作成と `memberId` の補完を行う。
4. 再び `--check` を実行し、`pending` が0件であることを確認する。

全メンバーと登録文書を読み取る。アカウントの重複や本人との不一致があれば書き込まず終了する。対象を確認して原因を解消後、手順2から再実行する。既存の招待コードは補完しない。
