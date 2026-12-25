# Changelog

Versions follow `plugins/workflow/.claude-plugin/plugin.json` and git tags (`v0.3.0`).
Patch = wording/fixes, minor = new skill/agent/hook or changed behaviour, major = breaking change to the flow or file layout.

## 0.7.0 — 2026-12-25
Adapted from Boris Cherny's December 2026 tips.
- New `decisions` skill: everything waiting on the user in one numbered list, answered in one message.
- `flow`: one approval, the merge. Intents, specs and plans are still written but no longer wait for an OK; the PR lists what was decided without the user. Grilling only on request.
- `flow`: small features skip the spec and plan; agents get goal, check and limits; Claude stays on the PR until it's green.
- Verifier follows the repo's own `verify` skill; reviewer and planner read `docs/SECURITY.md`.
- Templates: `verify-SKILL.md`, `SECURITY.md`, `routines.md`.
- New plugin `offers` 0.1.0 with `offer-translation`.
- skillet itself: `CLAUDE.md`, `scripts/check.sh` and a `verify` skill.

## 0.6.0 — 2026-11-26
- Testing strategy: outside-in to decide what to test, bottom-heavy to write it (each case once, lowest layer that catches it).
- Plans carry a Test map (behaviour | layer | test); builders work outside-in from it; reviewer checks it for under- and over-testing.
- Signals for over- and under-testing in the `testing` skill.

## 0.5.0 — 2026-11-26
- Grilling is part of the flow: `/grill-me` on every intent, `/grill-with-docs` before the spec (main session), writing `GLOSSARY.md` + `docs/adr/` in the repo.
- Ponytail required in every stage; reviewer checks ponytail and docs.
- Planner reads the glossary and ADRs and adds new terms/decisions.
- `install.sh` ends with a check that required skills (workflow, ponytail, grill-me, grill-with-docs, grilling, domain-modeling, tdd, brainstorming, writing-plans) are installed.

## 0.4.0 — 2026-11-26
- New `testing` skill: test types per kind of change (unit, render with fake clients for every UI state, route, contract, integration, Playwright e2e) and a missing-cases checklist. Wired into backend, frontend and reviewer agents.
- `install.sh`: installs everything by default without EnergySage plugins; music separately with `--music`; `--all` removed.
- Agents no longer reference EnergySage skills.

## 0.3.1 — 2026-11-26
- `install.sh` now always runs `plugin update`, so re-running it really updates installed plugins.

## 0.3.0 — 2026-11-26
- Renamed marketplace to `skillet`; installs from GitHub `zoran-pecic/skillet`.
- `install.sh`: installs and updates (re-run any time), `--all`, `--local`.
- `PLUGINS.md`: every external plugin and marketplace with its source.
- `fakes-and-fast-tests`: full FE + BE wiring reference (`references/wiring.md`) from spisara.

## 0.2.0 — 2026-11-26
- Agents `planner` (Opus) and `reviewer` (Opus, bugs + security + plan).
- Model split in the `flow` skill.
- `intent` skill: one file per idea with `Status:` backlog and "what's next".

## 0.1.0 — 2026-11-26
- Skills `flow`, `intent`, `agent-pipeline`, `fakes-and-fast-tests`.
- Agents `backend`, `frontend`, `verifier`.
- Guard hook (secrets, `rm -rf ~`, push to main).
- Templates: user CLAUDE.md, repo CLAUDE.md, REVIEW.md, project settings.
