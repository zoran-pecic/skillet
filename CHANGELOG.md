# Changelog

Versions follow `plugins/workflow/.claude-plugin/plugin.json` and git tags (`v0.3.0`).
Patch = wording/fixes, minor = new skill/agent/hook or changed behaviour, major = breaking change to the flow or file layout.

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
