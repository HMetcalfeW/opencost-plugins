#!/usr/bin/env bash
# Lists the secrets the integration test step can read, using fake values only.
# Needs git, curl and Docker.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=e610db7a6044bb609df82e513c8ced90ea772797   # this PR
REPO=https://github.com/HMetcalfeW/opencost-plugins.git

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done
# The commit that oNaiPs/secrets-to-env-action@v1 points to
ACTION=75f319b3c8c926ac2eabcca34daa6cf531daf32f

mkdir -p work/action
[ -d work/action/dist ] || curl -fsSL "https://codeload.github.com/oNaiPs/secrets-to-env-action/tar.gz/$ACTION" |
  tar -xz --strip-components=1 -C work/action

for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  docker run --rm -i mikefarah/yq:4.55.1 -o json < "work/$v/.github/workflows/run-integration-tests.yaml" > work/workflow.json
  { echo "commit: $sha"
    docker run --rm --network none -v "$PWD:/evidence:ro" node:24-slim \
      node /evidence/test-step-env.mjs /evidence/work/workflow.json /evidence/work/action/dist/index.js /evidence/fake-secrets.json
  } > "$v/result.txt"
done
