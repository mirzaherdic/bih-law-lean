---
name: ship-batch
description: Placeholder required by the agent runner contract. This project has no batches or deployments.
---

# Ship batch

This project has no deployment: work is live when its PR merges to `main`. The runner's
checkpoint helper always reports nothing to ship, so this skill should never run.

If it does run, change nothing and report `outcome: not_deployed`, `summary: "bih-law has no
batches; nothing was done."`, every list empty, `staging_sha: null`.
