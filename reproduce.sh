#!/usr/bin/env bash
# Follows both label workflows for every event and role, against a fake GitHub API.
# Needs git, curl, jq and Docker. Nothing is sent to GitHub except public reads for before/issue-62.txt.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=9df29a903910b36afdc4206bdc6a84c875abf294   # this PR
REPO=https://github.com/HMetcalfeW/opencost-plugins.git

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done

for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  for f in label-comments auto_label_issues; do
    docker run --rm -i mikefarah/yq:4.55.1 -o json < "work/$v/.github/workflows/$f.yml" > "work/$v/$f.json"
  done
  { echo "commit: $sha"
    docker run --rm --network none -v "$PWD:/evidence:ro" python:3-slim \
      python3 -I /evidence/simulate.py "/evidence/work/$v/label-comments.json" "/evidence/work/$v/auto_label_issues.json"
  } > "$v/result.txt"
done

# What the old bot did on a real issue. ameijer is listed in MAINTAINERS.md.
{ echo "opencost/opencost-plugins#62, comments and label changes, from the public API"
  echo
  curl -fsSL "https://api.github.com/repos/opencost/opencost-plugins/issues/62/timeline?per_page=100" |
    jq -r '.[] | select(.event == "commented" or .event == "labeled" or .event == "unlabeled") | "\(.created_at) \(.event) by \(.actor.login) \(.label.name // "")"'
  echo
  curl -fsSL "https://api.github.com/repos/opencost/opencost-plugins/issues/62" | jq -r '"labels today: " + ([.labels[].name] | join(", "))'
} > before/issue-62.txt
