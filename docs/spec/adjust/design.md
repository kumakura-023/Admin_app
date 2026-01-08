# GoalApp 状態遷移図・画面フロー（v1）

本ドキュメントは「状態遷移（State Machine）」と「画面遷移（Screen Flow）」を、実装に落とせる粒度で整理したもの。  
前提となる仕様は「仕様まとめ v2（インタビュー反映版）」に準拠。

---

## 0. 用語（対象エンティティ）
- Goal（最終目標）
- Milestone（中間目標）
- WeeklyObjective（週次目標）
- DailyLog（日次ログ）

---

## 1. 状態モデル（共通方針）

### 1.1 ステータスの基本セット
本アプリの設計思想（期限・判定・未確定扱い）に合わせ、次の状態を採用する。

- `PLANNED` : 計画済み（期限前、未完了）
- `DONE` : 完了（ユーザーが完了操作、または達成条件を満たしたと確定）
- `FAILED` : 未達（期限到来時に「未達」と確定）
- `PENDING_REVIEW` : 期限到来後の未確定（評価保留・持ち越し待ち）
- `SKIPPED` : スキップ（Milestoneのみ）
- `CANCELLED` : 取り消し（今回は基本使わない想定、将来拡張枠）

> 重要:
> - WeeklyObjectiveは「期限超過=自動FAILED」ではないため、期限到来後は `PENDING_REVIEW` を経由しうる。
> - Goal/Milestoneは「期限までに完了してない=未達」思想が強いので、期限到来時の既定はFAILEDになりやすい。

---

## 2. 状態遷移図（エンティティ別）

## 2.1 Goal 状態遷移

### 状態
- `PLANNED`
- `DONE`
- `FAILED`
- `PENDING_REVIEW`（導入するかは運用次第だが、ここでは「起動時まとめモーダル」の都合で用意）

### 遷移（テキスト図）
[PLANNED]
├─(ユーザーが完了確定)──────────────> [DONE]
├─(期限当日起動: まとめモーダルで未達確定) -> [FAILED]
└─(期限当日起動: いったん保留/後で確認) ---> [PENDING_REVIEW]

[PENDING_REVIEW]
├─(後日: 完了確定)──────────────> [DONE]
└─(後日: 未達確定)──────────────> [FAILED]

markdown
コードをコピーする

### 期限到来イベント（Goal）
- 期限当日起動時に「本日期限リスト」にGoalが入る
- 原則、Goalは未確定放置を許すと目的が崩れるので、UXとしては
  - `DONE` / `FAILED` の2択が基本
  - ただし「あとで確認」導線が必要なら `PENDING_REVIEW` を利用

---

## 2.2 Milestone 状態遷移

### 状態
- `PLANNED`
- `DONE`
- `FAILED`
- `SKIPPED`
- `PENDING_REVIEW`（期限到来後の保留）

### 遷移（テキスト図）
[PLANNED]
├─(ユーザーが完了確定)──────────────> [DONE]
├─(期限当日起動: まとめモーダルで未達確定) -> [FAILED]
├─(期限当日起動: 保留)────────────────> [PENDING_REVIEW]
└─(ユーザーがスキップ)────────────────> [SKIPPED]
※ただし「同一Goal配下で連続SKIPは禁止」

[PENDING_REVIEW]
├─(完了確定)──────────────────────> [DONE]
└─(未達確定)──────────────────────> [FAILED]

[FAILED]
├─(再計画: 内容変更して再チャレンジ)───> [PLANNED] ※同一Milestoneを更新/新規生成
├─(再計画: 日程変更して再チャレンジ)───> [PLANNED] ※期限更新
└─(次へ進む: スキップ扱い)───────────> [SKIPPED] ※連続SKIP禁止

markdown
コードをコピーする

### 未達時の再計画分岐（Milestone）
- 内容変更（期限も一緒に変えてよい）
- 日程変更（当該Milestone単体を延期）
- 次へ進む（スキップ）
  - 連続スキップ禁止（同一Goal配下）

### 推奨ルール（ガード）
- 同一Milestoneが2連続 `FAILED` した場合:
  - 強めの推奨（警告/導線強化）
- `FAILED` が出たら必ず:
  - 「マイルストーンのレベルを下げる提案」を表示（AI/ルールベース）

---

## 2.3 WeeklyObjective 状態遷移（要注意）

### 状態
- `PLANNED`
- `DONE`
- `PENDING_REVIEW`
- `FAILED`（存在はするが、原則「自動遷移しない」設計）
  
### 遷移（テキスト図）
[PLANNED]
├─(ユーザーが完了確定)──────────────> [DONE]
└─(期限到来: 自動未達にはしない)──────> [PENDING_REVIEW]

[PENDING_REVIEW]
├─(ユーザー: 完了にする)────────────> [DONE]
├─(ユーザー: 未達にする)────────────> [FAILED] ※明示操作のみ
└─(ユーザー: 持ち越す)──────────────> [PLANNED] ※次週へ移動/複製

markdown
コードをコピーする

### 持ち越し仕様（確定）
- 期限超過で自動FAILEDにしない
- 未完了の週次目標は「持ち越すかユーザーが選ぶ」
  - 自動繰り越しではない

### 期限当日起動モーダル（WeeklyObjective）
- まとめモーダルで「本日期限の週次目標」を提示するが、完了/未達の2択に固定すると仕様と衝突する。
- ここは設計選択が必要（以下いずれか推奨）:
  - 案A: 週次は `DONE` / `PENDING_REVIEW(持ち越し)` の2択（未達は詳細画面で明示）
  - 案B: モーダルは通知のみ、処理は週次画面で行う
  - 案C: 未達ボタンはあるが「押した場合のみFAILED」、放置はPENDING

※この文書では「案C」を標準案として扱う（ユーザー操作でのみFAILED）。

---

## 2.4 DailyLog 状態遷移（簡易）
DailyLogは状態より「存在/未入力」が重要。

[NOT_CREATED] ──(その日・対象WeeklyObjectiveがある)──> [DRAFT]
[DRAFT] ──(入力保存)──────────────────────────> [SUBMITTED]
[SUBMITTED] ──(編集)──────────────────────────────> [DRAFT]

yaml
コードをコピーする

- 毎日入力が理想
- WeeklyObjectiveに必ず紐づく（自由ログは無し）

---

## 3. ガード条件（ルール）

### 3.1 期限整合性
- Milestone.dueDate <= Goal.dueDate を強制
- GoalとMilestoneの期限は重ならない（作成時に制約/自動調整）

### 3.2 連続スキップ禁止
- 同一Goal配下で、期限順に見たとき `SKIPPED` が連続しないようにする
- スキップ操作時に直前Milestoneが `SKIPPED` ならブロック（または強制的に再計画を促す）

### 3.3 多すぎ警告（週次）
- 週次目標数に上限はないが、一定閾値超えで警告
- 目的は「作りすぎによる未達誘発」を抑止

---

## 4. 画面フロー（Screen Flow）

## 4.1 全体ナビゲーション（高レベル）
[起動]
├─(期限到来チェック)─> [本日期限まとめモーダル] ─> [Goal一覧]
└──────────────────────────────────────────────> [Goal一覧]

yaml
コードをコピーする

---

## 4.2 起動時：本日期限まとめモーダル
### 入力
- 今日が dueDate の Goal / Milestone / WeeklyObjective を収集
- 優先順:
  - GoalとMilestoneは重ならない
  - MilestoneとWeeklyObjectiveが重なる場合: WeeklyObjective → Milestone

### 出力
- 一覧モーダルで表示
- 各項目をタップすると詳細処理画面へ

### 画面遷移
[本日期限まとめモーダル]
├─(週次項目タップ)────> [WeeklyObjective 詳細/処理]
├─(マイルストーンタップ)-> [Milestone 詳細/処理]
└─(閉じる)──────────> [Goal一覧]

yaml
コードをコピーする

---

## 4.3 Goal一覧 → Goal作成 → Goal詳細
[Goal一覧]
├─(Goalカード選択)──> [Goal詳細]
└─(追加)───────────> [Goal作成]
└─(保存) -> [Goal詳細] または [Goal一覧更新]

yaml
コードをコピーする

Goal作成時に入力する想定（確定分）
- タイトル
- 期限
- 目標スコア（必須）
- 現状スコア（任意だが推奨）

---

## 4.4 Goal詳細 → Roadmap（Goal+Milestone）
[Goal詳細]
├─(ロードマップ)──────────────> [Roadmap]
├─(AIでマイルストーン提案 ※後) -> [Milestone提案一覧]
└─(手動でマイルストーン追加)──> [Milestone作成]

yaml
コードをコピーする

---

## 4.5 Roadmap（Goal固定 + Milestone一覧）
[Roadmap]
├─(Milestone選択)──> [Milestone詳細]
├─(追加)───────────> [Milestone作成]
└─(戻る)───────────> [Goal詳細]

yaml
コードをコピーする

Milestone作成時に入力する想定（確定分）
- タイトル
- 期限（Goal期限以下、かつGoalと重ならない）
- 定量達成条件（基本は「数値＋単位」）

---

## 4.6 Milestone詳細 → 週次実行（WeeklyExecution）
[Milestone詳細]
├─(週次目標を見る/作る)──> [WeeklyExecution]
├─(完了/未達処理)───────> [Milestone状態更新フロー]
└─(戻る)────────────────> [Roadmap]

yaml
コードをコピーする

---

## 4.7 WeeklyExecution → 日次ログ
[WeeklyExecution]
├─(週次目標追加 手動)──> [WeeklyObjective作成]
├─(週次目標追加 AI ※後)-> [WeeklyObjective提案一覧]
├─(週次目標選択)──────> [WeeklyObjective詳細]
└─(日次ログ入力)──────> [DailyLog入力]

yaml
コードをコピーする

---

## 4.8 WeeklyObjective詳細（完了/未達/持ち越し）
[WeeklyObjective詳細]
├─(完了)────────────> status=DONE
├─(未達)────────────> status=FAILED ※明示操作のみ
├─(持ち越し)────────> 次週へ移動/複製して status=PLANNED
└─(戻る)────────────> [WeeklyExecution]

yaml
コードをコピーする

---

## 4.9 DailyLog入力（毎日）
[DailyLog入力]
├─(対象WeeklyObjective選択) -> [ログ入力フォーム]
├─(保存)──────────────────> [DailyLog入力]
└─(戻る)──────────────────> [WeeklyExecution] または [Goal詳細]

yaml
コードをコピーする

ログ入力フォーム（確定）
- 「時間 or 量」（WeeklyObjectiveごとに選んだ方を入力）
- メモ（共通）
- 気分/体調（共通）

---

## 5. 実装に向けた補助情報（推奨）

### 5.1 状態遷移を支えるイベント一覧（例）
- `onAppLaunch(date)`
- `onDueTodayListDisplayed(date)`
- `onGoalMarkedDone(goalId)`
- `onMilestoneMarkedFailed(milestoneId)`
- `onMilestoneRescheduled(milestoneId, newDueDate, newTargetValue?)`
- `onWeeklyObjectiveCarriedOver(weeklyObjectiveId, toWeekStartDate)`
- `onDailyLogSubmitted(weeklyObjectiveId, date, value, memo, mood)`

---

## 6. 追加で決めると精度が上がる点（最小）
- WeeklyObjectiveのdueDateを「週末固定」にするか「任意日」にするか
- 起動時モーダルでWeeklyObjectiveをどう確定させるか
  - この文書では「未達は明示操作のみ（案C）」を標準扱いにしている

---