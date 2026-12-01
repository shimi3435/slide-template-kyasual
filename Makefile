MAIN = main
SAMPLE = sampleslide
LATEXMK_BATCH = latexmk -interaction=nonstopmode -halt-on-error

.PHONY: all watch sample check preview test clean

# Build the presentation (main.tex -> main.pdf).
all:
	latexmk $(MAIN).tex

# Rebuild the presentation whenever main.tex or a file it reads changes.
watch:
	latexmk -pvc $(MAIN).tex

# Build the theme sample (updates the tracked sampleslide.pdf).
sample:
	latexmk $(SAMPLE).tex

# Build the presentation and fail on overfull boxes, undefined references or
# citations, missing characters and rerun requests in the log, and on errors
# and duplicate entry keys in the Biber log (tests/check-log.sh).
check:
	$(LATEXMK_BATCH) $(MAIN).tex
	./tests/check-log.sh --require-biber $(MAIN).log

# Write each page of main.pdf to preview/main-<n>.png.
preview:
	$(LATEXMK_BATCH) $(MAIN).tex
	rm -rf preview
	mkdir -p preview
	pdftoppm -png -r 150 $(MAIN).pdf preview/$(MAIN)

# Theme regression tests, tests of sty/style.sty (bibliography file, italic
# Japanese text), tests of the log check, then make check. The presentation is
# built in the root like make: built with -outdir, xelatex would read a
# main.bbl left in the root by make and latexmk would run bibtex instead of
# biber.
test:
	./tests/run.sh
	./tests/style-test.sh
	./tests/check-log-test.sh
	$(MAKE) check

# Remove generated files. Keeps the tracked sampleslide.pdf (-c, not -C).
clean:
	latexmk -C $(MAIN).tex
	latexmk -c $(SAMPLE).tex
	rm -f __latexindent_temp.tex
	rm -rf tests/build preview
