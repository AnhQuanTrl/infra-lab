#!/usr/bin/env bash
# Scaffold a new challenge from a level template and register it on iximiuz Labs (private).
#
#   scripts/new-challenge.sh <L1|L2|L3|L4> <name> ["Title"]
#   scripts/new-challenge.sh L3 k8s-netpol-04-dns-blocked "DNS Stopped Working After a Policy Change"
set -euo pipefail

level=${1:?usage: $0 <L1|L2|L3|L4> <name> [title]}
name=${2:?usage: $0 <L1|L2|L3|L4> <name> [title]}
title=${3:-$name}

root=$(cd "$(dirname "$0")/.." && pwd)
template=$(ls -d "$root"/templates/challenge-"${level^^}"-*/ 2>/dev/null | head -1 || true)
dest="$root/challenges/$name"

[[ -n "$template" ]] || { echo "No template for level $level" >&2; exit 1; }
[[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)+$ ]] || { echo "Name must be lowercase-with-dashes: <tool>-<topic>-<NN>-<slug>" >&2; exit 1; }
[[ ! -e "$dest" ]] || { echo "$dest already exists" >&2; exit 1; }

# 1. Create the (private) content on the server. This also scaffolds $dest.
labctl content create challenge "$name" --dir "$dest" --no-open

# 2. Replace the default scaffold with our template.
rm -f "$dest/index.md" "$dest/solution.md"
cp -R "$template". "$dest/"

topic=$(echo "$name" | cut -d- -f2)
sed -i.bak \
  -e "s|__NAME__|$name|g" \
  -e "s|__TITLE__|${title//|/\\|}|g" \
  -e "s|__TOPIC__|$topic|g" \
  -e "s|__DATE__|$(date +%F)|g" \
  "$dest/index.md" "$dest/solution.md" "$dest/.solution-01.sh"
rm -f "$dest"/*.bak "$dest"/.*.bak

echo
echo "Created $dest from $(basename "$template")"
echo "Remote names sometimes get a hex suffix. Check with: labctl content list --kind challenge"
echo "Next: edit index.md, then scripts/test-challenge.sh $name"
echo "Don't forget to add it to SYLLABUS.yaml (topic: $topic)."
