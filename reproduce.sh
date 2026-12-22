#!/usr/bin/env bash
# Runs tools/check-manifest on good and bad manifests, and on every open PR.
# Needs git, curl, jq and Docker.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=959e0cf3ebf5738c76f4c4315387b735658d517e   # this PR
REPO=https://github.com/HMetcalfeW/opencost-plugins.git

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done

on_pr() { # workflows that run on a pull request
  for f in "work/$1"/.github/workflows/*; do
    docker run --rm -i mikefarah/yq:4.55.1 -e '.on | has("pull_request")' < "$f" >/dev/null 2>&1 && basename "$f"
  done || true
}
{ echo "commit: $BEFORE"
  echo; echo "== workflows that run on a pull request"; on_pr before
  echo; echo "== last run of update-manifest.yaml on GitHub"
  api=https://api.github.com/repos/opencost/opencost-plugins/actions
  curl -fsSL "$api/workflows/update-manifest.yaml/runs?per_page=1" | jq -r '.workflow_runs[0] | "\(.created_at) \(.conclusion) \(.html_url)", .jobs_url' > work/run.txt
  head -1 work/run.txt
  curl -fsSL "$(tail -1 work/run.txt)" | jq -r '.jobs[].steps[] | select(.name | test("Set up|Post|Complete") | not) | "  \(.name): \(.conclusion)"'
} > before/result.txt

{ echo "commit: $AFTER"; echo; echo "== workflows that run on a pull request"; on_pr after; echo
  docker run --rm -v "$PWD/work/after:/repo:ro" -v "$PWD/cases.sh:/cases.sh:ro" ubuntu:24.04 bash /cases.sh
} > after/result.txt

# Each open PR as it would be after merging into main today
git -C work/repo fetch -q https://github.com/opencost/opencost-plugins.git main
main=$(git -C work/repo rev-parse FETCH_HEAD)
rm -rf work/prs; mkdir -p work/prs
curl -fsSL "https://api.github.com/repos/opencost/opencost-plugins/pulls?state=open&per_page=100" | jq -r '.[].number' | sort -n > work/numbers.txt
while read -r n; do
  git -C work/repo fetch -q https://github.com/opencost/opencost-plugins.git "refs/pull/$n/head"
  mkdir "work/prs/$n"
  tree=$(git -C work/repo merge-tree --write-tree "$main" FETCH_HEAD) || { echo conflict > "work/prs/$n/skip"; continue; }
  git -C work/repo archive "$tree" manifest pkg/plugins | tar -x -C "work/prs/$n"
done < work/numbers.txt
docker run --rm -v "$PWD/work/prs:/prs:ro" -v "$PWD/work/after/tools:/tools:ro" ubuntu:24.04 bash -c '
  echo "main: '"$main"'"; echo
  for n in $(ls /prs | sort -n); do
    cd /prs/$n; [ -f skip ] && { echo "#$n skipped, conflicts with main"; continue; }
    if out=$(/tools/check-manifest 2>&1); then echo "#$n passes"
    else echo "#$n fails: $(echo "$out" | grep -E "^[+-][^+-]" | sed "s/^+/missing from manifest: /; s/^-/not a plugin: /" | paste -sd"," | sed "s/,/, /g")"; fi
  done' > after/open-prs.txt
