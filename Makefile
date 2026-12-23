# weitzelnet-ui — Build
#
#   make dist   → dist/  (exakt das Layout des Branches `dist`, Kontrakt v1)
#   make clean  → dist/ entfernen
#
# Ohne Tailwind, ohne npm: reines Zusammenkopieren. Kein Minify in v1.

V1          := v1
DIST        := dist
WN_VERSION  := $(shell git rev-parse HEAD 2>/dev/null || echo unknown)

.PHONY: dist clean

dist: clean
	mkdir -p $(DIST)/$(V1)/templates $(DIST)/$(V1)/fonts
	cp vendor/fonts/*.woff2 vendor/fonts/*-LICENSE.txt $(DIST)/$(V1)/fonts/
	cp templates/base.html templates/_components.html $(DIST)/$(V1)/templates/
	cp vendor/lucide.min.js vendor/lucide-LICENSE.txt $(DIST)/$(V1)/
	cp src/tokens.css $(DIST)/$(V1)/tokens.css
	cp src/favicon.svg $(DIST)/$(V1)/favicon.svg
	{ printf '/* weitzelnet-ui v1 · build %s */\n' '$(WN_VERSION)'; cat src/tokens.css src/components.css; } > $(DIST)/$(V1)/weitzelnet.css
	printf '%s\n' '$(WN_VERSION)' > $(DIST)/$(V1)/VERSION
	cp src/index.html $(DIST)/index.html

clean:
	rm -rf $(DIST)
