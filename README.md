# 🍳 skillet

The pan I cook my Claude Code skills in. One repo with my workflow (skills, agents, hooks, templates) and the list of
every outside plugin I use, installable and updatable on any machine with one command.

Based on Anthropic's *AI-Native SDLC Playbook*, cut down for a solo developer.

---

## Install on a new machine

Needs: Claude Code, `git`, and `gh auth login` for pushing (the repo is public).

```bash
git clone https://github.com/zoran-pecic/skillet ~/Private/skillet
~/Private/skillet/install.sh          # skillet + every plugin I use for development (no EnergySage)
~/Private/skillet/install.sh --music  # separately: the music skills (bitwize-music)
```

It does four things:
1. Adds the marketplaces: `zoran-pecic/skillet` from GitHub plus the outside ones in [PLUGINS.md](PLUGINS.md).
2. Installs the `workflow` plugin and the outside plugins.
3. Copies `templates/user-CLAUDE.md` to `~/.claude/CLAUDE.md`, but only if that file doesn't exist yet.
4. Prints anything that failed.

Restart Claude Code afterwards.

## Update (any machine)

```bash
cd ~/Private/skillet && git pull && ./install.sh
```

`install.sh` is safe to re-run. It refreshes every marketplace and updates installed plugins to the newest version.
Only the plugin itself: `claude plugin marketplace update skillet && claude plugin update workflow@skillet`.

## Versions

- The version lives in `plugins/workflow/.claude-plugin/plugin.json`. **Bump it on every change.** Claude Code only
  updates a plugin when its version changes.
- Every release gets a git tag (`v0.3.0`) and a line in [CHANGELOG.md](CHANGELOG.md).
- Patch: wording or fixes. Minor: a new skill, agent or hook, or changed behaviour. Major: a breaking change to the flow or file layout.

Release steps:

```bash
# edit skills/agents/hooks, then:
# bump "version" in the plugin's .claude-plugin/plugin.json and add a CHANGELOG entry
./scripts/check.sh                       # must end with READY
# commit on a branch, open a PR, merge it, then on main:
git tag -a v0.7.0 -m "v0.7.0" && git push origin v0.7.0
```

To try changes before pushing, run `./install.sh --local`. It points the `skillet` marketplace at this checkout.
Run `./install.sh` again to switch back to GitHub.

---

## The flow

```
idea ─▶ intent ─▶ spec ─▶ plan ─▶ build ─▶ verify ─▶ review ─▶ PR ─▶ deploy ─▶ maintain ─┐
         ▲ gate    ▲ gate  ▲ gate  (auto, ≤3 worktrees)            ▲ I merge             │
         └──────────────────────── a failure becomes a new intent ◀─────────────────────┘
```

Every stage commits one file the next stage reads. I decide at the gates; Claude does the rest.

| Stage | File | Who |
|---|---|---|
| Intent | `docs/intent/<date>-<slug>.md` (one per idea, `Status:` line) | `intent` skill, then **`/grill-me`** |
| Spec + plan | specs, plans, **`GLOSSARY.md`, `docs/adr/`** | **`/grill-with-docs`** with you, then `planner` agent (Opus; Fable for hard design) |
| Build | branch / worktree | `backend`, `frontend` agents (Sonnet) |
| Verify | gate output | `verifier` agent (Sonnet) |
| Review | findings fixed | `reviewer` agent (Opus, fresh context): bugs, security, plan, tests, **ponytail**, **docs** |
| PR | PR with deployer checklist | `/commit-push-pr` |

**Required throughout:** ponytail in every stage; grilling before anything gets built; docs (glossary, ADRs, intents) committed in the repo with the change. `install.sh` ends by checking that these skills are installed.

Small work skips stages. A typo goes straight to build and PR. A bug starts with a failing test. A small feature needs
only two approvals: the intent and the merge.

## How to use it day to day

Always start Claude **inside the repo** (`cd okno-lab && claude`), so the repo's CLAUDE.md, skills and settings load.

| You say | What happens |
|---|---|
| "I want X, and also Y" | Two draft intents in `docs/intent/`; you accept them |
| "show the backlog" | Table of intents with status and priority |
| "what do you need from me?" / "je l gotovo?" | One numbered list of everything waiting on you, with suggestions; answer "1 yes 2b" |
| `/grill-me` | Numbered questions with recommended answers, round by round, until the intent has no open questions |
| `/grill-with-docs` | The same grilling for the spec; writes `GLOSSARY.md` terms and `docs/adr/` decisions as they settle |
| "implement the next intent" | planner → backend/frontend → verifier → reviewer → PR |
| "plan this with fable" | The planner runs on Fable 5.2 for a hard design |
| "add Z" while a build is running | Z is parked as a new draft intent, not added to the running plan |
| "add now" | Z is added to the running plan and the plan file is updated |

## What's inside

```
skillet/
├── .claude-plugin/marketplace.json     marketplace "skillet"
├── plugins/workflow/                   the plugin (versioned)
│   ├── skills/flow                     the end-to-end loop, sizing, model split, rules
│   ├── skills/intent                   one file per idea, Status backlog, "what's next"
│   ├── skills/decisions               everything waiting on you, in one list
│   ├── skills/agent-pipeline           Opus plans → Sonnet tracks in worktrees → one PR
│   ├── skills/testing                  which tests for what: unit, render with fakes, route, contract,
│   │                                   integration, Playwright e2e + missing-cases checklist
│   ├── skills/fakes-and-fast-tests     client interfaces + fakes on FE and BE, fast tests
│   │   └── references/wiring.md        copy-paste FastAPI + Nuxt wiring (from spisara)
│   ├── agents/planner.md               Opus: intent → spec + plan with risks and tracks
│   ├── agents/backend.md, frontend.md  Sonnet: build one plan track, load domain skills
│   ├── agents/verifier.md              Sonnet: run gate + app, READY / NOT READY
│   ├── agents/reviewer.md              Opus: bugs + security + matches plan, SHIP / BLOCK
│   └── hooks/guard.py                  blocks secrets, rm -rf ~, push to main
├── templates/
│   ├── user-CLAUDE.md                  → ~/.claude/CLAUDE.md
│   ├── CLAUDE.md                       → repo root (keep under ~60 lines)
│   ├── REVIEW.md                       → repo root
│   ├── verify-SKILL.md                 → <repo>/.claude/skills/verify/SKILL.md
│   ├── SECURITY.md                     → <repo>/docs/SECURITY.md (one-page threat model)
│   ├── routines.md                     prompts for scheduled tasks
│   └── project-settings.json           → <repo>/.claude/settings.json (plugins per project)
├── PLUGINS.md                          every outside plugin + source URL
├── install.sh                          install / update everything
└── CHANGELOG.md
```

## Set up a repo for the flow (once per repo)

```bash
cd <repo>
cp ~/Private/skillet/templates/CLAUDE.md CLAUDE.md          # fill it in, keep it short
cp ~/Private/skillet/templates/REVIEW.md REVIEW.md
mkdir -p .claude/skills/verify docs/intent docs/adr          # GLOSSARY.md gets created by /grill-with-docs
cp ~/Private/skillet/templates/project-settings.json .claude/settings.json   # trim to what this repo needs
cp ~/Private/skillet/templates/verify-SKILL.md .claude/skills/verify/SKILL.md      # how to run and check this app
cp ~/Private/skillet/templates/SECURITY.md docs/SECURITY.md                        # what we protect, from whom
```

Or ask Claude to fill in both from the code, then correct them.

## Tests: the right kind for what changed

| Changed | Tests |
|---|---|
| Logic / rules | unit (pure functions, table-driven) |
| UI component | unit for its logic + **render test with fake clients**: loading, success, empty, every error response, roles, edge data |
| API endpoint | route test on fakes: status, body, permissions, side effects |
| Client | contract test against fake and real |
| DB behaviour | integration on real Postgres |
| Main user flow | Playwright end-to-end (+ screenshots for visual changes) |
| Bug | failing test first |

**Strategy: outside-in to decide, bottom-heavy to write.** Every plan has a **Test map** with one row per behaviour,
tested once at the lowest layer that can catch it. You start from the outermost failing test and drive down to unit
tests. That gives many fast tests on fakes, a few database tests, and one Playwright spec per top user flow.

- **Under-tested:** a behaviour, error or role with no test, or a logic line you can flip without any test failing.
- **Over-tested:** the same case at several layers, tests of internals or the framework, edge cases in e2e, or tests that only exist to raise coverage.

Before saying done, the missing-cases checklist runs: inputs, every response, state, security, money, side effects.
Any case nobody thought of gets reported. Details: [`skills/testing`](plugins/workflow/skills/testing/SKILL.md).

## Clients and fakes (the architecture rule)

Every data source and integration sits behind a per-domain client interface. Each interface has a real
implementation and an in-memory one. One composition root picks which:
- **API:** `create_app(settings, clients)` with a `Clients` dataclass.
- **Web:** `plugins/services.ts` picks `api` or `memory`.

Tests pass fakes, and contract tests prove that the fakes behave like the real implementation.
See [`references/wiring.md`](plugins/workflow/skills/fakes-and-fast-tests/references/wiring.md) for the full code.

## Improvements this encodes (and why)

| # | Habit | Why |
|---|---|---|
| 1 | Start Claude inside the repo | The repo's CLAUDE.md, skills, settings and memory only load there |
| 2 | Intent first, one file per idea, then freeze | Stops scope from growing mid-build; gives you a backlog to work through one item at a time |
| 3 | Question the plan before agents run | Risks, the riskiest step and rejected options are cheap to fix in a doc, expensive in a diff |
| 4 | Named agents with a model each | Domain skills always load; Opus where it matters, Sonnet where it just follows the plan |
| 5 | Guard hook | Skills are advice; hooks always run |
| 6 | Short CLAUDE.md + "Things Claude gets wrong" | Fewer wasted tokens; mistakes don't repeat |
| 7 | Plugins per project | Fewer unrelated skills in context, fewer wrong triggers |
| 8 | Review before the PR (`reviewer`, `REVIEW.md`) | Catches bugs and security issues without spending Actions minutes |
| 9 | At most 3 parallel tracks + live status | Parallel work only as fast as I can review it |
| 10 | `/clear` between unrelated tasks | Context and cost |
| 11 | One list of decisions, answered in one go | Agents mostly wait for me, not for each other |
| 12 | Every repo has a `verify` skill | Claude can prove a change works before I look at it |

Not adopted (enterprise only): managed settings, eval suites in CI, OpenTelemetry, alert bands, Claude Tag.

## Is it working? (check monthly, from git/GitHub)

- Time from intent commit to merged PR.
- Share of PRs merged after the first implementation pass.
- How fast lines get added to "Things Claude gets wrong" (should slow down).
- Reviewer findings per PR (should fall).

## Cloud, projects and phone

`install.sh` sets up **one computer**. Cloud sessions and project threads don't see it: no `~/.claude`, none of the
plugins installed there. To have the flow there too:

1. Open [claude.ai/customize/plugins](https://claude.ai/customize/plugins) in a browser and turn on `workflow` (and `offers`) from the `skillet`
   marketplace. New cloud threads load them.
2. Commit what a repo needs to the repo itself: `CLAUDE.md` and `.claude/skills/verify/` load in every thread.
3. Don't count on the guard hook in the cloud. Project threads skip hooks from a repo's `.claude/settings.json`, and the
   plugin's hook hasn't been tested there. Protect `main` on GitHub instead.

## Supplier offers

The `offers` plugin has one skill, `offer-translation`: send the German PDFs and ask for a translation. It lists the
files first (count, duplicates, gaps), then returns one Serbian PDF per offer: summary, what to check, full translation.

## Door and window drawings on claude.ai

The `drawings` plugin has one skill, `door-window-drawing` (Oknolab drawing style; SVG, plus a PNG
image rendered by `scripts/svg_to_png.py` when code can run). To use it in claude.ai chat:

```bash
mkdir -p dist && (cd plugins/drawings/skills && zip -qr ../../../dist/door-window-drawing.zip door-window-drawing)
```

Upload `dist/door-window-drawing.zip` at claude.ai → Customize → Skills → + → Upload a skill. Bump the version in
`plugins/drawings/.claude-plugin/plugin.json` on every change. For PNG output on claude.ai, turn on code execution
(Settings → Capabilities); without it the skill returns SVG only.
