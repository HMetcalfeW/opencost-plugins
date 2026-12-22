# Coverage artifact: test evidence for opencost-plugins#106

Evidence for [opencost/opencost-plugins#106](https://github.com/opencost/opencost-plugins/pull/106). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `b0b6210cd86303b4f4742774bd8466a95393728e` (the PR)

The plugins' tests run as in the build workflow. The workflow's `path:` patterns are then matched with `@actions/glob`, the library that `upload-artifact` uses, with the same options.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | `main`: patterns and the files they match |
| [after/result.txt](after/result.txt) | the same for the PR |
| [before/tests.txt](before/tests.txt) | test output on `main` |
| [after/tests.txt](after/tests.txt) | test output for the PR |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git, Go and Docker.

**Not tested:** the upload itself. The build run on the PR will be the first, once a maintainer approves it.
