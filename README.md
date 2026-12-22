# Integration harness: test evidence for opencost-plugins#105

Evidence for [opencost/opencost-plugins#105](https://github.com/opencost/opencost-plugins/pull/105). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `42d4cc0fbea37ee931689937ae7d15d7431a10c7` (the PR)

The real harness runs on the same fake plugins at both commits. The plugins are real processes that it starts and calls over gRPC.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | `main`: exit code, plugins tested and files left behind, for six cases |
| [after/result.txt](after/result.txt) | the same for the PR, and the unit test totals |
| [before/full-log.txt](before/full-log.txt) | full output on `main` |
| [after/full-log.txt](after/full-log.txt) | full output for the PR |
| [after/unit-tests.txt](after/unit-tests.txt) | unit test output for the PR |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git and Docker.

**Not tested:** the real Datadog, MongoDB Atlas and OpenAI services, and the workflow on GitHub, which is disabled for inactivity.
