# ToDo List

## 外部プラグインのbuilt-in Kotlin対応版への更新

- KGP未対応の外部プラグイン（home_widget、workmanager_android）がbuilt-in Kotlin対応版に更新されたら対応する

## 依存パッケージの更新保留（上流・SDKの対応待ち）

[PR #600](https://github.com/taka-016/memora/pull/600)で更新できなかった9件を、以下の条件で再検討する。互換性のある組み合わせが解決できたら対象の依存制約と`pubspec.lock`を更新し、解消した項目を削除する。

- `build`・`build_runner`・`build_config`・`built_collection`：Mockitoが`build <5`の制約を解消したら、`build 5`を要求する新しい`build_runner`と、それに制約される生成用パッケージをまとめて更新する。
- `cross_file`：`file_picker`・`share_plus`とそれらの実装パッケージが0.4系以降に対応したら更新する。
- `dbus`・`gsettings`：`geolocator_linux`・`geoclue`が`dbus`の0.7系制約を解消したら、0.8系を要求する`gsettings`とまとめて更新する。
- `material_color_utilities`・`test_api`：Flutter・`flutter_test`が固定するバージョンが進んだら、Flutter SDKの更新に合わせて更新する。

---

## 検討保留（実装タスクとは別枠・方針未決定）

この節は、実装できる粒度に達していない検討事項と調査結果の保管先とする。既存の実装タスクとは区別し、ユーザーが方針を決めるまで実装に着手しない。

### AndroidリリースAPKのリソース削減・Dartデバッグ情報の外出し（採用未決定）

- `android/app/build.gradle.kts`のリソース削減は無効のまま。採用する場合は、コード削減のみの場合と同じ条件でAPKを比較し、追加の削減量と影響を確認する。[Android公式資料](https://developer.android.com/topic/performance/app-optimization/enable-app-optimization)
- `flutter_local_notifications`は通知アイコンの保持設定を要求している。現在の`ic_stat_calendar`はDartから名前で指定しており、アプリ独自のリソース保持設定はないため、リソース削減時は保持対象とする。online／offlineの利用可能な機能ごとに、通知・通知からの起動・全Androidウィジェットの表示と操作、バックグラウンド更新をリリース版で確認する。[プラグイン公式資料](https://pub.dev/packages/flutter_local_notifications#release-build-configuration)
- Dart側は`--split-debug-info`によるデバッグ情報の外出しも削減候補になる。採用時はビルドに対応するシンボルを別途保存し、障害時にスタックトレースを復元できる運用を決める。難読化の採用とは分けて判断する。[Flutter公式資料](https://docs.flutter.dev/perf/app-size#reducing-app-size)

### Firestoreの読み取り削減の追加候補（優先度5以降）

年表・旅行は現在少量だが、全履歴取得と広範囲の再取得を続けると蓄積に比例して読み取りが増える。以下は対応未決定の検討事項とする。

- **5. 年表の全年取得・広範囲の再取得**: グループと各メンバーのメモは全年分、旅行は初期状態で前後5年の計11年分を問い合わせる。復帰時の1分間隔の抑制を超えた更新や旅行保存時のProvider全体の無効化で再取得が増える。表示・追加表示する期間への限定と、変更したメンバー・グループ・年だけの更新を検討する。
- **6. グループID取得のための全メンバー取得**: 通知の所属ID取得でも画面用の全メンバー付きグループ取得を使う。認可文書のIDだけを取得する経路と、画面間の取得済みデータの共有を検討する。
- **8. 旅行保存時の全子データ取得・再作成**: タイトルだけの変更でも全場所・全タスク・全旅程を取得し、削除・再作成する。基本情報と子データの変更の分離を、既存の競合検出・一括保存を維持する範囲で検討する。
- **9. DVCの全履歴取得**: 計算画面は全契約・限定ポイント・利用履歴、年表は全利用履歴を取得する。過去の利用が現在の残高へ影響するため、必要期間と繰越情報の扱いを決めてから取得範囲の限定を検討する。
- **期間クエリのインデックス読み取り（影響未計測）**: カレンダーの開始・終了日時の2項目に範囲条件があり、返却文書以外の読み取りも増える可能性がある。Query Explainで走査量を確認してから、クエリ・インデックスの変更要否を判断する。
