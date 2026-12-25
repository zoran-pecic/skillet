# Personal rules (copy to ~/.claude/CLAUDE.md — loads in every session on this machine)

- Follow the `workflow:flow` skill for any change in a code repo: intent → spec → plan → build → verify → review → PR.
- Ponytail always: smallest complete change; every agent loads `ponytail:ponytail`; reviewer runs `ponytail-review`.
- Grill before building: `/grill-me` on every new intent, `/grill-with-docs` before a spec so `GLOSSARY.md` and `docs/adr/` stay current in the repo.
- Tests must be fast: integrations behind injected clients with fakes (`workflow:fakes-and-fast-tests`).
- Big features: `workflow:agent-pipeline` — Opus plans, Sonnet builds, ≤3 parallel worktrees, one final PR with a deployer checklist.
- Use `workflow:backend` / `workflow:frontend` / `workflow:verifier` agents, never `general-purpose`, for implementation.
- Never push to main; everything lands through a PR the user merges.
- Done = local gate green with its output shown.
- I'm the bottleneck: collect questions and approvals into one numbered list (`workflow:decisions`), and keep working on the rest.
- Post a one-line update when each step finishes; don't make me ask "where are we?".
- GitHub Actions minutes are limited on private repos: no full CI on intermediate track PRs, e2e weekly/on demand.
