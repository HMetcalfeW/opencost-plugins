Looked up on 2026-12-22 with `git ls-remote https://github.com/<action> refs/tags/<tag>`.

| Workflow | Action | Tag on `main` | That tag's commit | Version in this PR | That version's commit | Commit pinned | Result |
|---|---|---|---|---|---|---|---|
| build-and-publish-release.yml | actions/checkout | v4 | `11d5960a326750d5838078e36cf38b85af677262` | v4.4.0 | `11d5960a326750d5838078e36cf38b85af677262` | `11d5960a326750d5838078e36cf38b85af677262` | same |
| build-and-publish-release.yml | extractions/setup-just | v2 | `dd310ad5a97d8e7b41793f8ef055398d51ad4de6` | v2.0.0 | `dd310ad5a97d8e7b41793f8ef055398d51ad4de6` | `dd310ad5a97d8e7b41793f8ef055398d51ad4de6` | same |
| build-and-publish-release.yml | actions/setup-go | v5 | `40f1582b2485089dde7abd97c1529aa768e1baff` | v5.6.0 | `40f1582b2485089dde7abd97c1529aa768e1baff` | `40f1582b2485089dde7abd97c1529aa768e1baff` | same |
| build-and-publish-release.yml | actions/cache | v4 | `0057852bfaa89a56745cba8c7296529d2fc39830` | v4.3.0 | `0057852bfaa89a56745cba8c7296529d2fc39830` | `0057852bfaa89a56745cba8c7296529d2fc39830` | same |
| build-and-publish-release.yml | softprops/action-gh-release | v2 | `3bb12739c298aeb8a4eeaf626c5b8d85266b0e65` | v2.6.2 | `3bb12739c298aeb8a4eeaf626c5b8d85266b0e65` | `3bb12739c298aeb8a4eeaf626c5b8d85266b0e65` | same |
| build-test.yaml | actions/checkout | v4 | `11d5960a326750d5838078e36cf38b85af677262` | v4.4.0 | `11d5960a326750d5838078e36cf38b85af677262` | `11d5960a326750d5838078e36cf38b85af677262` | same |
| build-test.yaml | extractions/setup-just | v2 | `dd310ad5a97d8e7b41793f8ef055398d51ad4de6` | v2.0.0 | `dd310ad5a97d8e7b41793f8ef055398d51ad4de6` | `dd310ad5a97d8e7b41793f8ef055398d51ad4de6` | same |
| build-test.yaml | actions/setup-go | v5 | `40f1582b2485089dde7abd97c1529aa768e1baff` | v5.6.0 | `40f1582b2485089dde7abd97c1529aa768e1baff` | `40f1582b2485089dde7abd97c1529aa768e1baff` | same |
| build-test.yaml | actions/cache | v4 | `0057852bfaa89a56745cba8c7296529d2fc39830` | v4.3.0 | `0057852bfaa89a56745cba8c7296529d2fc39830` | `0057852bfaa89a56745cba8c7296529d2fc39830` | same |
| build-test.yaml | actions/upload-artifact | v4 | `ea165f8d65b6e75b540449e92b4886f43607fa02` | v4.6.2 | `ea165f8d65b6e75b540449e92b4886f43607fa02` | `ea165f8d65b6e75b540449e92b4886f43607fa02` | same |
| stale.yml | actions/stale | v9 | `5bef64f19d7facfb25b37b414482c7164d639639` | v9.1.0 | `5bef64f19d7facfb25b37b414482c7164d639639` | `5bef64f19d7facfb25b37b414482c7164d639639` | same |
