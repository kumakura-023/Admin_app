# アーキテクチャ概要（現状の設計意図と言語化）

## 1. レイヤー構成（責務の分離）

```
AppRootView
  └─ Navigation/TabStateViewModel (UIナビ状態)
  └─ Views (SwiftUI画面)
      └─ ViewModels (画面状態・表示用変換)
          └─ Domain (純粋データモデル + Repositoryプロトコル)
              └─ Repository実装（※このリポジトリ内では未配置）
Utilities (日付・進捗などの純粋関数)
```

- `AppRootView.swift`
  - ルート構成・タブ・NavigationStackの配線。
  - リポジトリ実装の注入ポイント（`InMemoryGoalRepository`）と、ライフサイクル管理（`AppLifecycleManager`）を保持。
- `Navigation/TabStateViewModel.swift`
  - タブ選択とタブごとのNavigationPathを持つUI専用の状態管理。
- `Views/*`
  - SwiftUI View。UIの組み立てと描画に専念。
  - 状態は`@StateObject`のViewModelから取得し、ユーザー操作をViewModelに委譲するのが前提。
- `ViewModels/*`
  - 画面表示に必要な状態を`@Published`として保持。
  - DomainのモデルをView向けの`ViewData`に変換するロジックがここに集中。
  - Repositoryプロトコルに依存し、実装には依存しない（依存性注入前提）。
- `Domain/Models.swift`
  - 仕様上の実体データ（Goal / Milestone / WeeklyObjectiveなど）。
  - 依存関係なしの純粋なデータ構造。
- `Domain/Repositories.swift`
  - データ取得/保存のインターフェイス定義。
  - 実装はこのリポジトリには存在しない（テスト内ではMockが存在）。
- `Utilities/*`
  - 進捗率、日付フォーマット、残日数計算などの純粋関数。

## 2. データの流れ（作成・取得・更新・表示）

### 現在確認できる「取得 → 表示」の流れ

```
View (OverviewView / WeeklyExecutionView)
  └─ task { ViewModel.load(...) }
        └─ Repository.fetch(...)
              └─ Domainモデル取得
        └─ ViewModelがViewDataへ変換
  └─ ViewがViewDataを描画
```

- `OverviewView` → `OverviewViewModel.load(...)`
  - `GoalRepository.fetchGoals()` と `WeeklyObjectiveRepository.fetchWeeklyObjectives(...)` を並列で取得。
  - `WeeklyFocusViewData` と `GoalCardViewData` へ変換してUI表示。
- `WeeklyExecutionView` → `WeeklyExecutionViewModel.load(...)`
  - `MilestoneRepository.fetchActiveMilestone(...)` と `WeeklyObjectiveRepository.fetchWeeklyObjectives(...)` を取得。
  - `ActiveMilestoneViewData` / `ObjectiveViewData` / `CompletedObjectiveViewData` へ変換。

### 「作成・更新」の流れ（テストから推測される設計）

テストには `AddGoalViewModel` / `AddWeeklyObjectiveViewModel` / `MilestoneCreationViewModel` 等の存在が示唆されていますが、
本リポジトリには実装ファイルがありません。設計意図としては以下が想定されます。

```
View (入力画面)
  └─ ViewModel (バリデーション + 入力保持)
        └─ Repository.create / update
              └─ Domainモデル生成/更新
  └─ Viewが結果を反映
```

## 3. 「状態」と「ロジック」の所在

### 状態（state）を持つ層

- `View`：
  - `@StateObject`でViewModelを保持。画面に表示する状態の入り口。
- `ViewModel`：
  - `@Published`でUI更新を駆動する状態を保持。
  - 例：`OverviewViewModel.goals`, `WeeklyExecutionViewModel.activeObjectives`。
- `Navigation/TabStateViewModel`：
  - タブ選択状態と各タブのナビゲーション履歴を保持。

### ロジック（logic）を持つ層

- `ViewModel`：
  - Domainモデル → ViewData 変換ロジック（UIに合わせた変形）。
  - データの取得順序・並列取得・フィルタリング。
- `Utilities`：
  - 日付や進捗計算など、画面共通の純粋関数。
- `View`：
  - 画面構成ロジック（レイアウト・UI構成）はここだが、ビジネスロジックは置かれていない。

## 4. 依存関係の方向（単方向か・双方向か）

### 単方向データフロー

現状は **単方向** で統一されています。

```
View → ViewModel → Repository(Protocol) → Domain
                             ↑
                         Utilities
```

- ViewはViewModelの`@Published`を監視して描画するだけ。
- ViewModelはRepositoryプロトコルに依存し、実装には依存しない。
- Domainは最下層で、他層へ依存しない。

### 双方向依存の有無

- 明示的な循環依存は存在しません。
- ただし `AppRootView` がリポジトリ実装を直接生成して注入しており、
  ルート構成が「依存の組み立て」責務を負っています。  
  ここを変更すると、ViewModelへの依存注入が壊れる可能性があります。

## 5. 触ると壊れるポイント（設計上の脆い接点）

- `AppRootView.swift`：
  - 依存性注入の根本。ここを変えると各画面のRepository注入が変わる。
  - 参照されている `InMemoryGoalRepository` / `AppLifecycleManager` / `MomentumView` / `ReflectionView` が
    本リポジトリ内に存在しないため、実体が別場所にあるか、現状未配置の可能性が高い。
- `Domain/Repositories.swift`：
  - ViewModelはここに依存。メソッドシグネチャ変更でViewModelが即座に崩れる。
- `ViewModels/*`：
  - ViewData構造がViewに直結。プロパティ変更は該当Viewを壊す。
- `Utilities/*`：
  - 一見独立だが、ViewModelが直接利用しているため、計算仕様を変えるとUIの表示が変わる。

## 6. 現状のギャップ（理解のために明示しておく点）

以下の型/実装は参照されているがリポジトリ内に見当たりません。

- `InMemoryGoalRepository`
- `AppLifecycleManager`
- `MomentumView`
- `ReflectionView`
- テストに登場する `AddGoalViewModel` / `RoadmapViewModel` / `MilestoneCreationViewModel` など
- `GoalCreateInput` / `MilestoneCreateInput` / `WeeklyObjectiveCreateInput` / `MilestoneStatusUpdateInput` など

これらが別モジュール/別リポジトリにあるのか、未コミットなのかで
全体設計の完成度が大きく変わります。  
次の理解ステップでは、この欠落部分の所在確認が必須です。
