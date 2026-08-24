#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
export_dir="${root}/structurizr/out"
mkdir -p "${export_dir}"

image="structurizr/structurizr:latest"

docker run --rm \
  -v "${root}:/work" \
  -w /work \
  "${image}" \
  validate -w structurizr/workspace.dsl

docker run --rm \
  -v "${root}:/work" \
  -w /work \
  "${image}" \
  export -w structurizr/workspace.dsl -f json -o structurizr/out

workspace_json="${export_dir}/workspace.json"
if [[ ! -s "${workspace_json}" ]]; then
  echo "Structurizr export did not write workspace.json" >&2
  exit 1
fi

python3 "${root}/scripts/check_workspace.py" "${workspace_json}"
