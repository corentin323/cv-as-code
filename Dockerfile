# ============================================================
# CV as Code — Dockerfile
# Image multi-arch (amd64 / arm64) pour build reproductible
# ============================================================

FROM python:3.12-slim

LABEL description="CV as Code builder — Pandoc + WeasyPrint"

# --- Dépendances système (WeasyPrint nécessite Pango/Cairo) ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    pandoc \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libpangocairo-1.0-0 \
    libgdk-pixbuf-2.0-0 \
    libffi-dev \
    libcairo2 \
    fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

# --- Installation WeasyPrint via pip --------------------------
RUN pip install --no-cache-dir weasyprint==62.3

# --- Copie du projet ------------------------------------------
WORKDIR /app
COPY cv.md template.html style.css Makefile ./

# --- Dossier de sortie ----------------------------------------
RUN mkdir -p output

# --- Commande de build par défaut -----------------------------
CMD ["make", "build"]
