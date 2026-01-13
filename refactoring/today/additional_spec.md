## 1. 日次実行記録（DayEntry）の定義

### 1.1 DayEntry の概念

- アプリは「日付単位の実行記録」を **DayEntry** として扱う
- DayEntry は以下を内包する集約概念とする
  - DailyLog（1件以上、必須）
  - DayMark（1つ、必須）

DayEntry
├─ date
├─ dailyLogs[1..*]
└─ dayMark (required)

---

## 2. DailyLog の仕様（確定事項）

### 2.1 DailyLog の紐づき

- DailyLog は **必ず WeeklyObjective に紐づく**
- 自由記述のみの DailyLog は存在しない

### 2.2 入力単位

- DailyLog は
  - 「特定日付 × 特定 WeeklyObjective」
  - の組み合わせで1件作成される
- 同一日・同一 WeeklyObjective に複数 DailyLog を持たない

### 2.3 入力項目

- 数値入力（必須）
  - 内容は WeeklyObjective の `logType` に依存
- メモ / 振り返り（任意）
- 気分・体調（簡易、任意）

---

## 3. WeeklyObjective と DailyLog の関係

### 3.1 logType の導入（新規仕様）

- WeeklyObjective は作成時に以下の属性を持つ

logType: time | amount

- DailyLog の入力UIおよびバリデーションは、この `logType` に準拠する

| logType | DailyLog 入力内容 |
|-------|----------------|
| time  | 実行時間（数値） |
| amount | 実行量（数値） |

- DailyLog 入力時に logType を切り替えることはできない

---

## 4. 「今日対象の WeeklyObjective」の定義

### 4.1 対象範囲（確定）

- 「今日の入力対象」となる WeeklyObjective は以下とする

> **その週に属する WeeklyObjective をすべて対象とする**

- 曜日によるフィルタリングは行わない
- ユーザーが「今日やる」と明示的に選択する仕様は持たない

---

## 5. DayMark の仕様（確定事項）

### 5.1 基本仕様

- DayMark は **日付単位で1つ**
- DailyLog とは独立した評価指標として扱う

### 5.2 評価段階

- DayMark は **5段階評価**
- 各段階の具体的な表現（アイコン・文言・色など）は
  - 実装フェーズで確定
  - 本仕様では定義しない

---

## 6. 入力完了条件と画面遷移制御

### 6.1 入力完了条件（強制）

以下の条件を **すべて満たすまで、日次入力画面からの離脱を禁止** する。

- DailyLog が **1件以上** 存在する
- DayMark が **選択済み** である

### 6.2 未完了時の扱い

- 条件未達の場合
  - 戻る操作 / タブ切り替え / 画面クローズをブロック
- 未完理由はユーザーに明示する
  - 「ログが未入力」
  - 「DayMark が未選択」

---

## 7. Today / Calendar 間の仕様統一

### 7.1 共通ロジック

- Today タブと Calendar 経由の入力は
  - **同一の DayEntry ロジックを共有**
  - 違いは「対象日付」のみ

### 7.2 完了条件の共通化

- 入力完了条件
  - DailyLog >= 1
  - DayMark 選択済み
- 上記は Today / Calendar いずれからの入力でも共通

---

## 8. 責務分離の原則（設計補足）

### 8.1 Today 配下の責務

- Today 配下は以下に限定する
  - 日付単位（DayEntry）の入力・確定
  - 進捗や評価の「記録」

### 8.2 Goal / WeeklyObjective 側の責務

- WeeklyObjective の
  - 作成
  - 編集
  - 完了 / 未達 / 再計画
- 上記は Today 配下では扱わない

---

## 9. 明示的にスコープ外とする事項

以下は本仕様では定義しない。

- DayMark の文言・アイコン・色
- 日次入力のスキップ機構
- DailyLog の複数回入力（同一日・同一目標）
- WeeklyObjective の自動完了判定ロジック

---

## 10. 仕様反映優先度

本ドキュメントに記載された内容は、

- 既存 app_spec.md に **存在しない**
- かつ、設計議論により **明示的に確定した**

事項のみであり、  
今後の construction.md / 詳細設計の前提条件として扱う。