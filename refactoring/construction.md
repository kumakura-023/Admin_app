# 画面ツリー & ファイル構成案（MVP / 仕様確定版）

## タブ構成（確定）
- Tabs
  - Goals
  - Today
  - Calendar
  - （任意）Insights ※後回し可

---

## 1. Goals タブ

### Navigation ツリー
GoalsTabRoot
└─ GoalListScreen
   ├─ AddGoalSheet
   └─ GoalDetailScreen
      └─ RoadmapScreen
         ├─ AddMilestoneSheet
         └─ MilestoneDetailScreen
            ├─ MilestoneStatusFlow
            │  ├─ MilestoneStatusDialog
            │  ├─ MilestoneRetryChoiceScreen
            │  ├─ EditMilestoneContentScreen
            │  ├─ EditMilestoneScheduleScreen
            │  └─ SkipMilestoneConfirmDialog
            └─ WeeklyExecutionScreen
               ├─ AddWeeklyObjectiveSheet
               └─ WeeklyObjectiveDetailScreen

### Screens / Files
Screens/Goals/
- GoalListScreen.swift
- AddGoalSheet.swift
- GoalDetailScreen.swift
- RoadmapScreen.swift
- AddMilestoneSheet.swift
- MilestoneDetailScreen.swift
- WeeklyExecutionScreen.swift
- AddWeeklyObjectiveSheet.swift
- WeeklyObjectiveDetailScreen.swift

Screens/Goals/Flows/
- MilestoneStatusDialog.swift
- MilestoneRetryChoiceScreen.swift
- EditMilestoneContentScreen.swift
- EditMilestoneScheduleScreen.swift
- SkipMilestoneConfirmDialog.swift

---

## 2. Today タブ（DailyLog：B案＝タブ直下）

### Navigation ツリー
TodayTabRoot
└─ TodayScreen
   └─ DailyLogEntryScreen
      ├─ DailyLogFormSheet
      └─ SelectDayMarkSheet

※ 完了条件ガード  
- DailyLog >= 1件  
- DayMark 選択済み（必須）

### Screens / Files
Screens/Today/
- TodayScreen.swift
- DailyLogEntryScreen.swift
- DailyLogFormSheet.swift
- SelectDayMarkSheet.swift

---

## 3. Calendar タブ

### Navigation ツリー
CalendarTabRoot
└─ CalendarScreen
   └─ DayDetailScreen
      ├─ DailyLogFormSheet（Todayと共有）
      └─ SelectDayMarkSheet（Todayと共有）

※ Calendarは「入力完了日」だけを表示  
※ 編集は最終的に Today と同じ完了条件を適用

### Screens / Files
Screens/Calendar/
- CalendarScreen.swift
- DayDetailScreen.swift

---

## 4. Insights タブ（任意・後回し）

### Navigation ツリー
InsightsTabRoot
└─ InsightsScreen

### Screens / Files
Screens/Insights/
- InsightsScreen.swift

---

## 5. 共通 Components（画面ではない）

Components/
- GoalCard.swift
- MilestoneCard.swift
- WeeklyObjectiveRow.swift
- DailyLogRow.swift
- DayMarkPicker.swift
- ProgressBadge.swift

※ 「画面1ファイル」原則の例外はここ  
※ 再利用 or 行数肥大するものは必ず Component 化

---

## 6. ViewModel の置き方（画面=1 ViewModel）

原則：
- **Screen / Sheet / Dialog = ViewModel 1つ**
- Flow配下の画面も例外なし

例：
Screens/Today/
- TodayViewModel.swift
- DailyLogEntryViewModel.swift
- DailyLogFormViewModel.swift
- SelectDayMarkViewModel.swift

---

## 7. この構成のメリット（設計判断の根拠）

- タブ = 「毎日/頻繁に触る入口」だけ
- Roadmap / Milestone / WeeklyExecution は **Goals配下に閉じる**
- Today / Calendar は **DailyLog中心の縦スライス**
- 「画面1ファイル」原則が Navigation と一致する
- 後から AI 提案系を `Screens/*/Proposals/` に足せる
