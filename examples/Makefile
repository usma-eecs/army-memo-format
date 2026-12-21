SRC=$(wildcard *.tex)
MAKEFLAGS=-j

.PHONY: all clean proper check

all: $(SRC:.tex=.pdf) main.pdf full.pdf

%.pdf: %.tex ../armymemo.cls
	latexmk -lualatex "$<"

# Markdown examples: the minimal memo is ../main.md, full.md uses every field
PANDOC = pandoc --pdf-engine=xelatex --template=../default.latex

main.pdf: ../main.md ../default.latex ../armymemo.cls
	$(PANDOC) -o $@ $<

full.pdf: full.md ../default.latex ../armymemo.cls
	$(PANDOC) -o $@ $<

check: ../armymemo.cls
	chktex ../armymemo.cls

clean:
	-rm -f \
		example*.pdf \
		main.pdf \
		full.pdf \
		*-blx.bib \
		*.aux \
		*.bbl \
		*.bcf \
		*.blg \
		*.brf \
		*.dvi \
		*.ent \
		*.fdb_latexmk \
		*.fls \
		*.idx \
		*.ilg \
		*.ind \
		*.lof \
		*.log \
		*.lot \
		*.orig \
		*.rtf \
		*.run.xml \
		*.toc \
		*.url 
proper: clean
	-rm -rf *.out
