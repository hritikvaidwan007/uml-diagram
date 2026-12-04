#!/usr/bin/env bash
# puml-explainer interactive-HTML builder.
# Usage: build_html.sh <input.puml>
#
# Render the pinned-jar SVG (via render.sh), then inline that SVG plus the
# optional sidecar <base>.cards.json into assets/html-template.html, emitting
# one self-contained <base>.html next to the input. No network, no build tool:
# the HTML opens and works from file://.
#
# A diagram with no .cards.json still builds — it becomes a plain zoom/pan
# HTML with no clickable cards.
set -euo pipefail

in="${1:?usage: build_html.sh <input.puml>}"

dir="$(cd "$(dirname "$in")" && pwd)"
base="$(basename "${in%.puml}")"
skill_dir="$(cd "$(dirname "$0")/.." && pwd)"
template="$skill_dir/assets/html-template.html"
cards="$dir/$base.cards.json"

# 1. Render PNG (3x) + SVG with the pinned jar (auto-download if missing).
bash "$skill_dir/scripts/render.sh" "$in" >/dev/null

svg="$dir/$base.svg"
[[ -f "$svg" ]] || { echo "puml-explainer: $svg not produced by render.sh" >&2; exit 1; }

# 2. Build the payload + HTML with python3 (JSON-safe, no network).
python3 - "$in" "$svg" "$cards" "$template" "$dir/$base.html" <<'PY'
import json, re, sys, html, os

puml_path, svg_path, cards_path, template_path, out_path = sys.argv[1:6]

svg = open(svg_path, encoding="utf-8").read()
# strip an XML declaration (first line) so it inlines cleanly
svg = re.sub(r"^\s*<\?xml[^>]*\?>\s*", "", svg, count=1)

# title: .puml `title` statement, overridden by cards.json if present
title = None
m = re.search(r"(?m)^\s*title\s+(.+)$", open(puml_path, encoding="utf-8").read())
if m:
    title = m.group(1).strip()

dim, cards_list = None, []
if os.path.exists(cards_path):
    cdata = json.load(open(cards_path, encoding="utf-8"))
    title = cdata.get("title", title) or os.path.splitext(os.path.basename(puml_path))[0]
    dim = cdata.get("dim")
    cards_list = cdata.get("cards", [])
if not title:
    title = os.path.splitext(os.path.basename(puml_path))[0]

payload = {"title": title, "cards": cards_list}
if dim:
    payload["dim"] = dim
payload_js = json.dumps(payload, ensure_ascii=False)

tpl = open(template_path, encoding="utf-8").read()
# drop the template's own documentation comment — its placeholder names would
# otherwise be substituted in place, leaking the full payload into a comment
tpl = re.sub(r"<!-- puml-explainer.*?-->\s*", "", tpl, count=1, flags=re.S)
out = tpl.replace("__TITLE__", html.escape(title, quote=True))
out = out.replace("__SVG__", svg)
out = out.replace("__PAYLOAD__", payload_js)
open(out_path, "w", encoding="utf-8").write(out)

print(f"puml-explainer: {out_path} ({len(payload_js)} B payload, {len(cards_list)} cards)")
PY

echo "puml-explainer: wrote $dir/$base.html"
