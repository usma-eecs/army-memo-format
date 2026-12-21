ENGINE ?= xelatex
TEXFLAGS = -interaction=nonstopmode -halt-on-error

.PHONY: all check clean

all: out.pdf main.pdf

out.pdf: main.md default.latex armymemo.cls DODb1.pdf
	pandoc -o $@ --pdf-engine=$(ENGINE) --template=default.latex $<

# the second run places the letterhead and seal
main.pdf: main.tex armymemo.cls DODb1.pdf
	$(ENGINE) $(TEXFLAGS) $<
	$(ENGINE) $(TEXFLAGS) $<

# build small memos in a temporary folder and measure them against AR 25-50
check:
	python3 tests/check.py $(ENGINE)

# do not use *.pdf here: the seals are PDF files too
clean:
	rm -f out.pdf main.pdf main.aux main.log main.out
