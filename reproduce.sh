#!/usr/bin/env bash
# Runs the release workflow's checksum step on the v0.0.16 release files.
# Needs git, curl, jq and Docker. Downloads about 420 MB.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=59dbbe2abe955ec4522c1e1272ecac0922515a74   # this PR
REPO=https://github.com/HMetcalfeW/opencost-plugins.git

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done
RELEASE=v0.0.16
WORKFLOW=.github/workflows/build-and-publish-release.yml

mkdir -p work/build
curl -fsSL "https://api.github.com/repos/opencost/opencost-plugins/releases/tags/$RELEASE" > work/release.json
jq -r '.assets[] | .name + " " + .browser_download_url' work/release.json | while read -r name url; do
  [ -f "work/build/$name" ] || curl -fsSL -o "work/build/$name" "$url"
done
# GitHub's own SHA-256 of each file, to compare with
jq -r '.assets[] | (.digest | ltrimstr("sha256:")) + "  " + .name' work/release.json > work/github-digests.txt

for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -f work/build/checksums.txt
  docker run --rm -i mikefarah/yq:4.55.1 \
    '.jobs[].steps[] | select(.name == "Generate checksums") | .run' \
    < "work/$v/$WORKFLOW" > work/step.sh
  {
    echo "commit: $sha"
    if [ -s work/step.sh ]; then
      echo; echo "== output of the \"Generate checksums\" step, on ubuntu:24.04"
      docker run --rm -v "$PWD/work/build:/build" -v "$PWD/work/step.sh:/step.sh:ro" -w /build ubuntu:24.04 bash -e /step.sh
    else
      echo; echo "== the workflow has no \"Generate checksums\" step"
    fi
    echo; echo "== files the release would upload (build/*)"
    (cd work/build && ls -1)
  } > "$v/result.txt"
done
cp work/build/checksums.txt after/checksums.txt

{
  echo "== every file against checksums.txt, on ubuntu:24.04"
  docker run --rm -v "$PWD/work/build:/build:ro" -w /build ubuntu:24.04 sha256sum -c checksums.txt
  echo; echo "== checksums.txt against the SHA-256 that GitHub records for each file"
  if diff <(sort -k2 work/build/checksums.txt) <(sort -k2 work/github-digests.txt); then echo "identical, $(wc -l < work/github-digests.txt | tr -d ' ') files"; fi
} > after/verify.txt

# One plugin, checked the way the Helm chart would, with one byte then changed.
docker run --rm -v "$PWD/work/build:/build:ro" -w /tmp curlimages/curl:8.24.0 sh -c '
  f=datadog.ocplugin.linux.amd64
  cp /build/$f /build/checksums.txt .
  check() { grep " $f\$" checksums.txt | sha256sum -c -; echo "exit code: $?"; }
  echo "== $f as published"; check
  printf "\001" | dd of=$f bs=1 seek=1000 conv=notrunc 2>/dev/null
  echo; echo "== same file, same size, byte 1000 changed ($(cmp -l /build/$f $f | wc -l) byte differs)"; check
' > after/one-byte-changed.txt 2>&1
