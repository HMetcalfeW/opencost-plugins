# Secrets the integration tests can read: test evidence for opencost-plugins#102

Evidence for [opencost/opencost-plugins#102](https://github.com/opencost/opencost-plugins/pull/102). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `e610db7a6044bb609df82e513c8ced90ea772797` (the PR)

`test-step-env.mjs` follows the workflow up to its test step with six fake secrets, then starts a child process and lists which values it can read. On `main` it runs the real `secrets-to-env-action`, without a network.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | `main` |
| [after/result.txt](after/result.txt) | the PR |
| [fake-secrets.json](fake-secrets.json) | the fake values |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git, curl and Docker.

**Not tested:** the workflow on GitHub, the real secrets and their names. GitHub has disabled the workflow for inactivity.
