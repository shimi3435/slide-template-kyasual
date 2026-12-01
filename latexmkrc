#!/usr/bin/env perl
 
$latex    = 'xelatex';
$biber     = 'biber %O -u -U --output_safechars %B';
$bibtex    = 'upbibtex %O %B';
$dvipdf    = 'dvipdfmx %O -o %D %S';
$makeindex = 'mendex %O -o %D %S';
$pdf_mode  = '3'; # .tex -> .dvi -> .pdf

# latexmk -c / -C: also remove the .bbl (made by biber) ...
$bibtex_use = 2;
# ... and these beamer and biblatex files, which latexmk does not remove by
# itself, and the copies latexmk saves after a failed build.
$clean_ext = 'nav snm vrb run.xml bbl-SAVE-ERROR bcf-SAVE-ERROR';
