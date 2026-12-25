---
name: agent-pipeline
description: How to build a large feature with agents — Opus plans, Sonnet implements independent tracks in parallel git worktrees, one integration step, one final PR to main with a deployer checklist, live status board. Use when the user asks to implement a big feature, run agents in parallel, use worktrees, or "plan with opus, implement with sonnet".
---

# Agent pipeline

## 1. Plan (Opus)
- Start from the accepted `docs/intent/…md` (see the `intent` skill).
- One plan folder: `README.md` (goal, frozen contracts: API shapes, types, DB schema, file ownership per track) + one file per track.
- Answer in the plan, then start building without waiting for approval: what could this break, which step is riskiest, which options were rejected. Bar: someone who never saw the chat could build from the plan alone.
- Commit the plan. Contracts are frozen; tracks may not change them without updating the README in the same commit.

## 2. Build (Sonnet, parallel)
- Only tracks that touch different files run in parallel; tracks sharing files run one after another.
- **At most 3 parallel tracks** — more outruns the user's review.
- Each track: own git worktree, own branch, PR into an integration branch.
- Use the plugin agents (`workflow:backend`, `workflow:frontend`), never `general-purpose`, so the domain skills load. Every agent loads `ponytail:ponytail` and reports which skills it loaded.
- **CI minutes:** private repos have limited GitHub Actions minutes. Track PRs into the integration branch should not trigger full CI; agents run the local gate instead.

## 3. Integrate and verify
- One integration agent merges tracks, runs the full local gate (lint, types, all tests).
- Then run `workflow:verifier` in a fresh context against the plan.
- Verify agents' claims yourself (run the commands) before saying done.

## 4. One final PR to main
- Description ends with a deployer checklist:
  - **Before merge:** [ ] secrets/env added, [ ] migrations reviewed, …
  - **After merge:** [ ] health check URL, [ ] smoke test of the feature, …
- Run `/code-review` (or `ponytail:ponytail-review`) before opening it.

## Progress
- Keep one live status page (done / in progress / not started, per agent, plan links, definitions) and republish it on every step.
- Post a one-line update in chat each time a track finishes. Don't make the user ask "where are we?".
- Don't stop until everything in the plan is implemented and the gate is green.
