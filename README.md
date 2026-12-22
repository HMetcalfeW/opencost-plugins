# Label bots: test evidence for opencost-plugins#104

Evidence for [opencost/opencost-plugins#104](https://github.com/opencost/opencost-plugins/pull/104). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `9df29a903910b36afdc4206bdc6a84c875abf294` (the PR)

`simulate.py` follows the workflows' own conditions and scripts for every event and role, with a fake `gh` and `curl` in `fake-bin/`. Third-party label actions are not run; each counts as the change it is named after.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | `main` |
| [before/issue-62.txt](before/issue-62.txt) | a real issue on which a maintainer's reply did not clear the label |
| [after/result.txt](after/result.txt) | the PR, with failed API calls too |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git, curl, jq and Docker.

**Not tested:** the workflows on GitHub. They run only from the default branch, so the first real run is after merge. The fake `curl` gives every user the redirect seen in [this run](https://github.com/opencost/opencost-plugins/actions/runs/50608291549), whose actor is not a maintainer.
