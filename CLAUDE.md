# Agents

This repository is worked unattended by the agent runner. For an issue, follow
`.claude/skills/deliver-issue/SKILL.md`. The method is `docs/method.md`, the plan is
`docs/roadmap.md`, lessons are in `documentation/agent-guidance/README.md`.

- Lean 4 core only (no Mathlib): `lake build`. Toolchain in `lean-toolchain`; elan in `~/.elan/bin`.
- Python 3 standard library for scripts.
- Never edit the main checkout; work in `.worktrees/<issue>`.
- Never cite a legal text you have not read in `corpus/`.
