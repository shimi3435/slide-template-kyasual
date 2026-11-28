# kyasual

My Beamer Theme. 

![sampleslide1](/fig/sampleslide/sampleslide-01.png)
![sampleslide3](/fig/sampleslide/sampleslide-03.png)
![sampleslide4](/fig/sampleslide/sampleslide-04.png)
![sampleslide5](/fig/sampleslide/sampleslide-05.png)

Documentation is in [/sampleslide.pdf](/sampleslide.pdf).

If you want English version, please visit [EN](https://github.com/tkyawa/kyasual/tree/EN). 

If you want more mature version, please visit [kyature](https://github.com/tkyawa/kyasual/tree/mature). 

If you want to make poster, please visit [poster version](https://github.com/kyawaway/poster-kyasual).

## Getting Started

### Prerequisites
- latex
  - :) 
- latexmk

### Installation
```bash
git clone git@github.com:kyawaway/kyasual.git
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
Every frame except the title frame has a footer:

| left | center | right |
| --- | --- | --- |
| date (`\date`) | free text (`\footertext`) | page number |

- Use `\date[short]{long}` to show a shorter date in the footer than on the title frame.
- Leave out `\footertext` to keep the center empty.
- The body area ends above the footer. If a frame has more content than fits, it runs down into the footer (LaTeX reports `Overfull \vbox` in the log); reduce the content or use `\begin{frame}[shrink]{...}` to scale it down to fit.
