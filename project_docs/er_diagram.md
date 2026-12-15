# ER図

オンライン版のFirestoreルールと保証範囲は[ADR-012](adr/adr-012-firestore-access-without-document-reads.md)を参照。

```mermaid
erDiagram
    app_settings {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK "Firestore文書ID、availability固定"
        integer minimumBuildNumber "最低対応ビルド番号、0は制限なし"
        boolean isMaintenance "メンテナンス中ならtrue"
    }
    trip_entries {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        string name
        number year "NOT NULL"
        timestamp startDate
        timestamp endDate
        string memo
    }
    locations {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string tripId FK
        string groupId FK
        string name
        number latitude "NOT NULL"
        number longitude "NOT NULL"
    }
    tasks {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string groupId "オンライン専用・親旅行と同じ保存先"
        string id PK
        string tripId FK "NOT NULL"
        number orderIndex "NOT NULL"
        string parentTaskId FK
        string name "NOT NULL"
        boolean isCompleted "NOT NULL"
        timestamp dueDate
        string memo
        string assignedMemberId FK
    }
    itinerary_items {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string groupId "Firestoreの期間検索用・親旅行と同じ値"
        string id PK
        string tripId FK "NOT NULL"
        string name "NOT NULL"
        timestamp startDateTime
        timestamp endDateTime
        string memo
        string locationId FK
    }
    groups {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string textColor "#RRGGBB、未指定時は自動判定"
        string color "NOT NULL、#RRGGBB"
        string id PK
        string ownerId FK "NOT NULL"
        string name "NOT NULL"
        string memo
    }
    deleted_groups {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string textColor "#RRGGBB、未指定時は自動判定"
        string color "#RRGGBB"
        string id PK "元のグループID"
        string ownerId "NOT NULL"
        string name "NOT NULL"
        string memo
    }
    group_members {
        string displayName "Firestoreのみ、メンバー退避時に削除"
        timestamp birthday "Firestoreのみ、メンバー退避時に削除"
        string gender "Firestoreのみ、メンバー退避時に削除"
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string textColor "#RRGGBB、未指定時は自動判定"
        string color "NOT NULL、#RRGGBB、所属単位"
        string id PK "FirestoreはgroupId:memberId"
        string groupId FK "NOT NULL"
        string memberId FK "NOT NULL"
        boolean isAdministrator "NOT NULL"
        number orderIndex "NOT NULL"
    }
    group_events {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        number year "NOT NULL"
        string memo "NOT NULL"
    }
    members {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string accountId
        string ownerId FK
        string hiraganaFirstName
        string hiraganaLastName
        string kanjiFirstName
        string kanjiLastName
        string firstName
        string lastName
        string displayName "NOT NULL"
        string type
        timestamp birthday
        string gender
        string email
        string phoneNumber
    }
    deleted_members {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK "元のメンバーID"
        string accountId
        string ownerId
        string hiraganaFirstName
        string hiraganaLastName
        string kanjiFirstName
        string kanjiLastName
        string firstName
        string lastName
        string displayName "NOT NULL"
        string type
        timestamp birthday
        string gender
        string email
        string phoneNumber
    }
    member_events {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        string memberId FK "NOT NULL"
        number year "NOT NULL"
        string memo "NOT NULL"
    }
    member_invitations {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK "Firestoreは招待コードと同値"
        string inviteeId FK "NOT NULL"
        string inviterId FK "NOT NULL"
        string invitationCode "NOT NULL"
    }
    membership_operations {
        string id PK "呼び出し元UIDと操作IDのハッシュ"
        string operationId "操作ID"
        string targetId "保存対象ID"
        string fingerprint "操作名と変更要求のハッシュ"
        string invitationCode "招待発行時のみ"
        string[] uids "所属の反映対象UID一覧"
    }
    pending_membership_updates {
        string id PK "membership_operationsの文書IDと対象UIDのハッシュ"
        string operationId "操作ID"
        string uid FK "未反映の対象UID"
    }
    membership_update_locks {
        string id PK, FK "対象UID"
        string owner "ロックを取得した処理のUUID"
        integer expiresAt "排他期限（Unix時刻、ミリ秒）"
    }
    dvc_point_contracts {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        string contractName "NOT NULL"
        timestamp contractStartYearMonth "NOT NULL"
        timestamp contractEndYearMonth "NOT NULL"
        number useYearStartMonth "NOT NULL"
        number annualPoint "NOT NULL"
    }
    dvc_limited_points {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId "NOT NULL・集計用"
        string contractId FK "NOT NULL"
        timestamp startYearMonth "NOT NULL"
        timestamp endYearMonth "NOT NULL"
        number point "NOT NULL"
        string memo
    }
    dvc_point_usages {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId "NOT NULL・集計用"
        string contractId FK "NOT NULL"
        timestamp usageYearMonth "NOT NULL"
        number usedPoint "NOT NULL"
        string memo
    }
    calendar_events {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        string labelType "NOT NULL、group/member/custom"
        string memberId "member種別のみ、所属解除後も保持"
        string labelId FK "custom種別のみ"
        string title "NOT NULL"
        string url "未設定は空文字"
        string memo "改行を保持、未設定は空文字"
        string locationName "未設定は空文字"
        number latitude "未設定はnull"
        number longitude "未設定はnull"
        timestamp startDateTime "NOT NULL"
        timestamp endDateTime "NOT NULL、終日はその日を含まない終了境界"
        boolean isAllDay "NOT NULL"
        int[] notificationMinutesBefore "開始何分前か、0は開始時"
        string recurrenceRule
        string timeZone
    }
    calendar_event_overrides {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string eventId FK "NOT NULL"
        string groupId FK "NOT NULL"
        timestamp originalStartDateTime "NOT NULL、元の回の開始"
        timestamp originalEndDateTime "NOT NULL、元の回の終了・期間検索用"
        boolean isCancelled "NOT NULL、常にtrue"
    }
    shopping_list_items {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        string name "NOT NULL"
        string quantity "未入力は空文字"
        boolean isListed "一覧表示中はtrue"
        timestamp purchasedAt "最終購入日時、履歴がなければnull"
        integer version "NOT NULL、1以上"
    }
    calendar_labels {
        timestamp createdAt "作成日時、SQLiteはcreated_at"
        timestamp updatedAt "更新日時、SQLiteはupdated_at"
        string id PK
        string groupId FK "NOT NULL"
        string name "NOT NULL"
        string color "NOT NULL、#RRGGBB"
        string textColor "NOT NULL、#RRGGBB"
        integer sortOrder "NOT NULL、0以上"
    }


    trip_entries ||--o{ locations : "id → tripId"
    trip_entries ||--o{ tasks : "id → tripId"
    trip_entries ||--o{ itinerary_items : "id → tripId"
    tasks ||--o{ tasks : "id → parentTaskId"
    tasks ||--|| members : "assignedMemberId → id"
    locations |o--o{ itinerary_items : "id → locationId"
    groups ||--o{ group_members : "id → groupId"
    groups ||--o{ group_events : "id → groupId"
    groups ||--o{ member_events : "id → groupId"
    groups ||--o{ trip_entries : "id → groupId"
    groups ||--o{ locations : "id → groupId"
    group_members ||--|| members : "memberId → id"
    members ||--o{ member_events : "id → memberId"
    members ||--o{ members : "id → ownerId"
    members ||--o{ groups : "id → ownerId"
    members ||--o{ member_invitations : "id → inviteeId"
    members ||--o{ member_invitations : "id → inviterId"
    groups ||--o{ dvc_point_contracts : "id → groupId"
    dvc_point_contracts ||--o{ dvc_limited_points : "id → contractId"
    dvc_point_contracts ||--o{ dvc_point_usages : "id → contractId"
    groups ||--o{ calendar_events : "id → groupId"
    groups ||--o{ calendar_labels : "id → groupId"
    groups ||--o{ shopping_list_items : "id → groupId"
    calendar_labels ||--o{ calendar_events : "id → labelId"
    calendar_events ||--o{ calendar_event_overrides : "id → eventId"
    membership_operations ||--o{ pending_membership_updates : "操作ごとの未反映アカウント"
    externally_managed_accounts ||--o{ pending_membership_updates : "id → uid"
    externally_managed_accounts ||--o| membership_update_locks : "id → id"
    externally_managed_accounts ||--|| members : "id → accountId"
```

## 図の補足

- `membership_operations`（保存結果）、`pending_membership_updates`（未反映の所属）、`membership_update_locks`（アカウントごとのロック）はオンライン版専用のFirestoreコレクション。
- 図は共通の業務モデルを示す。SQLiteの物理定義・制約・インデックスは[`offline_schema.drift`](../lib/infrastructure/database/offline_schema.drift)を参照。
- `app_settings/availability`はオンライン専用の利用停止設定。文書が未作成なら`minimumBuildNumber: 0`・`isMaintenance: false`として扱う。SQLiteやオフラインバックアップには含めない。
- オンライン版の本人のメンバー情報は `members.accountId` で取得する。所属グループと管理者設定は `group_members` に保持する。
- `member_account_registrations` はアカウントIDを文書IDとし、共通の作成日時・更新日時を持つ文書。アプリでの本人の登録と招待受理が同時に確定することを防ぐために作成し、本人のメンバー情報を探すときは使わない。
- `member_events`はグループとメンバーの両方に属し、`groupId`・`memberId`・`year`の組ごとに1件のメモを持つ。同じメンバー・同じ年でもグループごとに別の記録を保持する。
- `deleted_groups`・`deleted_members`はFirestoreの専用コレクションとSQLiteの専用テーブルに対応する。親の退避時は、元のドキュメントID・行IDをそのまま主キーにし、親の全フィールドを保存する。Firestoreでは取得データをそのまま保存し、`createdAt`・`updatedAt`やオンラインの`version`を含むフィールドを欠落させない。通常テーブルの親は残さず、退避保存と元データ削除を原子的に行う。
- 図の通常グループ・メンバーへの関連線は元のIDによる論理的な関係を示す。退避後は同じIDの親が削除済み保存先にあり、関連データ・所属・タスク担当のIDは変更しない。通常の取得で退避先を参照して親を表示せず、削除済み一覧や復活機能は提供しない。
- SQLiteでは通常の`groups`・`members`を参照する外部キーを設けず、`owner_id`・`group_id`・`member_id`・`assigned_member_id`を値として保持する。親削除による連鎖削除・担当解除・所有者参照による削除拒否をなくす。旅行内のタスク・旅程、タスクの親子、予定・個別回・ラベル、DVC契約と利用データの外部キーは維持する。退避テーブルから通常テーブルへの外部キーも設けない。
- 繰り返し予定は`calendar_events.recurrenceRule`（RRULE形式）から展開する。「この回だけ変更」は元の回を取り消し、変更内容を独立した通常予定として保存する。通常予定は元の系列・回への紐付けを持たず、元系列の変更・削除から独立する。復元・リセット操作は提供しない。
- `calendar_event_overrides`は取消情報だけを持つ。系列IDと正規化した元の開始日時で回を識別し、元の終了日時も保持して複数日にまたがる取消を期間取得する。Firestoreの文書IDは系列IDと元の開始日時（マイクロ秒）の組で一意にする。終日の日時はUTCの年月日として保存する。
- Firestoreの親予定は取消の`overrideIds`と、その予定の任意ラベルを示す`referencedLabelIds`を持つ。系列の変更・分割・削除、取消の更新、独立した通常予定の作成とラベル使用件数の更新を同じトランザクションで保存し、既存の集約単位の競合検出を維持する。

- DVCポイント利用・期間限定ポイントはそれぞれ1つの契約に属し、`contractId`をFirestore・SQLite・バックアップで保持する。`groupId`は親契約と同じ値を保存し、グループの一覧・年表集計に使う。利用履歴または期間限定ポイントがある契約は削除できない。SQLiteでは子から契約への参照を`ON DELETE RESTRICT`とし、DVCの`group_id`は通常グループ削除による連鎖削除を持たせず、退避後もIDと関連データを保持する。

- `calendar_labels`は任意ラベルのみを保存する。固定ラベルは`groups.color`と所属順の`group_members.color`から組み立てる。文字色はそれぞれの`textColor`を使用し、未指定時は背景色から読みやすい白・黒を選ぶ。グループ固定は予定の`groupId`、メンバー固定は`memberId`で参照する。種別に対応しない参照はNULLとする。所属解除・メンバー削除後も固定参照は保持し、再加入時は現在の所属色を使う。`referencedLabelIds`と任意ラベルの使用件数は、系列と独立した通常予定それぞれの任意ラベル参照を集計する。
