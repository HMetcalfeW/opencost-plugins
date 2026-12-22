# Manifest check: test evidence for opencost-plugins#103

Evidence for [opencost/opencost-plugins#103](https://github.com/opencost/opencost-plugins/pull/103). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `959e0cf3ebf5738c76f4c4315387b735658d517e` (the PR)

`tools/check-manifest` runs on Ubuntu 24.04 against good and bad manifests, and against every open PR merged into `main`.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | `main`: what runs on a pull request, and the last run of the workflow that this PR removes |
| [after/result.txt](after/result.txt) | twelve cases with their output and exit codes |
| [after/open-prs.txt](after/open-prs.txt) | the result for each open PR on 22 December 2026 |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git, curl, jq and Docker.

**Not tested:** the new workflow on GitHub. Its first run needs a maintainer's approval.
