# タスク5：設計上のリスク・技術的負債（優先度付き）

## 高（今すぐ認識しておくべき）
- **参照されている型がリポジトリに存在しない**
  - `InMemoryGoalRepository`, `AppLifecycleManager`, `MomentumView`, `ReflectionView` など。
  - テストに登場する `AddGoalViewModel`, `RoadmapViewModel` 等も未配置。
  - どこに実装があるか不明のため、全体設計の整合性判断ができない。
- **Repositoryプロトコルとテストの期待が不一致**
  - テストは `create` / `updateStatus` などを前提にしているが、`Domain/Repositories.swift` には定義がない。
  - 実装/テスト/設計のどれかが古い可能性が高い。
- **DIの入口が`AppRootView`に固定**
  - 依存の差し替えや環境切り替えが困難。
  - ルートを触ると影響範囲が大きい。

## 中（スケール時に影響が出やすい）
- **エラーが握りつぶされる設計**
  - `try?` によりエラー原因がUIに出ず、デバッグコストが高い。
- **Repositoryがnilの場合に無言で空表示**
  - 注入忘れがあっても動作するため、不具合の発見が遅れる。
- **ViewDataがViewと密結合**
  - ViewData構造変更が即座にUIへ波及し、変更に弱い。

## 低（今は問題ないが後で詰む可能性）
- **DateFormatterの都度生成**
  - パフォーマンス問題が出る規模になった際にボトルネックになる。
- **IDがString固定**
  - UUID/Intなど別形式に変更したい場合、全域変更が必要。
