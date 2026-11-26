# zp-plugins — my Claude Code workflow

One place for how I build software with Claude, installable on any machine.
Based on Anthropic's *AI-Native SDLC Playbook*, cut down for a solo developer.

## The flow

```
idea ─▶ intent.md ─▶ spec ─▶ plan ─▶ build ─▶ verify ─▶ review ─▶ PR ─▶ deploy ─▶ maintain ─┐
          ▲ gate      ▲ gate   ▲ gate   (auto, ≤3 worktrees)          ▲ I merge           │
          └───────────────────────── failure becomes a new intent ◀──────────────────────┘
```

Every stage commits one file the next stage reads. I decide at the gates; Claude does the rest.
Full table: [`plugins/workflow/skills/flow/SKILL.md`](plugins/workflow/skills/flow/SKILL.md).

## What's inside (`workflow` plugin)

| Piece | What it does |
|---|---|
| skill `flow` | The end-to-end loop, stage sizing (tiny / bug / feature), rules for every stage |
| skill `intent` | One file per idea in `docs/intent/` with a `Status:` (draft → accepted → planned → in-progress → done); "what's next" picks the next accepted one |
| skill `agent-pipeline` | Opus plans → Sonnet tracks in worktrees (≤3) → integrate → verifier → one PR with deployer checklist |
| skill `fakes-and-fast-tests` | Client interfaces + fakes, composition root, pure functions, cheapest test layer |
| agent `planner` | Opus: intent → spec + plan with risks and tracks (run with Fable for hard design) |
| agent `backend` / `frontend` | Sonnet implementers that load ponytail + domain skills (no more general-purpose) |
| agent `verifier` | Sonnet, fresh-context check against the plan; reports READY / NOT READY |
| agent `reviewer` | Opus, fresh-context bugs + security + matches-plan review; SHIP / FIXES / BLOCK |
| hook `guard.py` | Blocks reading `.env`/secrets/keys, `rm -rf ~`, force/direct push to main |
| `templates/` | `user-CLAUDE.md`, repo `CLAUDE.md`, `REVIEW.md`, per-project `settings.json` |

## Models

Opus plans (Fable for hard design), Sonnet implements and verifies, Opus reviews in a fresh context.
The playbook doesn't prescribe models — this split is ours: strongest reasoning where mistakes are cheapest to fix (plan) and where they are caught (review), cheaper model where it just follows the plan.

## Install on a new machine

```bash
git clone https://github.com/zoran-pecic/claude-marketplace ~/Private/claude-marketplace
claude plugin marketplace add ~/Private/claude-marketplace     # or: claude plugin marketplace add zoran-pecic/claude-marketplace
claude plugin install workflow@zp-plugins
cp ~/Private/claude-marketplace/templates/user-CLAUDE.md ~/.claude/CLAUDE.md
```

Update everywhere: commit + push here, then `claude plugin marketplace update zp-plugins` on other machines
(bump `version` in `plugins/workflow/.claude-plugin/plugin.json` when you change the plugin).

## Apply to a repo (once per repo)

1. `cd <repo> && claude` — always start in the repo, not in `~/Private`.
2. `CLAUDE.md` at the root from `templates/CLAUDE.md`, under ~60 lines. Long reasoning goes to `docs/adr/`, linked.
3. `REVIEW.md` at the root from `templates/REVIEW.md`.
4. `.claude/settings.json` from `templates/project-settings.json` — only the plugins that repo needs.
5. `mkdir -p docs/intent` — intents live next to specs and plans.

## Improvements this encodes (and why)

| # | Habit | Why |
|---|---|---|
| 1 | Start Claude inside the repo | Repo CLAUDE.md, skills, settings and per-project memory only load there |
| 2 | Intent first, then freeze | Stops scope growing mid-build ("add this to the plan too") |
| 3 | Grill the plan before agents run | Risks, riskiest step, rejected options — rework is cheap in a doc, expensive in a diff |
| 4 | Named agents, not general-purpose | Domain skills load every time, not when remembered |
| 5 | Guard hook | Skills are advice; hooks always run |
| 6 | Short CLAUDE.md + "things Claude gets wrong" | Fewer wasted tokens; mistakes don't repeat |
| 7 | Plugins enabled per project | Fewer irrelevant skills in context, fewer wrong triggers |
| 8 | Local review before PR (`/code-review` + `REVIEW.md`) | Catches bugs without spending Actions minutes |
| 9 | ≤3 parallel tracks + live status | Parallelism only as fast as I can review |
| 10 | `/clear` between unrelated tasks; Sonnet for executing plans | Context and cost |

Not adopted (enterprise-only): managed settings, eval suites in CI, OpenTelemetry, alert bands, Claude Tag.

## Measuring whether it works

Check every month or so, straight from git and GitHub:
- Time from intent commit to merged PR.
- PRs merged from the first implementation pass vs. needing rework.
- Lines added to "Things Claude gets wrong" (should slow down over time).
- Review findings per PR that cite CLAUDE.md/REVIEW.md rules (should fall).
