# Screens/Goals フォルダ：責務・機能割り当て（確定版 v1.1）

本ドキュメントは Goals フォルダ配下の各 Screen / Flow ファイルについて、
**担う責務・機能・遷移範囲を確定仕様として整理**したもの。

参照元：
- app_spec.md
- design.md
- function.md

---

## Goalsフォルダ全体の責務

- Goal を起点に  
  **Goal → Milestone → WeeklyObjective**  
  という「計画〜週次実行」レイヤを扱う
- 日次ログ（DailyLog）は直接扱わず、**TodayScreen への導線のみ提供**
- 起動時モーダル（期限通知）は **通知専用（案B）**
- 自動的な FAILED 遷移は行わない（すべて明示操作）

---

## 1. GoalListScreen.swift

### 役割
Goals タブのルート画面。

### 責務
- Goal 一覧の表示
- AddGoalSheet の表示
- Goal 選択 → GoalDetailScreen への遷移
- 起動時の **期限通知モーダル（DueTodayModal）を表示**

### 補足
- DueTodayModal は「通知のみ」
- 操作（完了/未達など）は一切ここで行わない

---

## 2. AddGoalSheet.swift

### 役割
Goal 新規作成モーダル。

### 責務
- 入力フォーム管理
  - title（必須）
  - dueDate（必須）
  - 定量条件：**数値 + 単位（固定）**
  - currentValue（任意）
- バリデーション
- 保存成功時に dismiss + refresh 通知

---

## 3. GoalDetailScreen.swift

### 役割
Goal の詳細表示と Roadmap への入口。

### 責務
- Goal 情報表示
- RoadmapScreen への遷移

### 非責務
- Milestone 作成はここでは行わない hint のみ

---

## 4. RoadmapScreen.swift

### 役割
Goal に紐づく Milestone を Roadmap 形式で表示。

### 責務
- Goal 固定ヘッダー表示
- Milestone 一覧表示
  - **下から積む**
  - Goal は常に追従表示
- AddMilestoneSheet の表示
- Milestone 選択 → MilestoneDetailScreen へ遷移

---

## 5. AddMilestoneSheet.swift

### 役割
Milestone 新規作成モーダル。

### 責務
- 入力フォーム管理
  - title
  - dueDate
  - 定量条件
- バリデーション
  - Goal と同日禁止
  - Goal 期限超過禁止
  - **UI レベルで入力不可にする**
- 保存後 Roadmap を更新

---

## 6. MilestoneDetailScreen.swift

### 役割
Milestone の状態管理ハブ。

### 責務
- Milestone 情報表示
- WeeklyExecutionScreen への遷移
- MilestoneStatusDialog の表示（完了/未達）

---

## 7. WeeklyExecutionScreen.swift

### 役割
Milestone 配下の WeeklyObjective 一覧。

### 責務
- WeeklyObjective 一覧表示
- AddWeeklyObjectiveSheet の表示
- WeeklyObjective 選択 → WeeklyObjectiveDetailScreen
- 日次ログ入力 → **TodayScreen へ遷移**

---

## 8. AddWeeklyObjectiveSheet.swift

### 役割
WeeklyObjective 新規作成モーダル。

### 責務
- 入力フォーム管理
  - title
  - weekStartDate（月曜起点）
  - dueDate：**週末固定**
- milestoneId への紐づけ
- 保存後 WeeklyExecution を更新

---

## 9. WeeklyObjectiveDetailScreen.swift

### 役割
WeeklyObjective の状態確定画面。

### 責務
- WeeklyObjective 情報表示
- 状態更新（明示操作のみ）
  - DONE
  - 持ち越し（次週へ移動 / 複製）
  - FAILED（必要な場合のみ）
- PENDING_REVIEW の解消をここで行う

### 補足
- 起動時モーダルでは処理しない（案B）

---

# Milestone Status Flow（Flows）

---

## 10. MilestoneStatusDialog.swift

### 役割
Milestone 状態選択の入口。

### 責務
- 選択肢は **完了 / 未達 のみ**
- 未達選択時 → MilestoneRetryChoiceScreen へ遷移

---

## 11. MilestoneRetryChoiceScreen.swift

### 役割
未達後の再計画分岐選択。

### 責務
次の3択を提示：

1. 内容を変えて再チャレンジ
2. 日程を変えて再チャレンジ
3. 次へ進む（スキップ）

---

## 12. EditMilestoneContentScreen.swift

### 役割
内容変更による再チャレンジ。

### 責務
- title / 定量条件 / dueDate の編集
- **同一 Milestone を更新**
- 更新後は PLANNED に戻す

---

## 13. EditMilestoneScheduleScreen.swift

### 役割
日程変更による再チャレンジ。

### 責務
- dueDate のみ編集
- 同一 Milestone を更新

---

## 14. SkipMilestoneConfirmDialog.swift

### 役割
スキップ最終確認。

### 責務
- スキップ確認
- **期限順で連続スキップ禁止判定**
- 禁止時は再計画を促す

---

## 起動時モーダル（DueTodayModal）の扱い

- 表示場所：**GoalListScreen**
- 役割：通知のみ
- タップ時：
  - WeeklyObjective → WeeklyObjectiveDetailScreen
  - Milestone → MilestoneDetailScreen

---

## 状態遷移ポリシーまとめ

- 自動 FAILED はしない
- 期限到来：
  - WeeklyObjective → PENDING_REVIEW
  - Milestone → ユーザー操作待ち
- 状態確定はすべて詳細画面で明示操作
