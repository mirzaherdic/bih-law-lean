# Agents

This repository is worked unattended by the agent runner. For an issue, follow
`.claude/skills/deliver-issue/SKILL.md`. The method's core is `docs/method.md`; its modules in `docs/method/`
are read by issue type (the skill's step 2). The plan is `docs/roadmap.md`, lessons are in
`documentation/agent-guidance/README.md`.

- Lean 4 core only (no Mathlib): `lake build <module>` for what you change; GitHub Actions runs the full build on every PR. Toolchain in `lean-toolchain`; elan in `~/.elan/bin`.
- Python 3 standard library for scripts.
- Never edit the main checkout; work in `.worktrees/<issue>`.
- Keep Markdown files that sessions read under 40,000 characters: split by subject in the same PR (`docs/method.md`, "File size").
- Never cite a legal text you have not read in `corpus/`.
- The owner cannot supply scans, downloads or gazette pages: a text no agent can find is unavailable. Record what was searched and go on; never hand back to ask for it.
- **Language:** everything meant for lawyers or for anyone in Bosnia and Herzegovina is in Bosnian only: review packets and their overview, e-mails and letters, PDFs, questions, answers to comments, posts and summaries of findings. No English beside it. English is for explaining the project itself and for GitHub: README, method, code, issues, pull requests, releases. A finding sent to a lawyer needs `explanation_bs`.
