# Construction des ISO de VirtuPack (à lancer depuis la racine)
# sudo seulement si l'on n'est pas déjà root
SUDO := $(if $(filter 0,$(shell id -u)),,sudo)

DOC_TARGETS := doc-complet doc-synthese doc-public doc-carte

.PHONY: all 32 all-iso clean help doc doc-clean check-doc $(DOC_TARGETS)
.NOTPARALLEL:

all:
	cd iso/iso-64-bits && $(SUDO) bash forgeIso64.sh

32:
	cd iso/iso-32-bits && $(SUDO) bash forgeIso32.sh

all-iso: all 32

clean:
	$(SUDO) rm -rf iso/iso-64-bits/debian-live-build iso/iso-32-bits/debian-live-build

# Relais : PDF générés dans doc/pdf/ (nécessite Nix)
check-doc:
	@test -f doc/Makefile || { echo "ERREUR : doc/Makefile introuvable"; exit 1; }

doc: check-doc
	@$(MAKE) -C doc

$(DOC_TARGETS): doc-%: check-doc
	@$(MAKE) -C doc $*

doc-clean: check-doc
	@$(MAKE) -C doc clean

help:
	@echo "make          ISO 64 bits"
	@echo "make 32       ISO 32 bits"
	@echo "make all-iso  les deux ISO"
	@echo "make clean    supprime les dossiers de construction"
	@echo ""
	@echo "make doc          les 4 PDF dans doc/pdf/ (nécessite Nix)"
	@echo "make doc-complet  dossier complet"
	@echo "make doc-synthese synthèse (3 pages)"
	@echo "make doc-public   une page, public non technique"
	@echo "make doc-carte    carte mentale"
	@echo "make doc-clean    supprime doc/pdf/"

.DEFAULT:
	@echo "Commande inconnue : '$@'"
	@$(MAKE) help
	@false