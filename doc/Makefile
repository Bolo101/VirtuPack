# Génère les PDF à partir des fichiers Markdown (nécessite Nix)
DOCS := virtupack-complet virtupack-synthese virtupack-public carte-mentale
PDFS := $(DOCS:=.pdf)

.PHONY: all complet synthese public carte clean

all: $(PDFS)
complet: virtupack-complet.pdf
synthese: virtupack-synthese.pdf
public: virtupack-public.pdf
carte: carte-mentale.pdf

# $(1) document   $(2) feuille de style propre au document
define regle
$(1).pdf: $(1).md styles/theme.css styles/$(2).css shell.nix $$(wildcard images/*)
	nix-shell --run 'pandoc $(1).md -o $(1).pdf --pdf-engine=weasyprint --css=styles/theme.css --css=styles/$(2).css'
endef

$(eval $(call regle,virtupack-complet,complet))
$(eval $(call regle,virtupack-synthese,synthese))
$(eval $(call regle,virtupack-public,public))
$(eval $(call regle,carte-mentale,carte))

clean:
	rm -f $(PDFS)
