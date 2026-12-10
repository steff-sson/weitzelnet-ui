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
  favicon.svg                Platzhalter-Favicon (Theme-Farben), Default in base.html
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
| `src/components.css` | Komponenten in Layer `wn` (Layout, Sidebar, Card, Tabelle, Badge, Button, Input, Select, Alert, Spinner, Seitentitel, Code-Block, Schweregrad-Badges, Tags, Toast, Dialog, Touch-Ziele) |
| `src/favicon.svg` | Platzhalter-Favicon, wird nach `dist/v1/favicon.svg` kopiert |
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
| `favicon` | `<link rel="icon">` auf `{wn_base}/favicon.svg` | Favicon. Leer oder mit eigenem Icon überschreiben (Ergänzung, v1-kompatibel) |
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
| `input(label, name, type, placeholder, required, value, class, id, attrs)` | Eingabefeld. Mit `id` bekommt das Feld eine ID und das Label ein `for` |
| `btn(label, type, variant, class, href, id, attrs, icon, icon_only, spinner, label_id)` | Button. `primary` (Standard), `secondary`, `danger`, `success`. Mit `href` entsteht ein `<a class="wn-btn …">`, ohne `href` unverändert ein `<button>` |
| `select(label, name, options, value, required, class, id, attrs)` | Auswahlfeld (`wn-select`). `options`: Liste (Wert = Anzeige), Liste von `(Wert, Anzeige)`-Paaren oder dict `{Wert: Anzeige}`. `value` = vorgewählter Wert. `id` optional, verknüpft Label und Feld |
| `alert(message, variant, title, icon, class)` | Hinweis im Seitenfluss. `variant`: `info` (Standard), `success`, `warning`, `error`. Text per `message` oder als `{% call alert(variant="error") %}…{% endcall %}`. `icon` optional (Lucide-Name) |

Die Macros erzeugen nur `wn-`-Klassen. Eigene Klassen können über den Parameter `class` ergänzt werden.

**`id` und `attrs`** (optional bei `btn`, `input`, `select`): Ohne die Parameter bleibt das Markup byte-identisch.

- `id="find-btn"` setzt die ID (bei `input` zusätzlich `for` am Label).
- `attrs` ist ein Dict oder ein String mit zusätzlichen Attributen.
  - Dict: `attrs={"onclick": "findStation()", "data-x": 1, "disabled": true}`. Namen und Werte werden escaped, `true` setzt das Attribut ohne Wert, `false` und `none` lassen es weg.
  - String: `attrs='data-k="1" aria-label="Los"'` wird unverändert eingesetzt. Nur für feste Attribute im Template, nie mit Nutzereingaben.

**Icon- und Spinner-Buttons** (`btn`, alles optional, ohne diese Parameter bleibt das Markup unverändert):

- `icon="play"` (Lucide-Name) setzt das Icon vor das Label. Das Label liegt dann in `<span class="wn-btn-label">`.
- `icon_only=true` (mit `icon`) zeigt nur das Icon, quadratisch (`wn-btn-icon`, 36px, ab ≤1023px / `pointer: coarse` 44px). `label` bleibt Pflicht und wird zu `aria-label` und `title`. Ein eigenes `aria-label`/`title` in `attrs` hat Vorrang.
- `spinner=true` hängt `<span class="wn-spinner wn-spinner-sm wn-btn-spinner wn-hidden">` an. JS blendet ihn über die Klasse `wn-hidden` ein und aus (Selektor `.wn-btn-spinner`). Ein String (`spinner="btn-spinner"`) setzt zusätzlich die ID.
- `label_id="btn-text"` gibt dem Label-Span eine ID, falls JS den Text austauscht.

```jinja2
{{ btn("Starten", type="button", variant="secondary", icon="play", icon_only=true, attrs={"data-unit": unit}) }}
{{ btn("Vorschau laden →", type="button", spinner="btn-spinner", label_id="btn-text", attrs={"disabled": true}) }}
{{ btn("Suchen", type="button", id="find-btn", attrs={"onclick": "findStation()"}) }}
{{ input("Sendername", "station", id="station-name", attrs={"autocomplete": "off"}) }}
```

### Klassen ohne Macro (Ergänzungen, v1-kompatibel)

| Klasse | Zweck |
|--------|-------|
| `wn-select` | Auswahlfeld passend zu `wn-input`, eigener Pfeil, 44px Touch-Höhe (≤1023px / `pointer: coarse`) |
| `wn-alert` + `wn-alert-info` / `-success` / `-warning` / `-error` | Inline-Hinweis. Innen `wn-alert-body`, `wn-alert-title`, `wn-alert-text`; Icon als `<i data-lucide class="wn-icon-sm">` davor |
| `wn-spinner` (+ `wn-spinner-sm` / `wn-spinner-lg`) | CSS-only Ladeanzeige, Farbe = `currentColor` (funktioniert auch in Buttons). Bei `prefers-reduced-motion` pulsiert sie statt zu drehen |
| `wn-page-title` (+ `wn-page-subtitle`) | Seitenüberschrift. Folgt ein Untertitel direkt darauf, rückt der Abstand automatisch zusammen |
| `wn-mono` | Monospace-Schrift (`--font-mono`) für Inline-Text |
| `wn-code-block` (+ `wn-code-wrap`) | Block für Transkripte und Logs. Standard: nicht umbrechen, horizontal und vertikal scrollbar (Höhe über `--wn-code-max-height`, Standard 24rem). `wn-code-wrap` bricht um |
| `wn-hidden` | `display: none !important`. Bewusst kein `.hidden` im Theme |
| `wn-dot` (+ `wn-dot-success` / `-error` / `-info` / `-warning` / `-neutral`, `wn-dot-pulse`) | Status-Punkt 0,625rem (Job-Ampel). Farben aus den `--color-*-dot`-Tokens, Standard neutral. `wn-dot-pulse` pulsiert für „läuft“, bei `prefers-reduced-motion` steht der Punkt still |
| `wn-btn-icon` | Quadratischer Icon-only-Button (Modifier zu `wn-btn`), meist über `btn(icon_only=true)` |
| `wn-badge-critical` / `-high` / `-medium` / `-low` / `-unknown` | Schweregrad-Badge (Rot → Orange → Gelb → Blau → Grau). Für alle Stufen auch `wn-badge-sev-<stufe>`; `info` gibt es nur als `wn-badge-sev-info`, weil `wn-badge-info` die blaue „running“-Variante bleibt |
| `wn-tag` (+ `wn-tag-accent`, `wn-tag-critical` … `-low`, `-unknown`, `wn-tag-sev-info`) | Kleine eckige Marke für Zusatzmerkmale (KEV, EPSS, exponiert, KI). Neutral, Akzent (Orange) oder in Farben der Schweregrad-Skala |

**Schweregrad-Tokens** (`tokens.css`): je Stufe (`critical`, `high`, `medium`, `low`, `info`, `unknown`) `--color-sev-<stufe>` (kräftig: Punkt/Rahmen), `--color-sev-<stufe>-text` und `--color-sev-<stufe>-bg`. Text auf Hintergrund erreicht mindestens 6,5:1 (WCAG AA verlangt 4,5:1).

### Minimaler Reset

Für Apps ohne Tailwind-Preflight gibt es einen kleinen Reset nur im Theme-Scope (Layer `wn`, Spezifität 0 über `:where()`):
Links in Navigation, Kopfzeile und Buttons ohne Unterstrich; `wn-btn`/`wn-icon-btn` als `<button>` ohne Browser-Rand, `margin: 0`
und `appearance: none`. `box-sizing: border-box` gilt bereits global im Layer. App-CSS und jede `wn-`-Regel überschreiben den Reset.

### Favicon

`base.html` setzt im Block `favicon` standardmäßig `{wn_base}/favicon.svg` (Platzhalter in Theme-Farben bis zum Markenauftritt).
Apps mit eigenem Icon überschreiben den Block `favicon`.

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
