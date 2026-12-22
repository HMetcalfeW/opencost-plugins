# OpenRouter plugin: test evidence for opencost-plugins#107

Evidence for [opencost/opencost-plugins#107](https://github.com/opencost/opencost-plugins/pull/107). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `38217daecf1888e1572abc62e950b52ecdc48f5b` (the PR)

The tests use a local HTTP server and made-up data, so they need no key.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | `main` has no such plugin |
| [after/result.txt](after/result.txt) | `go vet`, `gofmt`, tests, race detector, coverage and builds |
| [after/unit-tests.txt](after/unit-tests.txt) | full test output. `TestBinary` starts the built plugin and calls it over gRPC, as OpenCost does |
| [live-check.md](live-check.md) | the comparison with a real OpenRouter account, without amounts |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git and Go 1.27.3 or later, but no OpenRouter key.

**Not tested:** see the end of [live-check.md](live-check.md).
