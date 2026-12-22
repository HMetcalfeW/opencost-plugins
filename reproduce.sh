#!/usr/bin/env bash
# Looks up every pinned action with `git ls-remote` and runs actionlint on both versions.
# Needs git and Docker.
set -euo pipefail
cd "$(dirname "$0")"
BEFORE=dd5a24bdf131210204e397558a79bc569928febc   # main
AFTER=6a51cdc855d70922102a7142dc3be0f64a860ae4   # this PR
REPO=https://github.com/HMetcalfeW/opencost-plugins.git

mkdir -p work before after
[ -d work/repo ] || git clone -q "$REPO" work/repo
for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  rm -rf "work/$v"; mkdir -p "work/$v"
  git -C work/repo archive "$sha" | tar -x -C "work/$v"
done

# The commit a tag points to. An annotated tag has a second line, ending in ^{}, with the commit.
commit_of() { git ls-remote "https://github.com/$1" "refs/tags/$2" "refs/tags/$2^{}" | tail -1 | cut -f1; }
uses() { grep -hoE 'uses: .*' "work/$1/.github/workflows/$2" | sed 's/uses: *//'; }

{
  echo "Looked up on $(date -u +%Y-%m-%d) with \`git ls-remote https://github.com/<action> refs/tags/<tag>\`."
  echo
  echo "| Workflow | Action | Tag on \`main\` | That tag's commit | Version in this PR | That version's commit | Commit pinned | Result |"
  echo "|---|---|---|---|---|---|---|---|"
  for f in build-and-publish-release.yml build-test.yaml stale.yml; do
    paste -d'|' <(uses before $f) <(uses after $f) | while IFS='|' read -r old new; do
      action=${old%@*}; tag=${old#*@}; pin=${new#*@}; pin=${pin%% *}; version=${new##*# }
      tagged=$(commit_of "$action" "$tag"); versioned=$(commit_of "$action" "$version")
      result=DIFFERENT; [ "$pin" = "$tagged" ] && [ "$pin" = "$versioned" ] && [ "${new%@*}" = "$action" ] && result=same
      echo "| $f | $action | $tag | \`$tagged\` | $version | \`$versioned\` | \`$pin\` | $result |"
    done
  done
} > pins.md

for v in before after; do
  sha=$BEFORE; [ $v = after ] && sha=$AFTER
  {
    echo "commit: $sha"
    echo; echo "== actions not pinned to a commit, in the three workflows this PR changes"
    (cd "work/$v/.github/workflows" && grep -nE 'uses: ' build-and-publish-release.yml build-test.yaml stale.yml | grep -vE '@[0-9a-f]{40}' || echo none)
    echo; echo "== token permissions"
    for f in build-and-publish-release.yml build-test.yaml stale.yml; do
      echo "$f: $(docker run --rm -i mikefarah/yq:4.55.1 -o json -I0 '.permissions // "not set, so the repo default applies"' < "work/$v/.github/workflows/$f")"
    done
    echo; echo "== actionlint 1.7.12"
    rc=0
    docker run --rm -v "$PWD/work/$v:/repo:ro" -w /repo rhysd/actionlint:1.7.12 -oneline -no-color \
      .github/workflows/build-and-publish-release.yml .github/workflows/build-test.yaml .github/workflows/stale.yml || rc=$?
    echo "exit code: $rc"
  } > "$v/result.txt"
done
strip() { sed -n '/^== actionlint/,$p' "$1/result.txt" | sed -E 's/^([^:]+):[0-9]+:[0-9]+:/\1:/; s/[0-9]+:[0-9]+:/_:/g'; }
{ echo "actionlint findings, main against this PR, ignoring line numbers:"; if diff <(strip before) <(strip after); then echo "no difference"; fi; } > actionlint-diff.txt
