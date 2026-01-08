# Goal-Oriented Process Management App
## Product Specification & Domain / Use Case Summary

---

## 1. プロダクト概要

本アプリは、従来のToDoアプリではなく  
**長期目標を達成するための「工程管理 × 実行 × 振り返り × AIコーチング」アプリ**である。

- タスク完了ではなく「工程の前進」を扱う
- 管理の最小単位は「週」、設計の主軸は「月」
- 完璧主義や自己嫌悪を誘発しないことを最重要視する

---

## 2. 基本思想（Design Principles）

- ToDoではなく工程管理
- 月 → 週 → 日（痕跡）の階層構造
- 集中対象は「次のマイルストーン」
- 未達は失敗ではなく調整の材料
- AIは管理者ではなく週次・月次のコーチ

---

## 3. 時間表示ルール（Macro / Micro 分離）

### 3.1 Macro（俯瞰）
- **Home画面のみ**
  - 最終目標までの残り日数を表示
  - 人生・全体航路を把握する場所

### 3.2 Micro（実行）
- Weekly / Momentum / Reflection 画面
  - **常に次のアクティブなマイルストーンまでの残り日数のみ表示**
  - 最終目標のカウントダウンは禁止

---

## 4. 用語定義

- **Goal**: 最終目標（例：TOEIC 700点）
- **Milestone**: 期限付き中間関門（例：2/21に600点）
- **MonthlyPlan**: 月次計画の器
- **MonthlyTarget**: 月次の定量目標
- **WeeklyPlan**: 月から派生する週次計画
- **WeeklyObjective**: 週次の実行単位（進捗型）
- **DailyTrace**: 日々の軽い痕跡
- **WeeklyReflection**: 週次の振り返り
- **CoachSession**: 週次AIコーチ（チャット形式）

---

## 5. ドメインモデル（Monthly-first）

### 5.1 Goal
- title, dueDate, description
- status: Active / Archived / Completed

### 5.2 Milestone
- title, targetDate
- metricType, targetValue
- status: Planned / Achieved / Failed / Skipped
- attemptCount, consecutiveFails

**ルール**
- スコア入力で判定
- 2連続未達時は「スキップ禁止」

---

### 5.3 MonthlyPlan
- monthStartDate
- activeMilestoneId
- status: Open / Closed

### 5.4 MonthlyTarget
- metricType, targetValue, achievedValue
- status: InProgress / Achieved

---

### 5.5 WeeklyPlan
- weekStartDate
- monthlyPlanId
- status: Open / Closed

### 5.6 WeeklyObjective
- metricType, targetValue, doneValue
- status: InProgress / Achieved / Carried

**ルール**
- Skipは禁止
- 未達は Carry（回収）または月末で持ち越し

---

### 5.7 DailyTrace
- date, mood?, noteOneLine?
- 入力は任意・超軽量

---

### 5.8 WeeklyReflection
- weeklyPlanId
- bodyMarkdown（空でもOK）

---

### 5.9 CoachSession
- weeklyPlanId
- messages[]
- contextSnapshot

**ルール**
- AI介入は週単位のみ
- user返信は任意

---

## 6. 月 → 週 分割ルール

MonthlyTarget を WeeklyObjective に分配する方法：

- Manual（手動）
- EvenSplit（4等分）
- AIPlan（提案 → 採用）

---

## 7. マイルストーン未達時の選択肢

未達時に選択可能：

1. 内容は同じで日程変更して再チャレンジ
2. 内容（数値）を調整して再チャレンジ
3. 再チャレンジせず次へ進む（※2連続未達時は禁止）

---

## 8. ユースケース（主要コマンド）

### 計画
- CreateGoal
- Add / Update / ReorderMilestone
- CreateMonthlyPlan
- SetMonthlyTargets
- GenerateWeeklyPlansForMonth
- DistributeMonthlyTargetsToWeeks

### 実行
- AddProgressToWeeklyObjective
- CarryUnfinishedObjectivesToNextWeek
- RecordDailyTrace

### レビュー
- CloseWeek
- GenerateWeeklyCoachFeedback
- CloseMonth

### マイルストーン
- RecordMilestoneScore
- ResolveMilestoneFailure

### 共有
- ExportWeeklyReportToMarkdown

---

## 9. 非目標（やらないこと）

- チェックボックス型ToDo
- 毎日の詳細入力
- daily単位のAIフィードバック
- 未達を失敗扱いするUX

---

## 10. 次の設計ステップ

この仕様を前提に、次フェーズへ進む：

1. データ設計（SQLite想定DBスキーマ）
2. ユースケース別トランザクション整理
3. Flutter Widget構造設計
4. AI Context / Prompt設計

本ドキュメントは、実装・AI指示・レビューの共通基準とする。
