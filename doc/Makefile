.PHONY: all clean

all: virtupack.pdf

virtupack.pdf: virtupack.md style.css shell.nix $(wildcard images/*.svg)
	nix-shell --run 'pandoc virtupack.md -o virtupack.pdf --pdf-engine=weasyprint --css=style.css'

clean:
	rm -f virtupack.pdf
