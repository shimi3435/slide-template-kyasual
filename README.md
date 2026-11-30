# kyasual (arranged)

A Beamer theme based on [kyasual](https://github.com/kyawaway/kyasual), with a
blue color scheme and a footer showing the date, a free text and the frame
number.

![sampleslide1](/fig/sampleslide/sampleslide-01.png)
![sampleslide3](/fig/sampleslide/sampleslide-03.png)
![sampleslide4](/fig/sampleslide/sampleslide-04.png)
![sampleslide5](/fig/sampleslide/sampleslide-05.png)

Documentation is in [/sampleslide.pdf](/sampleslide.pdf).

The original kyasual also has other versions:
[English](https://github.com/tkyawa/kyasual/tree/EN),
[kyature](https://github.com/tkyawa/kyasual/tree/mature) (more mature) and
[poster](https://github.com/kyawaway/poster-kyasual).
They do not include the changes in this repository.

## Getting Started

### Prerequisites
- XeLaTeX (TeX Live) with a LaTeX kernel of 2020-10-01 or later, including
  beamer, xeCJK (with xeCJKfntef) and ulem. Tested with TeX Live 2023
  (LaTeX 2023-11-01).
- latexmk and biber
- pdfinfo and pdftotext (poppler-utils), only for `make test`

### Installation
```bash
git clone https://github.com/shimi3435/slide-template-kyasual.git
cd slide-template-kyasual
make
```

### Usage
The following code shows a minimal example of a Beamer presentation.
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

### Footer
Every frame has a footer, except frames with the title page (`\maketitle` or
`\titlepage`) and `[plain]` frames:

| left | center | right |
| --- | --- | --- |
| date (`\date`) | free text (`\footertext`) | frame number / total frames |

- Use `\date[short]{long}` to show a shorter date in the footer than on the title page.
- Leave out `\footertext` to keep the center empty. It can be changed between frames.
- Text that is too wide for its place is scaled down to fit on one line. When it
  has to shrink below 70%, the build log shows a `Package kyasual Warning`;
  consider a shorter text. The warning is given once per `frame` environment
  and place: not again for each overlay slide, nor for the continuation pages
  of an `[allowframebreaks]` frame.
- Frame numbers count frames, not PDF pages:
  - the number does not change while `\pause` and other overlays step through a frame;
  - each page of an `[allowframebreaks]` frame counts as one frame (beamer's
    standard behavior), so a frame broken into two pages uses two numbers;
  - the title page counts as frame 1; a frame with `[noframenumbering]` does not count up.
- The body area ends above the footer. If a frame has more content than fits,
  it runs down into the footer (LaTeX reports `Overfull \vbox` in the log);
  reduce the content or use `\begin{frame}[shrink]{...}` to scale it down to fit.
- The title page is placed relative to the page, so it needs a second LaTeX
  run to be in place (latexmk does this).
- Changing the page counter (for example `\setcounter{page}{1}`) does not affect
  which pages show the footer.
- A title page inside an `[allowframebreaks]` frame is not supported.

### Alert
`\alert{...}` is blue in the body. In the frame title, block titles and the title
page, which have a dark background, it stays white and is underlined instead.
The underline (`\CJKunderline` of xeCJKfntef) breaks into lines like normal
text, also in Japanese.

## Testing
```bash
make test
```
builds each `tests/*.tex` in 4:3, 16:9 and 16:10 (`tests/run.sh`).

Checked automatically, for every build:
- the build succeeds;
- the log has no `Overfull \hbox` or `Overfull \vbox`;
- the footer warnings are exactly the ones listed at the top of the test file,
  each the expected number of times;
- the footer appears exactly on the pages marked to have one: each test page
  is marked `\expectfooter` or `\expectnofooter` (a page with neither or both
  fails), and the footer is recognized by its frame number: the rightmost word
  in the bottom 0.8 cm of the page (pdftotext) must be `<n>/<total>` and end at
  the right margin, so fractions in the body do not count;
- the PDF has pages and can be read; when pdfinfo or pdftotext fails, the
  test fails.

Not checked automatically; check by eye in the PDFs in `tests/build/`, where
each frame's comment in the test file says what to expect:
- the position and size of the footer texts, and that they do not overlap;
- the frame number shown on each page;
- the look of `\alert` (underline, color, line breaks).
