# Checksums for release files: test evidence for opencost-plugins#100

Evidence for [opencost/opencost-plugins#100](https://github.com/opencost/opencost-plugins/pull/100). This branch is not meant to be merged.

- **Before:** `dd5a24bdf131210204e397558a79bc569928febc` (`main`)
- **After:** `59dbbe2abe955ec4522c1e1272ecac0922515a74` (the PR)

The `Generate checksums` step is read from the workflow and run on the 12 files of release v0.0.16.

| File | What it shows |
|---|---|
| [before/result.txt](before/result.txt) | files a release uploads on `main` |
| [after/result.txt](after/result.txt) | output of the step, and the files a release would upload |
| [after/checksums.txt](after/checksums.txt) | the generated file |
| [after/verify.txt](after/verify.txt) | every file checked against it, and compared with the SHA-256 that GitHub records |
| [after/one-byte-changed.txt](after/one-byte-changed.txt) | one plugin checked in the Helm chart's `curl` image, before and after changing one byte |

## Run it again

```sh
./reproduce.sh
git diff   # shows anything that came out differently
```

It needs git, curl, jq and Docker. It downloads about 420 MB.

**Not tested:** the release workflow itself. It runs only when a version tag is pushed.
