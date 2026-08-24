#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${root}/docs/diagrams"
mkdir -p "${out}"

docker run --rm \
  -v "${root}:/work" \
  -w /work \
  plantuml/plantuml:latest \
  -tsvg -failfast -o /work/docs/diagrams \
  /work/c4/01-system-context.puml \
  /work/c4/02-container.puml \
  /work/c4/03-component-catalog-api.puml

echo "Wrote SVG files to ${out}"
ls -1 "${out}"
