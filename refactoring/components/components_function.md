# Components フォルダ：責務・機能割り当て（v1.1 確定版）

本ドキュメントは `Components/` フォルダ配下の各 SwiftUI Component について、  
**担う責務・提供する機能・入力/出力・非責務・設計上の補足**を明文化したものである。

本整理は以下の前提に基づく。

- Components は **表示（View）責務のみ**を担う
- 状態変更・保存・ドメインルール・画面遷移・ガード処理は持たない
- データはすべて親 Screen / ViewModel から注入される
- Components は Today / Calendar / Weekly / Goal など複数画面から再利用される前提

---

## 共通設計ポリシー（Components 全体）

### 担う責務
- データの視覚表現
- ユーザー入力（タップ・選択）の検知
- イベントの外部通知（クロージャ）

### 担わない責務
- Repository 更新
- Domain 状態遷移（DONE / FAILED / SKIPPED 等）
- ナビゲーション制御
- ガード（未入力による離脱防止など）
- 計算ロジック（進捗率、期限判定など）

---

## 1. GoalCard.swift

### 役割
Goal 一覧画面などで使用される **Goal の要約表示カード**。

### 責務
- 以下の Goal 情報をカード形式で表示する
  - Goal タイトル
  - 期限（dueDate）
  - 目標値（数値 + 単位）
  - 現在値（存在する場合）
  - **Goal ステータス（表示のみ）**
- ステータスや期限に応じた視覚的差分
  - 例：期限当日、期限超過、完了済み 等
- カードタップ時のイベント通知

### 想定入力（Props）
- `goalId: GoalId`
- `title: String`
- `dueDate: Date`
- `targetValue: Double`
- `unit: String`
- `currentValue: Double?`
- `status: GoalStatus`
- `onTap: () -> Void`

### 非責務
- ステータス変更操作（DONE/FAILED 等）
- Goal 編集・削除
- モーダルやダイアログの表示制御

### 設計補足
- Goal の状態操作はすべて詳細画面またはフロー側で行う
- Card は「今どんな Goal があるか」を一目で把握させるための存在

---

## 2. MilestoneCard.swift

### 役割
Roadmap 画面で使用される **Milestone 要約カード**。

### 責務
- 以下の Milestone 情報を表示
  - タイトル
  - 期限
  - 定量条件（数値 + 単位）
  - ステータス（PLANNED / DONE / FAILED / SKIPPED / PENDING_REVIEW）
- ステータスに応じた視覚表現の切り替え
- タップイベントの通知

### 想定入力
- `milestoneId`
- `title`
- `dueDate`
- `targetValue`
- `unit`
- `status`
- `onTap`

### 非責務
- 未達時の再計画選択（3択）
- スキップ可否判定
- 状態遷移処理

### 設計補足
- Roadmap の「下から積む」「Goal 固定表示」などの構造は Screen 側責務
- MilestoneCard は常に単体表示に徹する

---

## 3. WeeklyObjectiveRow.swift

### 役割
WeeklyExecution 画面における **週次目標 1 行表示**。

### 責務
- WeeklyObjective の要約情報を行として表示
  - タイトル
  - 週の期間
  - ステータス
  - **進捗率（表示のみ）**
- タップ時に詳細画面へ遷移するためのイベント通知

### 想定入力
- `weeklyObjectiveId`
- `title`
- `weekStartDate`
- `weekEndDate`
- `status`
- `progressRate: Double`（0.0〜1.0 または 0〜100）
- `onTap`

### 非責務
- 進捗率の算出（DailyLog 集計など）
- 状態操作（完了・未達・持ち越し）

### 設計補足
- 進捗率は ViewModel 側で計算済みの値を受け取る
- Row は「今どの週次目標がどこまで進んでいるか」を俯瞰するための UI

---

## 4. DailyLogRow.swift

### 役割
Today / Calendar 画面で使用される **日次ログ 1 件の表示行**。

### 責務
- 日次ログ情報の表示
  - 対象 WeeklyObjective のタイトル
  - 記録値（**分で固定**）
  - 単位（ユーザ指定）
  - メモ（短縮表示）
  - 体調・気分などの補助情報（存在する場合）
- タップ時の入力・編集イベント通知

### 想定入力
- `date`
- `weeklyObjectiveTitle`
- `valueInMinutes: Int`
- `unit: String`
- `memo: String?`
- `onTap`

### 非責務
- 入力フォームの管理
- 「1 日 1 ログ」の制約管理
- 保存処理

### 設計補足
- 時間系ログはすべて **分** を正規単位とする
- 表示上の単位（例：時間換算、回数など）は補助的扱い

---

## 5. DayMarkPicker.swift

### 役割
その日の達成状況を示す **DayMark（5 段階評価）選択 UI**。

### 責務
- **アイコンによる 5 段階評価 UI を内部に完結させて提供**
- 各段階は「その日の達成状況」を意味する
- 現在選択されている DayMark を視覚的に表示
- 選択時に外部へ通知

### 想定入力
- `selected: DayMark?`
- `onSelect: (DayMark) -> Void`

### 非責務
- 未選択時の画面離脱ブロック
- 保存処理

### 設計補足
- アイコン配置・選択状態管理はすべてこの Component 内で完結
- Screen 側は「選ばれた結果」だけを受け取る

---

## 6. ProgressBadge.swift

### 役割
状態・注意・進捗を示す **小型バッジ UI の共通部品**。

### 責務
- 文言・数値をバッジとして表示
- variant に応じた見た目切り替え
  - success / warning / neutral 等
- **進捗率表示（例：75%）にも使用可能**

### 想定入力
- `label: String`
- `variant: BadgeVariant`

### 非責務
- 数値計算
- 表示可否判断

### 設計補足
- 「進捗そのもの」ではなく「進捗の結果をどう見せるか」に責務を限定

---

## まとめ

- Components は **完全に View 層に閉じた存在**
- ドメインルール・計算・状態遷移はすべて上位層に集約
- この整理を前提に、次工程で
  - Screen/ViewModel の責務分離
  - 画面遷移図（uiflow）
  - Domain 集約（DayEntry / WeeklyObjective 集約）
 へ進めることができる
