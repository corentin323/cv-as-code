# CV as Code

**Corentin Second** — bachelore, Campus Ynov Lyon Lyon 2  
Projet Vibe Coding · Génération automatisée de CV via Markdown, Pandoc et WeasyPrint

---

## Compiler le CV localement

### Prérequis

#### Option A — Installation native (Linux / Debian-based)
```bash
# Dépendances système
sudo apt-get update && sudo apt-get install -y \
  pandoc libpango-1.0-0 libpangoft2-1.0-0 libpangocairo-1.0-0 \
  libgdk-pixbuf-2.0-0 libcairo2 libffi-dev fonts-dejavu-core

# WeasyPrint
pip install weasyprint==62.3
```

#### Option B — Docker (recommandé sur Mac M1/M2 et Windows)
```bash
docker build -t cv-builder .
```

### Génération du PDF

```bash
# Compilation en une commande
make build

# Ou via Docker (cross-platform, zéro dépendance locale)
make docker
```

Le PDF est généré dans `output/cv.pdf`.

### Nettoyage
```bash
make clean
```

---

## Architecture du projet

```
cv-as-code/
├── cv.md                         # Contenu (Markdown pur, sans HTML)
├── template.html                 # Structure HTML (template Pandoc)
├── style.css                     # Présentation (CSS print + variables)
├── Makefile                      # Automatisation (make build)
├── Dockerfile                    # Environnement reproductible
├── .gitignore                    # Exclut output/ du dépôt
├── README.md                     # Ce fichier
└── .github/
    └── workflows/
        └── build.yml             # CI/CD GitHub Actions
```

**Séparation stricte des préoccupations (SRP) :**
- `cv.md` → **Contenu** uniquement (texte sémantique, aucune balise HTML)
- `template.html` → **Structure** du document HTML
- `style.css` → **Présentation** (CSS print dédié avec variables)

---

## Arsenal IA

| Outil | Rôle |
|---|---|
| **Claude (Anthropic)** | Génération de l'architecture complète, CSS, Makefile, CI/CD, débogage |
| **GitHub Copilot** | Autocomplétion des blocs répétitifs (règles CSS, steps YAML) |

**LLM principal utilisé :** Claude Sonnet 4.6

---

## Ingénierie de Prompt

### Prompt #1 — Cadrage de l'architecture

> *"Tu dois concevoir un pipeline de génération de CV en PDF qui respecte strictement la séparation des préoccupations (SRP). Le contenu sera dans un fichier Markdown sans aucune balise HTML ni style inline. La structure sera dans un template HTML utilisé par Pandoc. La présentation sera dans un CSS exclusivement dédié à l'impression. L'outil de rendu est WeasyPrint, pas un navigateur headless. Le résultat doit être reproductibled via une commande `make build`."*

→ Ce cadrage initial a forcé l'IA à ne pas mélanger les couches, évitant le piège classique du CSS inline ou des `<style>` dans le Markdown.

### Prompt #2 — CSS compatible WeasyPrint

> *"Génère un CSS print pour WeasyPrint en respectant ces contraintes : (1) utilise des variables CSS `--primary-color`, `--font-main`, etc. pour éviter la redondance DRY ; (2) utilise `@page { size: A4; margin: 18mm; }` avec numérotation des pages via `@bottom-center` ; (3) ajoute `page-break-after: avoid` sur les h2 et h3 pour éviter les coupures de section ; (4) n'utilise aucune propriété non supportée par WeasyPrint comme `grid` ou `flex` avancé ; (5) aucun style inline dans le HTML."*

→ L'insistance sur les propriétés **non supportées** par WeasyPrint était cruciale. Sans ça, l'IA génère du CSS moderne (grid, gap, custom properties imbriquées) incompatible avec le moteur de rendu.

### Prompt #3 — GitHub Actions

> *"Génère un workflow GitHub Actions qui : installe Pandoc et les dépendances graphiques de WeasyPrint (Pango, Cairo, GDK-Pixbuf) via apt-get sur ubuntu-latest, installe WeasyPrint en version fixée via pip, exécute `make build`, et publie le PDF en Artifact avec une rétention de 30 jours. Ajoute aussi une étape conditionnelle de Release GitHub déclenchée uniquement sur les tags `v*`."*

→ Préciser la version fixe de WeasyPrint (`==62.3`) était nécessaire pour la reproductibilité — l'IA avait d'abord proposé `weasyprint` sans version.

---

## Analyse Critique & Débogage

### Problème 1 — WeasyPrint et les polices manquantes

**Symptôme :** Le PDF généré affichait des carrés à la place des caractères accentués (é, è, à...).  
**Cause IA :** L'IA avait omis `fonts-dejavu-core` dans les dépendances apt.  
**Résolution :** Ajout explicite du paquet dans le Dockerfile et le workflow CI/CD. WeasyPrint utilise les polices système, contrairement à un navigateur headless qui embarque les siennes.

### Problème 2 — Propriétés CSS non supportées

**Symptôme :** La mise en page était cassée dans le PDF alors qu'elle fonctionnait parfaitement dans un navigateur.  
**Cause IA :** L'IA avait généré du CSS avec `display: flex` et `column-gap` — partiellement supportés par WeasyPrint mais avec des comportements imprévisibles selon la version.  
**Résolution :** Remplacement par du positionnement classique (`display: block`, marges). Prompt plus contraignant sur les propriétés à exclure.

### Problème 3 — Sauts de page non contrôlés

**Symptôme :** Un titre `h2` se retrouvait seul en bas de page, coupé de son contenu.  
**Cause IA :** L'IA n'avait pas inclus `page-break-after: avoid` sur les titres par défaut.  
**Résolution :** Ajout de `h2, h3 { page-break-after: avoid; }` et `page-break-inside: avoid` sur les blocs `.cv-section`.

### Problème 4 — Version de Pandoc dans la CI

**Symptôme :** Erreur `--template` refusée sur certaines versions de Pandoc.  
**Cause IA :** L'IA supposait une version récente de Pandoc sans vérifier la version disponible dans `ubuntu-latest`.  
**Résolution :** Test de la version disponible (`pandoc --version`) puis adaptation du flag. Ubuntu 22.04 embarque Pandoc 2.17, compatible avec notre usage.

### Hallucination notable

L'IA avait initialement suggéré d'utiliser `wkhtmltopdf` comme alternative à WeasyPrint "en cas de problème", en affirmant qu'ils étaient "interchangeables". Ce n'est pas exact : wkhtmltopdf est basé sur WebKit et ne supporte pas les règles `@page` CSS avancées de la même façon. J'ai maintenu WeasyPrint et résolu les problèmes à la source.

---

## CI/CD

Chaque push sur `main` déclenche automatiquement la compilation. Le PDF est disponible dans l'onglet **Actions → Artifacts** du dépôt GitHub.

Pour publier une Release avec le PDF joint :
```bash
git tag v1.0.0
git push origin v1.0.0
```
