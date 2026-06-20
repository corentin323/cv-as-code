# ============================================================
# CV as Code — Makefile
# Usage : make build   → génère output/cv.pdf
#         make clean   → supprime les fichiers générés
#         make docker  → build via Docker (cross-platform)
# ============================================================

# --- Variables -------------------------------------------------
SRC       := cv.md
TEMPLATE  := template.html
CSS       := style.css
HTML_TMP  := output/cv.html
PDF_OUT   := output/cv.pdf

PANDOC    := pandoc
WEASY     := weasyprint

# --- Cible par défaut ------------------------------------------
.PHONY: all build clean docker help

all: build

# --- Génération du PDF -----------------------------------------
build: $(PDF_OUT)

$(PDF_OUT): $(SRC) $(TEMPLATE) $(CSS) | output
	@echo "→ Conversion Markdown → HTML intermédiaire..."
	$(PANDOC) $(SRC) \
		--template=$(TEMPLATE) \
		--from=markdown \
		--to=html5 \
		--standalone \
		--metadata title="CV" \
		--output=$(HTML_TMP)
	@echo "→ Copie du CSS dans output/..."
	cp $(CSS) output/$(CSS)
	@echo "→ Rendu HTML → PDF via WeasyPrint..."
	$(WEASY) $(HTML_TMP) $(PDF_OUT)
	@echo "✓ PDF généré : $(PDF_OUT)"

# --- Création du dossier output --------------------------------
output:
	mkdir -p output

# --- Nettoyage -------------------------------------------------
clean:
	rm -rf output/
	@echo "✓ Dossier output supprimé."

# --- Build via Docker (recommandé sur ARM/Mac M1-M2) ----------
docker:
	docker build -t cv-builder .
	docker run --rm -v "$(PWD)/output:/app/output" cv-builder
	@echo "✓ PDF généré via Docker : output/cv.pdf"

# --- Aide ------------------------------------------------------
help:
	@echo ""
	@echo "  make build    Génère output/cv.pdf (Pandoc + WeasyPrint)"
	@echo "  make clean    Supprime le dossier output/"
	@echo "  make docker   Génère le PDF dans un conteneur Docker"
	@echo ""