# weitzelnet-ui

Zentrales Laufzeit-CSS und Jinja2-Struktur (v1) für die Automation-Apps. Sichtbarer Name: „Läuft bei mir“ (technische Namen bleiben).
Apps laden das CSS zur Laufzeit von `https://ui.weitzelnet.com/v1/` (Alias `ui.weitzel.app`).

## Stack

- Reines CSS (CSS-Variablen, Layer `wn`), kein Tailwind, kein npm-Build im Theme
- Jinja2 Templates + Macros
- Build: `make dist` (Makefile, nur `cp`/`cat`/`printf`)
- Publish: GitHub Action `.github/workflows/dist.yml` → Branch `dist`

## Projekt-Struktur

```
weitzelnet-ui/
├── src/
│   ├── tokens.css          # Design-Tokens (CSS-Variablen, Tailwind-v4-Namen)
│   ├── components.css      # wn-*-Komponenten, Layer `wn`
│   ├── favicon.svg         # Favicon → dist/v1/favicon.svg
│   └── index.html          # Referenzseite → dist/index.html
├── templates/
│   ├── base.html           # Struktur-Vertrag v1 (Blöcke, lädt weitzelnet.css + Lucide)
│   └── _components.html    # Macros v1 (nur wn-*-Klassen)
├── vendor/                 # lucide.min.js (1.89.0) + Lizenz; fonts/ (woff2 + OFL) → dist/v1/fonts/
├── css/theme.css           # LEGACY: Tailwind-v4-Theme für Apps in der Übergangszeit
├── .github/workflows/dist.yml
├── Makefile                # make dist / make clean
├── package.json            # @steff-sson/weitzelnet-ui (nur Metadaten)
└── README.md
```

## Dist-Kontrakt (v1, nicht ändern ohne v2)

Branch `dist` enthält im Root exakt:

- `index.html`
- `v1/weitzelnet.css`, `v1/tokens.css`
- `v1/favicon.svg` (Ergänzung, v1-kompatibel)
- `v1/lucide.min.js`, `v1/lucide-LICENSE.txt`
- `v1/fonts/*.woff2`, `v1/fonts/*-LICENSE.txt` (Ergänzung; relativ aus tokens.css/weitzelnet.css geladen, Server braucht CORS-Kopf)
- `v1/templates/base.html`, `v1/templates/_components.html`
- `v1/VERSION` (Commit-Hash des main-Stands)

## Versionierungsregel

- **v1:** nur Aussehen ändert sich (Werte in tokens.css, Styles in components.css).
- **Ergänzen ist erlaubt** (neue Klassen, Blöcke, Macros, optionale Macro-Parameter, neue Dateien im Kontrakt). Bestehendes bleibt unverändert.
- **Strukturbruch = v2:** Blöcke, Macros, `wn-`-Klassen oder Variablen umbenennen/entfernen → neuer Pfad `v2/`.
- Bricht eine Theme-Änderung eine App → App fixen, nicht das Theme aufweichen.

## Regeln für Änderungen

- Token-Namen sind Tailwind-v4-Namen (`--color-*`, `--radius-*`, `--font-*`, `--spacing`). Nicht umbenennen.
- Komponenten nur über `wn-`-Klassen. Legacy-Hooks (`sidebar`, `sidebar-overlay`, `nav-item`, `fixed`, `touch-target`, `info-btn`, `touch-link`) bleiben, weil Apps darauf selektieren.
- Media-Queries nutzen feste Werte (767px / 768px / 1023px), weil CSS-Variablen dort nicht gehen.
- Block- und Macro-Signaturen aus README sind v1-stabil.
- `css/theme.css` nicht mehr erweitern. Werte in `src/tokens.css` pflegen.
- Dunkel nur mit `data-theme="auto"` oder `"dark"` am `<html>`. Die beiden Dunkelblöcke in `tokens.css` müssen gleich bleiben.
- Schrift auf gefüllten Flächen über `--color-on-*`, kein festes `#fff`.
- `--color-accent` ist Fläche, `--color-orange` ist Schrift.
- Young Serif (`--font-display`) nur 400. Keine externen Schrift-Anfragen.
- Stände (`stand()`): immer mit Wort, nie unter 24px, unbekannter Stand ohne Zeichen. Pfade stehen im Macro und noch einmal in `src/index.html`.

## Commands

- `make dist` — `dist/` lokal bauen (Layout wie Branch `dist`)
- `make clean` — `dist/` entfernen
- Push auf `main` → Action publiziert `dist` automatisch. Keine manuelle Veröffentlichung.
- Test: `python3 -m http.server` im Verzeichnis `dist/` und Seite im Browser prüfen.
- Tests laufen in den konsumierenden Apps, hier kein Test-Setup.

## Konsumierende Apps

- static-dashboard, livestream-recorder, tonuino-importer, html2md-flask
- Templates per Tarball holen (siehe README), kein npm-Git-Paket mehr
