# app_spec.md 追記仕様（Goals / Weekly / 起動時モーダル関連）

本セクションは、設計整理および画面責務整理の過程で確定した
**追加仕様・補足仕様**をまとめたものである。
既存仕様を上書きするものではなく、明示されていなかった挙動・制約を補完する。

---

## 1. 起動時モーダル（DueTodayModal）の仕様確定

### 表示タイミング
- Goals タブのルート画面（GoalListScreen）表示時に出現する

### 役割
- **通知専用**
- 期限到来（当日・超過）の Goal / Milestone / WeeklyObjective を一覧表示する

### 操作制限
- モーダル内では以下を行わない
  - DONE / FAILED / SKIPPED 等の状態確定
  - 期限変更・再計画操作

### 遷移
- アイテムタップ時の遷移先
  - WeeklyObjective → WeeklyObjectiveDetailScreen
  - Milestone → MilestoneDetailScreen
  - Goal → GoalDetailScreen

---

## 2. WeeklyObjective の期限・状態仕様の補足

### 期限仕様
- WeeklyObjective の dueDate は **週末固定**とする
- weekStartDate は週の開始日（月曜起点）を保持する

### 状態遷移ポリシー
- 期限到来時に自動で FAILED にはしない
- 期限超過時は `PENDING_REVIEW` 状態となる

### 状態確定場所
- DONE / FAILED / 持ち越し（次週へ移動）は
  **WeeklyObjectiveDetailScreen でのみ明示操作**により確定する

---

## 3. WeeklyObjective → DailyLog 導線の確定

- Goals 配下の画面から日次ログを扱う場合、
  **TodayScreen に遷移する**
- DailyLog の直接編集画面を Goals 側から開かない

---

## 4. Milestone 再計画フローの仕様明確化

### 未達（FAILED）後の再計画分岐
Milestone が未達となった場合、次の3択のみを提供する：

1. 内容を変えて再チャレンジ  
2. 日程を変えて再チャレンジ  
3. 次へ進む（スキップ）

### 実装方針
- 再計画は **同一 Milestone を更新する**
- 新規 Milestone を作り直すフローは採用しない

---

## 5. Milestone 編集仕様の補足

### 内容変更（EditMilestoneContent）
- 編集可能項目
  - title
  - 定量条件
  - dueDate
- 更新後は status を `PLANNED` に戻す

### 日程変更（EditMilestoneSchedule）
- 編集可能項目
  - dueDate のみ
- 内容・定量条件は変更しない

---

## 6. Milestone / Goal の期限制約のUI方針

- 以下の制約は **UI レベルで入力不可**とする
  - Milestone の dueDate が Goal の dueDate と同日
  - Milestone の dueDate が Goal の dueDate を超過
- 保存時のエラーではなく、入力段階で選択不可にする

---

## 7. Roadmap 表示仕様の確定

- Milestone は **期限順で「下から積む」表示**
- Goal は Roadmap 画面内で常に追従・固定表示される

---

## 8. MilestoneStatusDialog の選択肢制限

- MilestoneStatusDialog の選択肢は以下の2つのみとする
  - 完了（DONE）
  - 未達（FAILED）
- 保留・スキップは直接選択させず、未達後フローで扱う

---

## 9. 定量条件入力形式の統一

- Goal / Milestone の定量条件は
  **「数値 + 単位」形式で固定**
- 自由記述や複数指標は扱わない

---

## 10. 連続スキップ判定ルールの補足

- Milestone のスキップ可否判定は
  **期限順で見た直前の Milestone** を基準とする
- 直前 Milestone が SKIPPED の場合、スキップを禁止する

---

## 11. 自動状態変更に関する共通原則（再掲・明確化）

- Goal / Milestone / WeeklyObjective いずれも
  **自動で FAILED にはしない**
- 状態確定は必ずユーザーの明示操作による

---

