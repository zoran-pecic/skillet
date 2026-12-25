---
name: flow
description: The user's end-to-end way of building software with Claude — intent → spec → plan → build → verify → review → PR → deploy → maintain, with a committed artifact at each step and one approval, the merge. Use at the start of any feature, bug fix or change in a code repo, when the user asks "how do we work", "what's next", or when deciding whether to plan, build, review or ship.
---

# The flow

Every stage ends by committing one artifact; the next stage starts by reading it. The user works alone and approves once: **the merge**.
A request to build something is the go-ahead; go from intent to a green PR without stopping for approval.

| # | Stage | Artifact (committed) | User | How |
|---|---|---|---|---|
| 1 | Intent | `docs/intent/<date>-<slug>.md` (one per idea, `Status:` line) | — | `workflow:intent`, then settle the open questions (below) |
| 2 | Spec | `docs/superpowers/specs/<date>-<slug>-design.md` + **`GLOSSARY.md`, `docs/adr/`** | — | `workflow:planner` |
| 3 | Plan | `docs/superpowers/plans/<date>-<slug>.md` | — | `workflow:planner`; big work → `workflow:agent-pipeline` |
| 4 | Build | code + tests on a branch/worktree | — (auto mode) | agents `workflow:backend` / `workflow:frontend`; `workflow:fakes-and-fast-tests`, `workflow:testing` |
| 5 | Verify | gate output pasted in chat | — | repo's local gate (CLAUDE.md "Verify") and its `verify` skill, then `workflow:verifier` |
| 6 | Review | review findings fixed | — | `workflow:reviewer`: bugs, security, plan, tests, **ponytail**, **docs** (uses `REVIEW.md`) |
| 7 | PR | PR with deployer checklist | **merge** | `commit-commands:commit-push-pr` |
| 8 | Deploy | GitHub Actions run | user merges | repo's deploy workflow; agent never pushes to main |
| 9 | Maintain | new `docs/intent/…` from a failure | triage | weekly e2e / Sentry failure → write an intent |

## Which model does what
| Job | Model | Agent |
|---|---|---|
| Spec + plan | Opus (Fable for hard architecture/security design — ~2× the cost) | `workflow:planner` |
| Implementation of a plan | Sonnet | `workflow:backend`, `workflow:frontend` |
| Verify (run gate + app) | Sonnet | `workflow:verifier` |
| Code + security review | Opus, fresh context, never the agent that wrote the code | `workflow:reviewer` |

Small tasks in the main session don't need agents — just use the session model.

## Sizing — skip stages for small work
- **Tiny** (typo, one-line fix, config): build → verify → PR. No intent.
- **Bug:** write a failing test first, confirm it fails for the right reason, commit it, then fix without editing the test.
- **Small feature** (one app, no migration, no change to auth, money or a public API, and you can say how to check it): intent with a goal and a check → build → verify → review → PR. No spec or plan file. It turns out bigger: stop and go to Feature.
- **Feature:** all stages. More than ~3 independent parts → `workflow:agent-pipeline`.

## The user is the bottleneck: batch around them
- Never stop to have an intent, spec or plan approved. Questions only the user can answer go through `workflow:decisions`: one numbered list with suggestions, answered in one message. Never one question at a time while other work could continue.
- Before a long or cloud run, ask everything it could stop on. Then run to the PR without the user.
- Still ask first for what a closed PR can't undo: production changes, deleting data, spending money, messages to other people.
- The PR starts with **Decided without you**: each choice that changes what the user gets, and the option not taken.
- Give agents the **goal, the check and the limits**, not a list of steps ("export works for 5,000 rows in under 2 s, checked with the seed data; don't touch auth"). With a number to hit, keep going until it's hit.
- After opening the PR, stay on it: fix failing checks and answer review comments until it's green. Merging stays with the user.

## Open questions and docs (features)
- Go through the questions `/grill-me` would ask and answer them yourself from the code, the docs and earlier decisions. Write the answers in the intent. Ask the user only what they alone know and what would change the result, once, with a suggestion; build on the suggestion meanwhile.
- `/grill-me` and `/grill-with-docs` are for when the user asks to think something through together. Run them in the main session; agents can't interview the user.
- The planner writes new terms to `GLOSSARY.md` and lasting decisions to `docs/adr/NNNN-<decision>.md`.
- Docs live in the repo and are committed with the change: `GLOSSARY.md`, `docs/adr/`, `docs/intent/`, specs, plans. A change that renames a domain term or makes a lasting decision updates them in the same PR.

## Ponytail (required in every stage)
Every session and agent loads `ponytail:ponytail`: smallest complete change, no speculative code, `shortcut:` comments for known limits. At the end, `ponytail:ponytail-review` runs inside the reviewer; `/ponytail-debt` lists deferred shortcuts before a release.

## Rules that hold in every stage
- Work inside the repo folder so its CLAUDE.md, skills and settings load.
- New asks during a build become their own intent, built next, not added to the running plan (unless the user says "add now").
- When Claude makes the same mistake twice, add one line to the repo's CLAUDE.md "Things Claude gets wrong".
- "Done" means the local gate ran green and its output was shown. No claims without output.
- Keep the user posted: one line per finished step; for long runs keep a live status page.
