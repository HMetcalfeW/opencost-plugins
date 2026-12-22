# Live check against a real OpenRouter account

Run on 22 December 2026 at commit `bc0bd9e3409f86156b56adbbb92466a4efab0a09`, by the account's owner. Later commits in
the PR change only the plugin's README.

The plugin read the last 30 completed UTC days. Its daily costs were compared with the Activity page on
openrouter.ai, with the browser set to UTC. Amounts, dates, models and account details are left out because they
are private. This page is a summary, not the raw output, and `reproduce.sh` cannot repeat it.

| Day with usage | Plugin against the Activity page |
|---|---|
| 1 | matches |
| 2 | matches |
| 3 | not read on its own; it fits the page's rounded total |
| 4 | matches |

- The plugin reported no error and no unknown names.
- All 30 days came out the same as with the PR's first version, which called the API without the SDK.

**Not checked live:** spend on your own provider keys (BYOK) and more than one workspace, because the account has
neither; token counts, which were not compared with the page; a management key limited to reading activity, which
the README recommends; the integration harness; and the plugin inside a running OpenCost.
