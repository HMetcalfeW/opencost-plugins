#!/usr/bin/env bash
# Runs the real harness on the same fake plugins, on main and on this PR, then the unit tests.
# Needs git and Docker. The first run downloads Go modules into two Docker volumes; remove them with
#   docker volume rm plugins-evidence-mod plugins-evidence-build
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=42d4cc0fbea37ee931689937ae7d15d7431a10c7   # this PR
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
  docker run --rm --cpus 3 -v plugins-evidence-mod:/go/pkg/mod -v plugins-evidence-build:/root/.cache/go-build \
    -v "$PWD/work/$v:/src:ro" -v "$PWD/fake-plugins:/fake:ro" -v "$PWD/cases.sh:/cases.sh:ro" -v "$PWD/$v:/out" \
    -e COMMIT="$sha" golang:1.27.4 bash /cases.sh
done
