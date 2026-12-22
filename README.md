# Pinned actions: test evidence for opencost-plugins#101

Evidence for [opencost/opencost-plugins#101](https://github.com/opencost/opencost-plugins/pull/101). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `6a51cdc855d70922102a7142dc3be0f64a860ae4` (the PR)

Each pinned commit is looked up from the action's tag, and `actionlint` runs on both versions.

| File | What it shows |
|---|---|
| [pins.md](pins.md) | every action: its tag on `main`, the commit of that tag, and the commit pinned |
| [before/result.txt](before/result.txt) | unpinned actions, token permissions and `actionlint` on `main` |
| [after/result.txt](after/result.txt) | the same for the PR |
| [actionlint-diff.txt](actionlint-diff.txt) | `actionlint` findings compared |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git and Docker.

**Not tested:** the workflows themselves. None of them has run with this change yet. A tag can move later, so `pins.md` may look different if you run this on another day.
