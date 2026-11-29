#!/usr/bin/env bash
# Create or update every custom playground template in playgrounds/*.yaml.
#
#   scripts/sync-playgrounds.sh            # all templates
#   scripts/sync-playgrounds.sh infra-lab-k8s-base
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)

if [[ $# -gt 0 ]]; then
  files=()
  for n in "$@"; do files+=("$root/playgrounds/$n.yaml"); done
else
  files=("$root"/playgrounds/*.yaml)
fi

for f in "${files[@]}"; do
  [[ -f "$f" ]] || { echo "No such template: $f" >&2; exit 1; }
  name=$(basename "$f" .yaml)
  base=$(awk -F': *' '/^base:/ {print $2; exit}' "$f")
  manifest_name=$(awk -F': *' '/^name:/ {print $2; exit}' "$f")
  [[ "$manifest_name" == "$name" ]] || { echo "$f: name '$manifest_name' must match file name '$name'" >&2; exit 1; }

  if labctl playground manifest "$name" >/dev/null 2>&1; then
    echo "==> Updating $name"
    labctl playground update "$name" -f "$f"
  else
    [[ -n "$base" ]] || { echo "$f: missing 'base:'" >&2; exit 1; }
    echo "==> Creating $name (base: $base)"
    labctl playground create "$name" --base "$base" -f "$f"
  fi
done

echo
echo "Try one: labctl playground start <name>   (then: labctl playground destroy <play-id>)"
