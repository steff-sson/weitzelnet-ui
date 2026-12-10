# weitzelnet-ui

Zentrales **Laufzeit-CSS** und Jinja2-Struktur für alle Automation-Apps
(static-dashboard, livestream-recorder, tonuino-importer, html2md-flask).

Repo-Name bleibt vorerst `automation-themes` (Umbenennung nach `weitzelnet-ui` folgt).

## Konzept

- Alle Apps laden **ein** CSS zur Laufzeit: `https://ui.weitzelnet.com/v1/weitzelnet.css`
  (Alias `ui.weitzel.app`).
- Änderung am Theme → GitHub Action baut `dist` → Push auf Branch `dist` → Host zieht
  den Branch nach SWAG-www → alle Apps zeigen den neuen Look beim nächsten Reload.
- **Kein App-Rebuild für Look-Änderungen.**
- Phase 1 = Technik mit heutigem Look. Marken-Redesign ist ein späterer Schritt.
- Kein Tailwind, kein npm-Build im Theme. Reines CSS mit `wn-`-Klassen und CSS-Variablen.

### Versionierung (v1-Vertrag)

- **v1:** nur das Aussehen ändert sich. Farben, Abstände, Schrift, Komponenten-Look.
- **Strukturbruch = v2:** Umbenennen oder Entfernen von Blöcken, Macros, `wn-`-Klassen
  oder CSS-Variablen. Dann entsteht ein eigener Pfad `v2/`, `v1` bleibt unverändert
  bis die Apps umgezogen sind.
- Wenn eine Änderung in einer App etwas bricht, wird **die App gefixt**, nicht das Theme.

## Layout

Branch `dist` (Root, Kontrakt v1):

```
index.html                   Übersicht: Farben und Komponenten
v1/
  weitzelnet.css             tokens.css + components.css (eine Datei)
  tokens.css                 Design-Tokens (CSS-Variablen)
  lucide.min.js              Icons, gepinnt auf 1.89.0
  lucide-LICENSE.txt
  templates/
    base.html                Struktur-Vertrag (Layout, Blöcke)
    _components.html         Macros
  VERSION                    Commit-Hash des main-Stands
```

Quellen im Repo:

| Pfad | Inhalt |
|------|--------|
| `src/tokens.css` | Tokens. Namen = Tailwind-v4-Namen (`--color-surface`, `--radius-xl`, ...) |
| `src/components.css` | Komponenten in Layer `wn` (Layout, Sidebar, Card, Tabelle, Badge, Button, Input, Toast, Dialog, Touch-Ziele) |
| `src/index.html` | Referenzseite, wird nach `dist/index.html` kopiert |
| `templates/` | Jinja2-Templates (base, Macros) |
| `vendor/` | Lucide 1.89.0 und Lizenz |

## Build

```bash
make dist     # erzeugt dist/ (exakt das Layout des Branches dist)
make clean    # entfernt dist/
```

Ohne Tooling: kein npm, kein Tailwind, kein Minify in v1.

Die Action `.github/workflows/dist.yml` führt `make dist` bei jedem Push auf `main` aus und
force-pusht den Inhalt von `dist/` auf den Branch `dist`.

## Einbindung in Apps

### CSS und Icons

`base.html` lädt Theme-CSS und Lucide-Icons von `wn_base` (Default: `https://ui.weitzelnet.com/v1`).
Die Basis lässt sich pro Umgebung überschreiben, z. B. für lokale Tests.

### Templates holen

Templates werden beim Build der App geholt, nicht als npm-Paket:

```bash
# Makefile-Target `theme` in jeder App (theme/ ist gitignored)
mkdir -p theme/weitzelnet
curl -fsSL https://github.com/steff-sson/weitzelnet-ui/archive/refs/heads/dist.tar.gz \
  | tar -xz -C theme/weitzelnet --strip-components=3 weitzelnet-ui-dist/v1/templates
# → theme/weitzelnet/{base.html,_components.html}
```

Jinja-Suchpfad um `theme/` ergänzen, dann:

```jinja2
{% extends "weitzelnet/base.html" %}
{% from "weitzelnet/_components.html" import nav_item, card, btn %}

{% block sidebar_header %}my-app{% endblock %}
{% block nav_items %}
  {{ nav_item("/", "layout-dashboard", "Dashboard", active=true) }}
  {{ nav_item("/config", "settings", "Config") }}
{% endblock %}
{% block content %}
  {% call card() %}
    <h2 class="wn-card-title">Titel</h2>
    {{ btn("Speichern") }}
  {% endcall %}
{% endblock %}
```

### Blöcke (v1)

| Block | Default | Zweck |
|-------|---------|-------|
| `title` | `Automation` | Seitentitel |
| `app_css` | `/static/css/output.css` | App-eigenes CSS (Phase 1: Tailwind-Output der App). Leer überschreiben, wenn die App kein eigenes CSS mehr braucht |
| `icons_script` | Lucide 1.89.0 von `wn_base` | Icon-Skript |
| `head` | — | Zusätzliches `<head>`-Material |
| `mobile_icon` / `mobile_header` | `zap` / `automation` | Kopfzeile ≤767px |
| `sidebar_icon` / `sidebar_header` | `zap` / `automation` | Seitenleiste |
| `nav_items` | — | Navigationslinks |
| `sidebar_footer` | — | Versions- oder Fußtext |
| `content` | — | Seiteninhalt |
| `scripts` | — | Zusätzliches JS am Body-Ende |

### Macros (v1)

| Macro | Zweck |
|-------|-------|
| `nav_item(href, icon, label, active)` | Sidebar-Link |
| `section_header(title, icon)` | Abschnittsüberschrift |
| `card(class)` | Karte (`{% call card() %}`) |
| `metric_card(label, value, status, icon)` | Schlüssel-Wert-Zeile |
| `stat_card(label, value, change, icon, gradient)` | Kennzahl mit Trend |
| `gradient_card(title, description, icon, gradient, href)` | Hero-Karte |
| `status_badge(status, color)` | Status-Pille. `success`, `error`, `warning`, `running`, sonst neutral |
| `input(label, name, type, placeholder, required, value, class)` | Eingabefeld |
| `btn(label, type, variant, class)` | Button. `primary` (Standard), `secondary`, `danger`, `success` |

Die Macros erzeugen nur `wn-`-Klassen. Eigene Klassen können über den Parameter `class` ergänzt werden.

## Farben und Tokens

Tokens liegen in `src/tokens.css` (`:root`). Für v1 gilt die heutige Palette:

| Token | Wert | Verwendung |
|-------|------|------------|
| `--color-background` | `#F4F1DE` | Seitenhintergrund |
| `--color-surface` | `#ffffff` | Karten, Sidebar, Eingaben |
| `--color-surface-light` | `#f8f6ee` | Hover, sekundäre Flächen |
| `--color-border` | `#e6e0c5` | Trennlinien |
| `--color-text` | `#3D405B` | Haupttext |
| `--color-text-muted` | `#7a7d94` | Nebentext |
| `--color-accent` | `#3D405B` | Links, Primär-Buttons |
| `--color-orange` | `#E79B85` | Aktiver Nav-Eintrag |
| `--color-success` | `#81B29A` | OK |
| `--color-error` | `#dc2626` | Fehler |
| `--color-warning` | `#f59e0b` | Warnung |

Weitere Status-Töne (`--color-*-text`, `--color-*-dot`, `--color-info-*`), Schrift (`--font-sans`),
Radius (`--radius-*`), Abstand (`--spacing`), Schatten und Layout-Maße stehen ebenfalls in `tokens.css`.

## Hinweise

- Die Komponenten-Layer `wn` hat niedrigere Priorität als Tailwind-Utilities und unlayered
  App-CSS. Apps können das Theme in Phase 1 also weiter überschreiben.
- Breakpoints: Mobile-Layout bis 767px, Desktop ab 768px. Touch-Ziele mindestens 44px
  (ab 1023px oder bei `pointer: coarse`).
- `css/theme.css` (Tailwind-v4-Theme für Apps mit `@import`) ist Legacy für die Übergangszeit
  und wird nicht mehr gepflegt. Werte entsprechen `src/tokens.css`.
