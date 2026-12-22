#!/usr/bin/env bash
# Runs the plugins' tests as the build workflow does, then matches the artifact's `path:` patterns
# with @actions/glob, the library upload-artifact uses. Needs git, Go and Docker.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=b0b6210cd86303b4f4742774bd8466a95393728e   # this PR
REPO=https://github.com/HMetcalfeW/opencost-plugins.git

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done

mkdir -p work/npm
[ -d work/npm/node_modules ] || docker run --rm -v "$PWD/work/npm:/npm" -w /npm node:24-slim npm install --silent --no-audit --no-fund @actions/glob@0.5.0

for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  # The command of `just test-all-plugins`, then the three small files the workflow writes.
  (cd "work/$v" && export CGO_ENABLED=0 GOFLAGS=-buildvcs=false GOWORK=off
    go version
    find ./pkg/plugins -type f -iname go.mod -print0 | xargs -0 -I{} ./tools/run-tests {}
    echo 106 > pr_num.txt; echo main > base.txt; echo ci/coverage-artifact > head.txt) > "$v/tests.txt" 2>&1
  docker run --rm -i mikefarah/yq:4.55.1 \
    '.jobs[].steps[] | select(.name == "Upload code coverage") | .with.path' < "work/$v/.github/workflows/build-test.yaml" > work/patterns.txt
  { echo "commit: $sha"
    echo; echo "== coverage files that the tests wrote"; (cd "work/$v" && find pkg -name coverage.out | sort)
    echo; echo "== path: patterns in the workflow"; cat work/patterns.txt
    echo; echo "== files that go into the oc-code-coverage artifact"
    docker run --rm --network none -v "$PWD/work/$v:/repo:ro" -v "$PWD/work/npm/node_modules:/node_modules:ro" \
      -v "$PWD/match.mjs:/match.mjs:ro" -v "$PWD/work/patterns.txt:/patterns.txt:ro" -w /repo node:24-slim node /match.mjs
  } > "$v/result.txt"
done
