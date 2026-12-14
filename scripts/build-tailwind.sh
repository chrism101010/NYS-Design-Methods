#!/usr/bin/env bash
# Regenerates the inlined Tailwind CSS block in index.html (between the TAILWIND-GENERATED markers).
# Run after adding or changing any Tailwind utility classes:  bash scripts/build-tailwind.sh
set -euo pipefail
cd "$(dirname "$0")/.."
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
printf '@tailwind base;\n@tailwind components;\n@tailwind utilities;\n' > "$TMP/in.css"
npx --yes tailwindcss@3.4.17 -c scripts/tailwind.config.js -i "$TMP/in.css" -o "$TMP/out.css" --minify
python3 - "$TMP/out.css" <<'PY'
import re, sys
css = open(sys.argv[1], encoding="utf-8").read().replace("</style", "<\\/style")
html = open("index.html", encoding="utf-8").read()
block = "<!-- TAILWIND-GENERATED:START -->\n<style id=\"tailwind-generated\">\n" + css + "\n</style>\n<!-- TAILWIND-GENERATED:END -->"
pat = re.compile(r"<!-- TAILWIND-GENERATED:START -->.*?<!-- TAILWIND-GENERATED:END -->", re.S)
if pat.search(html):
    html = pat.sub(lambda m: block, html)
else:
    html = html.replace("</head>", block + "\n</head>", 1)
open("index.html", "w", encoding="utf-8").write(html)
print("inlined", len(css), "bytes of CSS")
PY
