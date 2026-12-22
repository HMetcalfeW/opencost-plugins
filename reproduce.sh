#!/usr/bin/env bash
# Runs the OpenRouter plugin's checks. Needs git and Go 1.27.3 or later, but no OpenRouter key.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=38217daecf1888e1572abc62e950b52ecdc48f5b   # this PR
REPO=${REPO:-https://github.com/HMetcalfeW/opencost-plugins.git}

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done

names() { grep -v '^#' "work/$1/manifest" | grep . | paste -sd, - | sed 's/,/, /g'; }
{ echo "commit: $BEFORE"; echo; echo "plugins in manifest: $(names before)"
  [ -d work/before/pkg/plugins/openrouter ] || echo "pkg/plugins/openrouter: not there"; } > before/result.txt

in_plugin() { (cd work/after/pkg/plugins/openrouter && export GOFLAGS='-buildvcs=false -mod=readonly' GOWORK=off && bash -c "$1"); }
{ echo "commit: $AFTER"; echo; echo "plugins in manifest: $(names after)"; echo; in_plugin 'go version'
  check() { echo; echo "== $1"; rc=0; in_plugin "$1" || rc=$?; echo "exit code: $rc"; }
  check 'go vet ./...'
  check 'gofmt -l .'
  check 'go test -count=1 -cover ./...'
  check 'go test -count=1 -race ./...'
  for target in linux/amd64 linux/arm64 darwin/amd64 darwin/arm64; do
    check "CGO_ENABLED=0 GOOS=${target%/*} GOARCH=${target#*/} go build -o ../../../plugin.bin ./cmd/main && echo built $target"
  done
} > after/result.txt 2>&1
in_plugin 'go test -count=1 -v ./...' > after/unit-tests.txt 2>&1 || true
{ echo; echo "== go test -v, in unit-tests.txt"; echo "$(grep -cE '^ *--- PASS' after/unit-tests.txt) passed, subtests included"; echo "$(grep -cE '^ *--- FAIL' after/unit-tests.txt) failed"; } >> after/result.txt
