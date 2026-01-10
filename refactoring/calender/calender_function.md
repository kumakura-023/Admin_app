# Screens/Calendar フォルダ：責務・機能割り当て（v1.0）

参照：
- construction.md
- app_spec.md
- screen_flow / state_machine
- goal_function.md（フォーマット参照）

---

## Calendarフォルダ全体の責務（確定）

- Calendar タブとして、**日次入力（DailyLog + DayMark）の「入力完了日」を可視化**する。
- Calendar から日付を選び、**その日の詳細（DayDetail）でログ編集・マーク編集に到達できる導線**を提供する。
- 入力 UI（DailyLogFormSheet / SelectDayMarkSheet）は Today タブと**同一コンポーネントを共有**する（Calendar 側で別実装しない）。
- 編集完了条件（離脱ガード）は Today と同等：
  - DailyLog >= 1件
  - DayMark 選択済み（必須）
  - 条件を満たすまで画面離脱をブロック

---

## 1. CalendarScreen.swift

### 役割
Calendar タブのルート画面。日付グリッド上に「入力完了日」を表示する入口。

### 責務（確定）
- カレンダーUI表示
- **入力完了日**の可視化：その日の **DayMark のアイコンをそのまま表示**（表現ルールは実装で決定）
- 表示粒度の切替：**月/週の切替トグルを提供**
- 日付タップ → DayDetailScreen へ遷移

### 非責務
- DailyLog の入力フォーム実装（Today と共通シートを利用）
- DayMark のピッカー実装（Today と共通シートを利用）
- WeeklyObjective / Milestone / Goal の編集や状態確定

### 画面遷移
- CalendarScreen → DayDetailScreen（日付選択）

---

## 2. DayDetailScreen.swift

### 役割
選択した 1 日の詳細画面。Today と同等の編集体験を「カレンダー起点」で提供する。

### 責務（確定）
- 対象日（yyyy-mm-dd）の情報表示
- その日の DailyLog 一覧表示（WeeklyObjective に紐づくログ）
- その日の DayMark 表示（5段階のうち選択済みのもの）
- 編集導線：
  - DailyLogFormSheet を開く（追加/編集）
  - SelectDayMarkSheet を開く（マーク選択/変更）
- **完了条件ガード（離脱ブロック）**：
  - DailyLog>=1件 かつ DayMark選択済み になるまで、戻る/スワイプ等の離脱をブロック

### 非責務（確定）
- Calendar 側での “入力必須の是非” を決めること（仕様として離脱ブロックは適用する）
- WeeklyObjective への遷移（※未確定。実装しない）

### 未確定（保留）
- DayDetail から WeeklyObjectiveDetailScreen への遷移導線
  - 実装する場合、「戻る体験」「WeeklyObjectiveDetail 起動に必要なコンテキスト（Milestone/Goal 依存）」など追加仕様が必要になるため保留

---

## 共有コンポーネントとの境界（確定）
- Screens/Today/DailyLogFormSheet.swift（共有）
- Screens/Today/SelectDayMarkSheet.swift（共有）

Calendar 側の責務は「適切な日付コンテキストでシートを開く」まで。
