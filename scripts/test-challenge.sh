#!/usr/bin/env bash
# Push a challenge and prove it is solvable in a fresh, live attempt:
#   push → start → init tasks pass → baseline (no verification task passed yet)
#   → apply .solution-01.sh inside the VM → all tasks complete → stop.
#
#   scripts/test-challenge.sh <name> [solution-file] [--remote-name <name-with-suffix>]
#
# Content scripts only ever run inside the playground, never locally.
set -euo pipefail

name=${1:?usage: $0 <name> [solution-file] [--remote-name <remote>]}
shift
solution=.solution-01.sh
remote=$name
while [[ $# -gt 0 ]]; do
  case $1 in
    --remote-name) remote=$2; shift 2 ;;
    *) solution=$1; shift ;;
  esac
done

root=$(cd "$(dirname "$0")/.." && pwd)
dir="$root/challenges/$name"
[[ -f "$dir/index.md" ]]  || { echo "No $dir/index.md" >&2; exit 1; }
[[ -f "$dir/$solution" ]] || { echo "No $dir/$solution" >&2; exit 1; }

play_id=""
cleanup() {
  echo "==> Stopping the attempt"
  labctl challenge stop "$remote" >/dev/null 2>&1 \
    || { [[ -n "$play_id" ]] && labctl playground destroy "$play_id"; } || true
}

echo "==> Pushing $remote"
labctl content push challenge "$remote" --dir "$dir" --force

labctl challenge stop "$remote" >/dev/null 2>&1 || true   # make sure the attempt is fresh

echo "==> Starting a fresh attempt"
out=$(labctl challenge start "$remote" --no-open --no-ssh --skip-wait-init 2>&1)
echo "$out"
play_id=$(grep -oE 'play ID: [A-Za-z0-9_-]+' <<<"$out" | awk '{print $3}' || true)
[[ -n "$play_id" ]] || play_id=$(labctl playground list --filter "challenge=$remote" -q 2>/dev/null | head -1 || true)
[[ -n "$play_id" ]] || { echo "Could not determine the play ID" >&2; exit 1; }
trap cleanup EXIT
echo "    play ID: $play_id"

echo "==> Waiting for init tasks"
labctl playground tasks "$play_id" --kind init --wait --fail-fast --timeout 5m -o yaml >/dev/null \
  || { labctl playground tasks "$play_id" --kind init -o yaml; echo "FAIL: init tasks" >&2; exit 1; }

echo "==> Baseline: no verification task may pass before the learner acts"
sleep 10
baseline=$(labctl playground tasks "$play_id" --kind regular -o yaml)
if grep -qE 'status: 40\b' <<<"$baseline"; then
  echo "$baseline"
  echo "FAIL: a verification task already passed after init (the challenge solves itself)" >&2
  exit 1
fi

echo "==> Applying $solution inside the playground"
{ echo 'set -exuo pipefail'; cat "$dir/$solution"; } | labctl ssh "$play_id" -- bash -s

echo "==> Waiting for all verification tasks"
if labctl playground tasks "$play_id" --wait --fail-fast --timeout 5m -o yaml >/dev/null; then
  echo "PASS: $name is solvable with $solution"
else
  labctl playground tasks "$play_id" -o yaml
  echo "FAIL: verification tasks did not complete" >&2
  exit 1
fi
