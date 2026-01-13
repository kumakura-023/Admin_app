# Screens/Today フォルダ：責務・機能割り当て（確定版 v2）

---

## Todayフォルダ全体の責務

Today フォルダは **「日付単位の実行記録（DayEntry）」を入力・確定させるためのUIレイヤ** を担う。

### 基本方針（確定事項）

- 扱う単位は **日付単位で1つの DayEntry**
  - DayEntry = DailyLog（1件以上） + DayMark（必須）
- DailyLog は **WeeklyObjective に必ず紐づく**
- 「今日対象のWeeklyObjective」は  
  👉 **その週に属する WeeklyObjective をすべて対象とする（曜日は問わない）**
- WeeklyObjective は作成時に `logType = time / amount` を持ち、
  - DailyLog の入力UIはそれに従う
- DayMark は
  - 日付単位で1つ
  - 5段階評価
  - 表現（アイコン/文言）は実装時に確定
- **DailyLog >= 1件 & DayMark 選択済みになるまで画面離脱は禁止**

---

## 1. TodayScreen.swift

### 役割
Today タブのルート画面。  
「今日の入力が完了しているか」を一目で把握し、日次入力に入るための入口。

### 責務

- 今日の日付を対象とした状態サマリーを表示
  - 今日の DayEntry が
    - 未着手 / 入力途中 / 完了
    のどれか分かる
- 日次入力画面への遷移導線を提供
  - → DailyLogEntryScreen
- 今日の WeeklyObjective 一覧の簡易表示（任意）
  - ログが付いている / 付いていないの視認性向上目的

### 非責務

- DailyLog の入力・編集
- DayMark の選択
- WeeklyObjective の作成・編集・状態更新

### 画面遷移

- TodayScreen → DailyLogEntryScreen（push）

---

## 2. DailyLogEntryScreen.swift

### 役割
**日付単位の DayEntry を完成させるためのメイン画面**。

### 責務

- 対象日付の管理
  - Today タブから入った場合は「今日固定」
- その週に属する WeeklyObjective をすべて表示
- 各 WeeklyObjective に対して
  - DailyLog の有無を表示
  - 新規作成 / 編集導線を提供
- DayMark の現在値を表示
  - 未選択 / 選択済み（5段階）
- 入力完了ガードの適用（重要）
  - 以下を満たすまで画面離脱をブロック
    - DailyLog が1件以上存在
    - DayMark が選択済み
- 未達条件がある場合の明示
  - 「ログが1件もない」
  - 「DayMark が未選択」

### 非責務

- DailyLog の具体的な入力UI
- DayMark の候補定義
- WeeklyObjective の作成・編集・完了判定

### 画面遷移 / モーダル

- DailyLogEntryScreen → DailyLogFormSheet（sheet）
- DailyLogEntryScreen → SelectDayMarkSheet（sheet）

---

## 3. DailyLogFormSheet.swift

### 役割
**特定の WeeklyObjective × 特定日付 に対する DailyLog の入力・編集フォーム**。

### 責務

- 入力フォームの提供
  - `logType == time` の場合
    - 時間入力（数値）
  - `logType == amount` の場合
    - 量入力（数値）
  - 共通項目
    - メモ / 振り返り
    - 気分・体調（簡易）
- 入力値バリデーション
  - 数値必須
  - 不正値（負数など）を防止
- 保存処理
  - 保存＝その日付の DayEntry に紐づく DailyLog として確定
- 保存後、DailyLogEntryScreen に状態を反映

### 非責務

- DayMark の必須判定
- 日付単位での入力完了判定
- WeeklyObjective の状態更新

---

## 4. SelectDayMarkSheet.swift

### 役割
**対象日付に対する DayMark（5段階）を選択・確定するためのシート**。

### 責務

- DayMark 候補（5段階）を表示
- 選択操作の受付
- 選択結果を保存
- DailyLogEntryScreen に即時反映

### 制約

- DayMark は日付単位で1つのみ
- 未選択状態のまま DailyLogEntryScreen を完了状態にできない

### 非責務

- DayMark の段階数・表現の仕様決定
- Calendar 表示・編集

---

## 補足：Todayフォルダの設計上の前提

- Today 配下は **「日付集約（DayEntry）」のUI** に責務を限定する
- WeeklyObjective のライフサイクルや意味付けは Goal 配下で完結させる
- Calendar から入った場合も
  - ロジックは Today と共通
  - 日付だけ差し替える想定
