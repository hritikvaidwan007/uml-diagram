#!/usr/bin/env bash
# puml-explainer render wrapper — pins PlantUML 1.2025.1, renders PNG (3x) + SVG.
# Usage: render.sh <input.puml>
# Output: <input base>.png and <input base>.svg next to the input.
# Auto-downloads the pinned jar to ~/.local/share/puml-explainer/ if missing.
set -euo pipefail

in="${1:?usage: render.sh <input.puml>}"

DIR="$HOME/.local/share/puml-explainer"
JAR="$DIR/plantuml-1.2025.1.jar"
URL="https://github.com/plantuml/plantuml/releases/download/v1.2025.1/plantuml.jar"

if [[ ! -f "$JAR" ]]; then
  echo "puml-explainer: downloading pinned PlantUML 1.2025.1 jar" >&2
  mkdir -p "$DIR"
  curl -sL -o "$JAR" "$URL"
fi

command -v java >/dev/null || { echo "puml-explainer: java not found on PATH" >&2; exit 1; }

dir="$(cd "$(dirname "$in")" && pwd)"
base="$(basename "${in%.puml}")"

err="$( cd "$dir" && java -jar "$JAR" -png -Sscale=3 "$base.puml" 2>&1 )" || true
if printf '%s' "$err" | grep -qi "error line\|syntax"; then
  echo "puml-explainer: PlantUML reported an error in $base.puml:" >&2
  printf '%s\n' "$err" >&2
  exit 1
fi

err="$( cd "$dir" && java -jar "$JAR" -svg "$base.puml" 2>&1 )" || true
if printf '%s' "$err" | grep -qi "error line\|syntax"; then
  echo "puml-explainer: PlantUML reported an error in $base.puml (svg):" >&2
  printf '%s\n' "$err" >&2
  exit 1
fi

echo "puml-explainer: wrote $dir/$base.png"
echo "puml-explainer: wrote $dir/$base.svg"
