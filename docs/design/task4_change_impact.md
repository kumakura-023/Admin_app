# タスク4：変更時の影響マップ

## 新しい画面を追加する
- 触るファイル:
  - `AppRootView.swift`（タブ/NavigationStackへの追加）
  - `Navigation/TabStateViewModel.swift`（`Tab` enumとNavigationPathの追加）
  - `Views/*`（新画面のView）
  - `ViewModels/*`（新画面のViewModel）
  - `Domain/Repositories.swift`（必要なら新しい取得/保存メソッド）
- なぜ触る必要があるか:
  - ルートからの遷移経路が `TabView` に固定されているため、タブ追加は必須。
  - ViewModelがRepositoryに依存する設計なので、データ取得が必要なら契約追加が必要。

## 既存Domain Modelにフィールド追加
- 触るファイル:
  - `Domain/Models.swift`（新フィールド追加）
  - Repository実装（本リポジトリ外の可能性あり）
  - `ViewModels/*`（ViewData変換で新フィールド利用するなら）
  - `Views/*`（表示に使う場合）
  - `GoalAppTests/*`（新フィールドが必要なテストの修正）
- なぜ触る必要があるか:
  - Domainモデルは基盤データなので、RepositoryとViewModel両方に伝播する。
  - `Codable`により、保存/読み込み時の互換性問題が出る可能性。

## RepositoryをInMemoryから永続化DB/Cloudに置き換える
- 触るファイル:
  - Repository実装（新しい実装クラスの作成）
  - `AppRootView.swift`（DIで差し替え）
  - 追加で必要なら `Domain/Repositories.swift`（API拡張）
  - テスト（InMemory専用テストの差し替え）
- なぜ触る必要があるか:
  - ViewModelはプロトコル依存なので、**実装の差し替えのみで基本的にUIは影響なし**。
  - ただし取得/保存のタイミングや失敗時挙動が変わるとViewModel側の表示が変化する。

## ViewModelのライフサイクルを変更する
- 触るファイル:
  - `Views/OverviewView.swift`, `Views/WeeklyExecutionView.swift`（`@StateObject`/`.task`の変更）
  - `ViewModels/*`（初期化時ロードなどの設計にする場合）
- なぜ触る必要があるか:
  - `@StateObject`はViewの生成と紐付くため、変更すると再生成・再ロードのタイミングが変わる。
  - `.task` をやめて `init` でロードすると、View再描画で二重ロードが起きる可能性。
