# タスク2：ファイル単位の責務整理

## ファイル構成
```
Admin_app/
  AppRootView.swift
  Navigation/
    TabStateViewModel.swift
  Domain/
    Models.swift
    Repositories.swift
  ViewModels/
    OverviewViewModel.swift
    WeeklyExecutionViewModel.swift
  Views/
    OverviewView.swift
    WeeklyExecutionView.swift
    Components/
      GoalCardView.swift
      ObjectiveCardView.swift
  Utilities/
    DateFormatting.swift
    ProgressUtils.swift
  Tests/
    Admin_appTests/
      OverviewViewModelTests.swift
      WeeklyExecutionViewModelTests.swift
  docs/
    design/
      architecture_overview.md
      task2_file_responsibilities.md
      task3_implicit_rules.md
      task4_change_impact.md
      task5_risks.md
    prompt/
      20260108_design.md
```

## AppRoot / DI周辺

### `AppRootView.swift`
- 責務: アプリ全体のルート構成、タブ配列、NavigationStackの束ね、依存注入の起点。
- 知ってよいこと: タブ構成、各タブのルートView、リポジトリ実装の生成方法。
- 知ってはいけないこと: 画面固有のロジック、Domainの詳細仕様、ViewModel内部の表示変換。
- 依存先: `Navigation/TabStateViewModel.swift`、`Views/*`、`InMemoryGoalRepository`（未配置）、`AppLifecycleManager`（未配置）。
- 依存される側: アプリ起動時の唯一のエントリとして他の全Viewから参照される。
- 変更が壊れやすい点: タブ追加/削除、NavigationPathの扱い変更、DI方式変更。

### `Navigation/TabStateViewModel.swift`
- 責務: タブ選択状態と各タブのNavigationPathの保持。
- 知ってよいこと: タブ種別、NavigationPath。
- 知ってはいけないこと: 画面固有の状態やDomainデータ。
- 依存先: `SwiftUI`。
- 依存される側: `AppRootView.swift`。
- 変更が壊れやすい点: `Tab` enumの変更は全タブ構成とリンク。

## ViewModels

### `ViewModels/OverviewViewModel.swift`
- 責務: Overview画面の状態管理とDomain→ViewData変換。
- 知ってよいこと: `GoalRepository`、`WeeklyObjectiveRepository`、`Goal`/`WeeklyObjective`、日付/進捗計算。
- 知ってはいけないこと: ViewのレイアウトやUI構成。
- 依存先: `Domain/Repositories.swift`, `Domain/Models.swift`, `Utilities/DateFormatting.swift`。
- 依存される側: `Views/OverviewView.swift`, `Views/Components/GoalCardView.swift`（ViewData構造経由）。
- 変更が壊れやすい点: `GoalCardViewData`の構造変更、Repositoryのシグネチャ変更。

### `ViewModels/WeeklyExecutionViewModel.swift`
- 責務: 週次実行画面の状態管理とDomain→ViewData変換。
- 知ってよいこと: `MilestoneRepository`、`WeeklyObjectiveRepository`、`Milestone`/`WeeklyObjective`。
- 知ってはいけないこと: UIの詳細配置・色・フォント。
- 依存先: `Domain/Repositories.swift`, `Domain/Models.swift`, `Utilities/DateFormatting.swift`, `Utilities/ProgressUtils.swift`。
- 依存される側: `Views/WeeklyExecutionView.swift`, `Views/Components/ObjectiveCardView.swift`（ViewData構造経由）。
- 変更が壊れやすい点: ViewData構造変更、進捗計算ロジック変更。

## Views

### `Views/OverviewView.swift`
- 責務: Overview画面のUI組み立てとViewModelの起動。
- 知ってよいこと: `OverviewViewModel`、`WeeklyFocusViewData`、`GoalCardViewData`。
- 知ってはいけないこと: Repository実装やDomainの生データ構造。
- 依存先: `ViewModels/OverviewViewModel.swift`, `Views/Components/GoalCardView.swift`。
- 依存される側: `AppRootView.swift`。
- 変更が壊れやすい点: `ViewModel.load`呼び出しのタイミング変更、ViewData構造変更。

### `Views/WeeklyExecutionView.swift`
- 責務: Weekly Execution画面のUI組み立てとViewModelの起動。
- 知ってよいこと: `WeeklyExecutionViewModel`、`ActiveMilestoneViewData`、`ObjectiveViewData`。
- 知ってはいけないこと: Repository実装やDomainの生データ構造。
- 依存先: `ViewModels/WeeklyExecutionViewModel.swift`, `Views/Components/ObjectiveCardView.swift`。
- 依存される側: `AppRootView.swift`。
- 変更が壊れやすい点: `ViewModel.load`呼び出しのタイミング変更。

### `Views/Components/GoalCardView.swift`
- 責務: GoalカードUIの描画。ロジックはViewDataに依存。
- 知ってよいこと: `GoalCardViewData`の構造。
- 知ってはいけないこと: RepositoryやDomainモデル。
- 依存先: `ViewModels/OverviewViewModel.swift`（ViewData型）。
- 依存される側: `Views/OverviewView.swift`。
- 変更が壊れやすい点: `GoalCardViewData`のプロパティ変更。

### `Views/Components/ObjectiveCardView.swift`
- 責務: ObjectiveカードUIの描画。ロジックはViewDataに依存。
- 知ってよいこと: `ObjectiveViewData`の構造。
- 知ってはいけないこと: RepositoryやDomainモデル。
- 依存先: `ViewModels/WeeklyExecutionViewModel.swift`（ViewData型）。
- 依存される側: `Views/WeeklyExecutionView.swift`。
- 変更が壊れやすい点: `ObjectiveViewData`のプロパティ変更、`WeeklyObjectiveStatus`の変更。

## Domain

### `Domain/Models.swift`
- 責務: アプリの業務データ定義（Goal/Milestone/WeeklyObjective等）。
- 知ってよいこと: 仕様上のデータ構造のみ。
- 知ってはいけないこと: UI/Repository/SwiftUI。
- 依存先: `Foundation`。
- 依存される側: ViewModels、Repository実装、Tests。
- 変更が壊れやすい点: プロパティ追加・型変更はViewModel/Repository/テストに波及。

### `Domain/Repositories.swift`
- 責務: データ取得・保存の契約（プロトコル）。
- 知ってよいこと: Domainモデルの型と取得/保存の責務のみ。
- 知ってはいけないこと: 具体実装（InMemory/DB/Cloud）やUI。
- 依存先: `Foundation`, `Domain/Models.swift`。
- 依存される側: ViewModels、Repository実装、Tests。
- 変更が壊れやすい点: メソッド追加/変更は実装側・ViewModel側が同時に修正必要。

## Utilities

### `Utilities/ProgressUtils.swift`
- 責務: 進捗率/割合の純粋計算。
- 知ってよいこと: 数値計算のみ。
- 知ってはいけないこと: DomainモデルやUI。
- 依存先: `Foundation`。
- 依存される側: `WeeklyExecutionViewModel.swift`。
- 変更が壊れやすい点: 計算ロジック変更でUI表示が変化。

### `Utilities/DateFormatting.swift`
- 責務: 日付のフォーマット・残日数計算の純粋関数。
- 知ってよいこと: 日付/Calendar/Locale。
- 知ってはいけないこと: ViewModelやViewの状態。
- 依存先: `Foundation`。
- 依存される側: `OverviewViewModel.swift`, `WeeklyExecutionViewModel.swift`。
- 変更が壊れやすい点: 日付形式変更は表示の意味が変わる。

## テスト（参考）

`GoalAppTests/*` と `GoalAppUITests/*` は設計意図の補助資料。
ただし、テスト内で参照される型が本リポジトリに存在しないため、
実装とテストの整合性は保証されていません。
