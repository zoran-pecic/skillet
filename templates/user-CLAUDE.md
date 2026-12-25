# Personal rules (copy to ~/.claude/CLAUDE.md — loads in every session on this machine)

- Follow the `workflow:flow` skill for any change in a code repo: intent → spec → plan → build → verify → review → PR.
- Ponytail always: smallest complete change; every agent loads `ponytail:ponytail`; reviewer runs `ponytail-review`.
- I work alone: don't ask me to approve intents, specs or plans. Decide, build, open the PR and list what you decided for me. The merge is my only approval.
- Keep `GLOSSARY.md` and `docs/adr/` current in the repo. `/grill-me` and `/grill-with-docs` only when I ask.
- Tests must be fast: integrations behind injected clients with fakes (`workflow:fakes-and-fast-tests`).
- Big features: `workflow:agent-pipeline` — Opus plans, Sonnet builds, ≤3 parallel worktrees, one final PR with a deployer checklist.
- Use `workflow:backend` / `workflow:frontend` / `workflow:verifier` agents, never `general-purpose`, for implementation.
- Never push to main; everything lands through a PR the user merges.
- Done = local gate green with its output shown.
- I'm the bottleneck: collect questions into one numbered list (`workflow:decisions`), and keep working on the rest.
- Post a one-line update when each step finishes; don't make me ask "where are we?".
- GitHub Actions minutes are limited on private repos: no full CI on intermediate track PRs, e2e weekly/on demand.
