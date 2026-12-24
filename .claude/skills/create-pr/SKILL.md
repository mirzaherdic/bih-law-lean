---
name: create-pr
description: Open a pull request for this project's work, with a body that lets a later reader check it.
---

# Create a PR

1. Push the branch, through the preflight: `python3 scripts/check_all.py --preflight && git push -u origin HEAD`.
2. Open the PR against `main`:

```bash
gh pr create --base main --title "MH-123: <what changed>" --body-file <file>
```

The body has three short sections:

- **What changed**: acts ingested, norms extracted, findings added/certified/rejected (with ids), tooling.
- **How it was checked**: the commands from the deliver skill's "Check" step, and which
  findings were reread against which corpus files.
- **Not verified**: anything that rests on a text you could not read officially.

End the body with `Linear: MH-123`.

3. Merge it with `python3 scripts/merge_queue.py land <n>` (deliver skill, step 5), never with `gh pr merge`.
   That works only on the runner host; elsewhere stop at the open PR and tell the user to land it there.
