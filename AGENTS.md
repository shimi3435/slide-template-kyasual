# AGENTS.md

このリポジトリは kyasual テーマ（Beamer）で発表スライドを作るためのものです。
ビルドの方法と構成の詳細は README.md にあります。

## 編集してよい場所

発表に固有の編集は、原則として次のファイルだけに行う。

- `main.tex`: タイトル・著者・所属・日付・フッター、セクションの読み込み順
- `sections/*.tex`: 本文（1ファイル = 1セクション）。追加したら `main.tex` に `\input` を足す
- `fig/`: 図（PDF・PNG など）
- `ref.bib`: 参考文献
- `docs/`: 出典（`sources.md`）、発表者メモ（`speaker_notes.md`）、構成と時間配分（`presentation_plan.md`）
- `scripts/`: 図を生成するスクリプト（必要なときだけ）

次のものは、利用者が明示的に求めない限り変更しない。

- `sty/`、`theme/`、`font/`（テーマとフォント）
- `sampleslide.tex`、`sampleslide.bib`、`sampleslide.pdf`、`fig/sampleslide/`、`fig/kya.jpeg`（テーマのサンプル）
- `tests/`、`Makefile`、`latexmkrc`

## 内容を書くときの決まり

- 数式は LaTeX で書く。数式を画像にしない。太字は `\bm` ではなく `\symbf` を使う（`\bm` はビルドが止まる）。
- 図表は、できるだけ編集できる形式で作るか、生成方法（`scripts/` のスクリプトや元データの場所）を残す。
- 数値には、実験条件、評価指標、単位、出典、不確かさを明記する。
- 確認していない事項、数値、引用を作らない。不明な点は空欄か「要確認」とし、利用者に報告する。
- 引用は `ref.bib` に実在する書誌を追加し、`\cite{キー}` で参照する。出典は `docs/sources.md` にも記録する。

## 編集した後の確認

1. `make check` を実行する。ビルドが失敗するか、Overfull `\hbox`/`\vbox`、未定義の参照・引用、`Missing character`（フォントにない文字。斜体の和文など）が出たら直す。
2. `make preview` を実行し、`preview/main-<n>.png` を見て、はみ出し・重なり・文字の小ささがないか確認する。
3. 確認できなかったこと（ツールがない、画像を見られないなど）は、確認していないと報告する。

`note: Package kyasual Warning` はフッターの文字が大きく縮小されたことを示す。可能なら `\footertext` や `\date[短い日付]{...}` を短くする。

## 利用者の明示的な指示がない限り行わないこと

- 新しい依存（パッケージ、ツール、言語環境）の追加
- テーマ・フォント・配色・フッターの変更
- ディレクトリ構成の大きな変更
- 研究内容（スライド、データ、メモ）の公開や外部サービスへの送信
- `*.tsuzuri/`（tsuzuri の記録）の commit や共有
