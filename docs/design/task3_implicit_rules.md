# タスク3：暗黙の設計ルール

## Repositoryに関する暗黙ルール
- 取得系は `async throws` 前提で、呼び出し側（ViewModel）は `try?` で握りつぶす設計。
- `fetch*` は **最新状態の読み出し** を返す前提で、キャッシュや同期の責務は不明。
- Repositoryは **プロトコル依存** を前提にしており、ViewModelは実装を知らない。
- 取得は並列実行される想定（`async let`）で、遅延や失敗をUIが許容する前提。

## ViewModelに関する暗黙ルール
- `@MainActor` 指定でUIスレッドに閉じる。
- `load(...)` で **状態を一括初期化** し、Viewは `.task` で自動起動する。
- Repositoryが `nil` の場合は **静かに何もしない**（画面は空のまま）。
- Domainモデルは直接Viewに渡さず、必ずViewDataに変換して渡す。
- エラーはUIに明示的に出さず、空表示で吸収する。

## Viewに関する暗黙ルール
- Viewは `@StateObject` でViewModelを保持し、ViewModelのライフサイクルがViewに結びつく。
- ViewはDomainモデルを直接扱わず、ViewDataのみを描画する。
- View側のロジックはUI構成に限定され、データ計算は持たない。

## Domainモデルに関する暗黙ルール
- IDは `String` で統一されており、UUID型への依存は避けている。
- `Codable` / `Equatable` 準拠で保存や比較を前提としている。
- 進捗や任意情報（`progressPercent` など）は optional で、欠損を許容する。

## 日付・進捗の扱い
- 進捗率は 0〜1 にクランプする（`progressFraction`）。
- 目標日/マイルストーン日が無い場合は残日数を出さない（`nil`）。
- フォーマットは固定文字列（`"MMM d"`, `"MMM yyyy"`）でLocale依存の微調整は行わない。

## 依存関係の方針
- View → ViewModel → Repository(Protocol) → Domain の単方向を前提。
- Utilitiesはどの層からでも呼び出されるが、副作用は持たない。
