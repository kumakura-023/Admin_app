[アプリルート（TabBar）]
タブバー（Goals / Calendar / Today）
--
Goalsタブ
==> GoalListScreen
Calendarタブ
==> CalendarScreen
Todayタブ
==> TodayScreen

[GoalListScreen]
Goal一覧（title / dueDate / target（数値+単位）/ currentValue）
起動時期限通知（DueTodayModal表示条件）
--
Goalを選択
==> GoalDetailScreen
Goal追加（＋）
==> AddGoalSheet
期限通知を開く（起動時のみ）
==> DueTodayModal

[DueTodayModal（本日期限まとめ）]
本日期限リスト（Goal / Milestone / WeeklyObjective）
各行：種別アイコン / title / dueDate
--
WeeklyObjectiveを開く
==> WeeklyObjectiveDetailScreen
Milestoneを開く
==> MilestoneDetailScreen
Goalを開く
==> GoalDetailScreen
閉じる
==> GoalListScreen

[AddGoalSheet]
タイトル入力欄（必須）
期限日付ピッカー（必須）
定量条件：数値入力＋単位（固定）（必須）
現状値：数値入力（任意）
エラー表示（必須未入力 / 不正値）
--
保存
==> GoalListScreen
キャンセル
==> GoalListScreen

[GoalDetailScreen]
Goal詳細（title / dueDate / target（数値+単位）/ currentValue）
--
Roadmapを見る
==> RoadmapScreen
戻る
==> GoalListScreen

[RoadmapScreen]
Goal固定ヘッダー（title / dueDate / target）
Milestone一覧（期限順・下から積む）
Milestoneカード（title / dueDate / target / status）
--
Milestoneを開く
==> MilestoneDetailScreen
Milestone追加（＋）
==> AddMilestoneSheet
戻る
==> GoalDetailScreen

[AddMilestoneSheet]
タイトル入力欄
期限日付ピッカー（Goal期限以下・Goal同日不可）
定量条件：数値入力＋単位
エラー表示（Goal同日 / Goal期限超過 / 不正値）
--
保存
==> RoadmapScreen
キャンセル
==> RoadmapScreen

[MilestoneDetailScreen]
Milestone詳細（title / dueDate / target / status）
--
週次目標を見る/作る
==> WeeklyExecutionScreen
状態を更新（完了/未達）
==> MilestoneStatusDialog
戻る
==> RoadmapScreen

[MilestoneStatusDialog]
確認文（このMilestoneをどうする？）
選択肢（完了 / 未達）
--
完了
==> MilestoneDetailScreen
未達
==> MilestoneRetryChoiceScreen
キャンセル
==> MilestoneDetailScreen

[MilestoneRetryChoiceScreen]
未達後の再計画メニュー（3択）
注意文（連続スキップ禁止など）
--
内容を変えて再チャレンジ
==> EditMilestoneContentScreen
日程を変えて再チャレンジ
==> EditMilestoneScheduleScreen
次へ進む（スキップ）
==> SkipMilestoneConfirmDialog
戻る
==> MilestoneDetailScreen

[EditMilestoneContentScreen]
編集フォーム（title / 定量条件 / dueDate）
バリデーション表示（Goal期限 / Goal同日 / 不正値）
--
更新して再チャレンジ
==> MilestoneDetailScreen
キャンセル
==> MilestoneRetryChoiceScreen

[EditMilestoneScheduleScreen]
期限日付ピッカー（dueDateのみ）
バリデーション表示（Goal期限 / Goal同日 / 不正値）
--
更新して再チャレンジ
==> MilestoneDetailScreen
キャンセル
==> MilestoneRetryChoiceScreen

[SkipMilestoneConfirmDialog]
確認文（スキップして次へ進む？）
エラー表示（連続スキップ禁止に該当時）
--
スキップ確定
==> MilestoneDetailScreen
キャンセル
==> MilestoneRetryChoiceScreen

[WeeklyExecutionScreen]
WeeklyObjective一覧（title / weekStartDate（月曜起点）/ dueDate（週末固定）/ status）
警告表示（多すぎ閾値超え）
--
WeeklyObjective追加（＋）
==> AddWeeklyObjectiveSheet
WeeklyObjectiveを開く
==> WeeklyObjectiveDetailScreen
日次ログ入力へ
==> DailyLogEntryScreen
戻る
==> MilestoneDetailScreen

[AddWeeklyObjectiveSheet]
タイトル入力欄
週開始日（weekStartDate：月曜起点）
期限（dueDate：週末固定）
エラー表示（不正日付）
--
保存
==> WeeklyExecutionScreen
キャンセル
==> WeeklyExecutionScreen

[WeeklyObjectiveDetailScreen]
WeeklyObjective詳細（title / weekStartDate / dueDate / status）
--
完了にする
==> WeeklyExecutionScreen
持ち越す（次週へ）
==> WeeklyExecutionScreen
未達にする
==> WeeklyExecutionScreen
戻る
==> WeeklyExecutionScreen

[TodayScreen]
今日の日付
DayEntryステータス（未着手 / 入力途中 / 完了）
今日対象のWeeklyObjective簡易一覧（任意）
--
今日の入力を開く
==> DailyLogEntryScreen

[DailyLogEntryScreen]
対象日付（今日）
WeeklyObjective一覧
各行：title / log有無
DayMark（未選択 / 選択済み5段階）
エラー表示（ログ0件 / DayMark未選択）
離脱ブロック条件（未完了ならブロック）
--
ログを追加/編集
==> DailyLogFormSheet
DayMarkを選ぶ/変更
==> SelectDayMarkSheet
戻る（完了時のみ）
==> TodayScreen

[DailyLogFormSheet]
対象WeeklyObjective（title）
入力欄（logType）
- logType=time：時間（数値）
- logType=amount：量（数値）
メモ/振り返り入力欄
バリデーション表示（必須 / 負数禁止）
--
保存
==> DailyLogEntryScreen
キャンセル
==> DailyLogEntryScreen

[SelectDayMarkSheet]
DayMark候補（5段階）
現在選択状態
--
選択して確定
==> DailyLogEntryScreen
キャンセル
==> DailyLogEntryScreen

[CalendarScreen]
カレンダー（月表示/週表示）
週開始（Monday）
月/週切替トグル
各日セル：DayMarkアイコン（入力完了時）
--
月表示に切替
週表示に切替
日付を開く
==> DayDetailScreen

[DayDetailScreen]
対象日付（yyyy-mm-dd）
DailyLog一覧（WeeklyObjectiveに紐づく）
DayMark（未選択 / 選択済み5段階）
エラー表示（ログ0件 / DayMark未選択）
離脱ブロック条件（未完了ならブロック）
--
ログを追加/編集
==> DailyLogFormSheet
DayMarkを選ぶ/変更
==> SelectDayMarkSheet
戻る（完了時のみ）
==> CalendarScreen
