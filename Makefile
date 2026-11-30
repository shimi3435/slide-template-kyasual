all:
	latexmk *.tex

watch:
	latexmk -pvc *.tex

test:
	./tests/run.sh

clean:
	latexmk -C *.tex
	rm -f sampleslide.bbl __latexindent_temp.tex *.aux *.fdb_latexmk *.fls *.log *.snm *.vrb *.nav
	rm -rf tests/build
