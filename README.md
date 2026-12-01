# kyasual (arranged)

[kyasual](https://github.com/kyawaway/kyasual) をもとにした Beamer テーマです。
配色を青系にし、日付・自由記述・フレーム番号を表示するフッターを加えています。

![sampleslide1](/fig/sampleslide/sampleslide-01.png)
![sampleslide3](/fig/sampleslide/sampleslide-03.png)
![sampleslide4](/fig/sampleslide/sampleslide-04.png)
![sampleslide5](/fig/sampleslide/sampleslide-05.png)

テーマの使い方の説明は [/sampleslide.pdf](/sampleslide.pdf) にあります。

元の kyasual には、ほかに
[English](https://github.com/tkyawa/kyasual/tree/EN)、
[kyature](https://github.com/tkyawa/kyasual/tree/mature)（より落ち着いた版）、
[poster](https://github.com/kyawaway/poster-kyasual)
があります。
これらには、このリポジトリでの変更は入っていません。

## 必要なもの

- XeLaTeX（TeX Live）。LaTeX カーネルが 2020-10-01 以降で、beamer、xeCJK（xeCJKfntef を含む）、ulem を含むもの。
  TeX Live 2023（LaTeX 2023-11-01）で動作を確認しています。
- latexmk と biber
- pdfinfo、pdftotext、pdftoppm（poppler-utils）。`make test` と `make preview` でのみ使います。

## 発表用のリポジトリを作る

このリポジトリは GitHub のテンプレートリポジトリです。
発表（ゼミ、進捗報告、学会発表など）ごとに、ここから独立したリポジトリを作ります。

- GitHub の画面で **Use this template** → **Create a new repository** を選ぶ。
- または GitHub CLI で次のように作る（`<owner>/<name>` は作るリポジトリ）。

```bash
gh repo create <owner>/<name> --template shimi3435/slide-template-kyasual --private --clone
```

注意:

- テンプレートから作ったリポジトリは、このリポジトリとは別の履歴を持ちます。
  このリポジトリでテーマを更新しても、作ったリポジトリには自動では反映されません。
- 未公開の研究内容を含む発表は、private リポジトリで管理してください。

## 使い方

### ビルド

リポジトリのルートで実行します。

| コマンド | 内容 |
| --- | --- |
| `make`（`make all`） | `main.tex` をビルドし、`main.pdf` を作る |
| `make watch` | `main.tex` と、それが読み込むファイル（`sections/`、図、`ref.bib` など）の変更を監視して再ビルドする |
| `make check` | `main.tex` をビルドし、ログに Overfull `\hbox`/`\vbox`、未定義・重複の参照・引用・ラベル、フォントにない文字（Missing character）、LaTeX や Biber の再実行の要求があるか、Biber のログ（`main.blg`）にエラーか文献キーの重複があれば失敗する。`main.blg` がないか空のときも失敗する（`make clean` してからビルドし直す） |
| `make preview` | `main.pdf` の各ページを `preview/main-<n>.png` に書き出す（版面の確認用） |
| `make sample` | テーマのサンプル `sampleslide.tex` をビルドする（`sampleslide.pdf` を更新する） |
| `make test` | テーマの回帰テストを行い、続けて `make check` を実行する（後述） |
| `make clean` | 生成物を削除する |

- 出力（`main.pdf` と中間ファイル）はリポジトリのルートに作られます。
  `main.pdf`、中間ファイル、`preview/`、`tests/build/` は `.gitignore` で除外しています。
- `make` は `sampleslide.tex` をビルドしません。サンプルは `make sample` で明示的にビルドします。
  このとき追跡されている `sampleslide.pdf` が更新されます。
- `make clean` は `main.pdf` と中間ファイル、`preview/`、`tests/build/` を削除します。
  サンプルは中間ファイルだけを削除し、`sampleslide.pdf` は残します。
  入力の図、文献、ソース、フォントは削除しません。
- `make check` が出す `note: Package kyasual Warning` は、フッターの文字が大きく縮小されたことを示します（失敗にはなりません。「フッター」の節を参照）。

### 構成

```text
.
├── main.tex              # 発表の入口（タイトル・著者・所属・日付・フッター、セクションの読み込み）
├── sections/             # 本文（1ファイル = 1セクション）
│   ├── 01_introduction.tex
│   ├── 02_main.tex
│   ├── 03_conclusion.tex
│   └── appendix.tex      # 補足資料（\appendix の後）
├── fig/                  # 図（PDF・PNG など）
├── ref.bib               # 発表の参考文献
├── docs/
│   ├── sources.md            # 出典の記録
│   ├── speaker_notes.md      # 発表者メモ
│   └── presentation_plan.md  # 構成と時間配分
├── scripts/              # 図を生成するスクリプト（任意）
├── AGENTS.md             # AI コーディングエージェント向けの指示（CLAUDE.md から読み込む）
├── sty/ theme/ font/     # テーマとフォント
├── sampleslide.tex       # テーマのサンプル（sampleslide.bib、sampleslide.pdf、fig/sampleslide/）
└── tests/                # テーマの回帰テストとログの検査
```

- 発表で編集するのは、原則として `main.tex`、`sections/`、`fig/`、`ref.bib`、`docs/`、必要なら `scripts/` です。
- `sty/`、`theme/`、`font/`、サンプル、`tests/` はテーマの説明と回帰確認のためのものです。発表用のリポジトリでも残しておくことを推奨します。
- パス（`\input`、`\includegraphics`、`ref.bib`）はリポジトリのルートからの相対パスで書きます。
- `sty/style.sty` は `ref.bib` を読み込みます。
  `\usepackage{sty/style}` より前に `\newcommand{\kyasualbibfile}{<ファイル名>.bib}` と書くと、`ref.bib` の代わりにそのファイルを読み込みます。
  サンプルはこの方法で `sampleslide.bib` だけを読み込み、`ref.bib` は読まないので、`ref.bib` は発表の文献だけに書き換えて構いません。

### セクションを追加する

1. `sections/` にファイルを作る（例: `sections/04_discussion.tex`）。ファイルの先頭に `\section{...}` を書き、続けて frame を書く。
2. `main.tex` の本文の `\input` の並びに `\input{sections/04_discussion}` を追加する。

補足資料のフレームも、フッターのフレーム総数に含まれます（beamer の標準の動作）。

### 最小の例

テーマだけを使う最小の例です。

```latex
\documentclass[aspectratio=1610,14pt]{beamer}
\usepackage{sty/style}

\title{A minimal example}
\date{\today}
\author{Matthias Vogelgesang}
\institute{Centre for Modern Beamer Themes}
\footertext{Free text shown at the center of the footer}
\begin{document}
  \maketitle
  \section{First Section}
  \begin{frame}{First Frame}
    Hello, world!
  \end{frame}
\end{document}
```

### フッター

タイトルページ（`\maketitle` または `\titlepage`）のフレームと `[plain]` のフレームを除き、すべてのフレームにフッターが付きます。

| 左 | 中央 | 右 |
| --- | --- | --- |
| 日付（`\date`） | 自由記述（`\footertext`） | フレーム番号 / フレーム総数 |

- `\date[短い日付]{長い日付}` と書くと、フッターにはタイトルページより短い日付を表示できます。
- `\footertext` を書かなければ中央は空になります。フレームの間で変更することもできます。
- 置き場所に対して幅が広すぎる文字は、1行に収まるように縮小されます。
  70% より小さく縮小する必要があるときは、ビルドのログに `Package kyasual Warning` が出ます。短い文字にすることを検討してください。
  この警告は `frame` 環境と場所ごとに1回だけ出ます。オーバーレイの各スライドや、`[allowframebreaks]` のフレームの続きのページでは繰り返しません。
- フレーム番号は PDF のページではなくフレームを数えます。
  - `\pause` などのオーバーレイでフレーム内を進んでも、番号は変わりません。
  - `[allowframebreaks]` のフレームの各ページは、それぞれ1フレームとして数えます（beamer の標準の動作）。2ページに分かれたフレームは2つの番号を使います。
  - タイトルページはフレーム 1 として数えます。`[noframenumbering]` を付けたフレームは数えません。
- 本文の領域はフッターの上で終わります。フレームの内容が多すぎると、フッターにはみ出します（ログに `Overfull \vbox` が出ます）。
  内容を減らすか、`\begin{frame}[shrink]{...}` で収まる大きさまで縮小してください。
- タイトルページはページを基準に配置するため、正しい位置になるには LaTeX を2回実行する必要があります（latexmk が行います）。
- ページのカウンタを変更しても（例: `\setcounter{page}{1}`）、フッターを表示するページは変わりません。
- `[allowframebreaks]` のフレームの中のタイトルページには対応していません。

### Alert

`\alert{...}` は本文では青色になります。
背景が暗いフレームタイトル、ブロックのタイトル、タイトルページでは白のままで、代わりに下線が付きます。
下線（xeCJKfntef の `\CJKunderline`）は通常の文字と同じように改行され、日本語でも改行されます。

### 数式の太字

`\bm` はビルドが止まります（`sty/style.sty` が読み込む unicode-math と bm の組み合わせによるものです）。
数式の太字には `\symbf{x}`、`\symbf{\theta}` などを使ってください。

### 斜体の和文

和文には斜体を使いません。
`\textit`、`\emph`、参考文献の書名（biblatex が斜体にする）など斜体になる箇所でも、和文は直立の源真ゴシックで表示されます。
欧文は TimesItalic の斜体で表示されます。

## AI コーディングエージェントで編集する

`AGENTS.md` に、編集してよい場所、内容を書くときの決まり、編集後の確認手順（`make check` → `make preview` → PNG の確認）をまとめています。
Codex などは `AGENTS.md` を読みます。
Claude Code は `CLAUDE.md` を読み、`CLAUDE.md` は `@AGENTS.md` で `AGENTS.md` を読み込みます。
指示を変えるときは `AGENTS.md` だけを編集してください。

### 任意の執筆支援スキル

次のスキルは任意です。
このリポジトリには含めず、自動では導入しません。
導入しなくても、すべてのビルドとテストは動きます。
利用者が明示的に使うよう指示したときだけ使う想定です。

- [yomiyasu](https://github.com/nanaism/yomiyasu): AI が生成した日本語の推敲。
  スライドの見出し・箇条書き・発表者メモの推敲に使えます（上流にスライド向けの規則があります）。
  数式、LaTeX のコマンド、引用キー、数値、専門用語、断定の強さは変えないよう指示してください。
  Beamer の構文に対する lint の互換性は確認していないので、必要なら自然言語の部分を抜き出してレビューしてください。
- [tsuzuri](https://github.com/MaryCache/tsuzuri): 日本語の文章の要件と設計を決め、一文ずつ執筆意図とともに書くスキル。
  長い発表の目的・聴衆・論理構成や、発表原稿の検討に使えます。
  LaTeX の出力に対応していますが、Beamer の frame 構造や、このテーマのスライドを直接生成することとの互換性は確認していません。
  まず `docs/presentation_plan.md` や `docs/speaker_notes.md` などに限って使ってください。
  tsuzuri は推敲の工程で yomiyasu を使うので、両方を順に必ず通すような手順にする必要はありません。

導入の例（各スキルの公式 README より）:

```bash
npx skills add nanaism/yomiyasu
```

```bash
npx skills add MaryCache/tsuzuri
```

- 導入には Node.js（npx）が必要です。tsuzuri には Python 3.10 以上、git、yomiyasu も必要です。記録を閲覧するアプリは別に任意で導入します。
- tsuzuri は文章のファイルの隣に `<ファイル名>.tsuzuri/` という記録フォルダを作ります。
  記録には執筆意図とコメントが含まれるため、`.gitignore` の `*.tsuzuri/` で既定では git の対象外にしています。
  共有したい場合は、その行を外すか `git add -f` で追加してください。
  git の対象外のまま記録フォルダを削除すると、git では復元できません。
- スキルを使うために原稿を複製したり、二重に管理したりする必要はありません。

## テスト

```bash
make test
```

次の4つを順に実行します。

1. `tests/*.tex` を 4:3、16:9、16:10 でビルドして検査する（`tests/run.sh`）。
2. `tests/style/*.tex` をビルドし、`sty/style.sty` が読み込む文献ファイルが各ファイルの `% expect-datasources:` の行と一致すること（`\kyasualbibfile` の切り替え）と、斜体・太字斜体の和文が欠けないこと（ログに `Missing character` がない）を確かめる（`tests/style-test.sh`）。
3. ログの検査（`tests/check-log.sh`）が、`tests/check-log/` の異常なログを失敗にし、正常なログを通すことを確かめる（`tests/check-log-test.sh`）。
   `ok-*.log` は成功、`fail-*.log` は失敗、`error-*.log` は読めないログとして扱われる必要があります。同じ名前の `.blg` は Biber のログとして読まれ、`.bcf` があると Biber を使う文書として `.blg` が必須になります。`tests/check-log/require-biber/` のログは、`make check` と同じく `--require-biber`（`.blg` を常に必須にする）を付けて検査します。
4. `make check` を実行する（`main.tex` をルートにビルドし、ログを検査する）。

テーマの回帰テストで、ビルドごとに自動で確認すること:

- ビルドが成功する。
- ログに `Overfull \hbox` も `Overfull \vbox` もない。
- フッターの警告が、テストファイルの先頭に書いたものと過不足なく一致する（それぞれの回数も含む）。
- フッターが、付くと印を付けたページにだけ付く。
  各テストページには `\expectfooter` か `\expectnofooter` の印を付けます（どちらもない、または両方あるページは失敗）。
  フッターはフレーム番号で認識します。ページの下端 0.8 cm にある語のうち最も右のもの（pdftotext）が `<n>/<total>` で、右の余白の位置で終わっている必要があります。そのため本文中の分数は数えません。
- PDF にページがあり、読み込める。pdfinfo や pdftotext が失敗したときはテストが失敗する。

自動では確認しないこと（`tests/build/` の PDF を目で確認します。各フレームで何が期待されるかはテストファイルのコメントに書いてあります）:

- フッターの文字の位置と大きさ、文字が重ならないこと。
- 各ページに表示されるフレーム番号。
- `\alert` の見た目（下線、色、改行）。
