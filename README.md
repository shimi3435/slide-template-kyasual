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
- latex
  - :) 
- latexmk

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
  consider a shorter text.
- The frame number does not change while `\pause` and other overlays step
  through a frame. The title page counts as frame 1. A frame with
  `[noframenumbering]` does not count up.
- The body area ends above the footer. If a frame has more content than fits,
  it runs down into the footer (LaTeX reports `Overfull \vbox` in the log);
  reduce the content or use `\begin{frame}[shrink]{...}` to scale it down to fit.

### Alert
`\alert{...}` is blue in the body. In the frame title, block titles and the title
page, which have a dark background, it stays white and is underlined instead.

## Testing
```bash
make test
```
builds `tests/kyasual-test.tex` in 4:3, 16:9 and 16:10 and checks the build logs:
the build succeeds, only the expected footer warnings appear, and no frame's
content runs past its bottom. Open the PDFs in `tests/build/` to check the
layout by eye; each frame of the test slides notes what to expect.
