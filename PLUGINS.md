# Plugins and skills I use (outside this marketplace)

`./install.sh` installs everything below except music; `./install.sh --music` installs only the music skills.
No EnergySage plugins here; those come with the work machine setup.

## Marketplaces

| Marketplace | Source | Add with |
|---|---|---|
| `skillet` | https://github.com/zoran-pecic/skillet | `claude plugin marketplace add zoran-pecic/skillet` |
| `claude-plugins-official` | https://github.com/anthropics/claude-plugins-official | built in (or `claude plugin marketplace add anthropics/claude-plugins-official`) |
| `anthropic-plugin-directory` | Anthropic plugin directory | built in |
| `ponytail` | https://github.com/DietrichGebert/ponytail | `claude plugin marketplace add DietrichGebert/ponytail` |
| `mattpocock` | https://github.com/mattpocock/skills | `claude plugin marketplace add mattpocock/skills` |
| `taste-skill` | https://github.com/Leonxlnx/taste-skill | `claude plugin marketplace add Leonxlnx/taste-skill` |
| `bitwize-music` (music only) | https://github.com/bitwize-music-studio/claude-ai-music-skills | `claude plugin marketplace add bitwize-music-studio/claude-ai-music-skills` |

## Workflow

| Plugin | Used for |
|---|---|
| `workflow@skillet` | this repo: flow, intents, agents, testing, fakes, guard hook |
| `ponytail@ponytail` | smallest complete change; `ponytail-review`, `ponytail-debt`, `ponytail-audit` — **required** |
| `superpowers@claude-plugins-official` | brainstorming → specs, writing-plans, TDD, worktrees, verification |
| `mattpocock-skills@mattpocock` | **`/grill-me`** (sharpen an intent), **`/grill-with-docs`** (sharpen a spec, writes `GLOSSARY.md` + `docs/adr/`), `grilling`, `domain-modeling`, `tdd`, `pr` — **required** (agents use its skills; the two grills run only when I ask) |

## Git, PRs, review

| Plugin | Used for |
|---|---|
| `commit-commands@claude-plugins-official` | `/commit`, `/commit-push-pr` |
| `code-review@claude-plugins-official` | `/code-review` before PRs |
| `pr-review-toolkit@claude-plugins-official` | test-coverage, silent-failure, type-design reviewers |
| `code-simplifier@claude-plugins-official` | simplify after a big change |
| `coderabbit@claude-plugins-official` | CodeRabbit review |
| `security-guidance@claude-plugins-official` | security hints while editing |

## Testing and browser

| Plugin | Used for |
|---|---|
| `playwright@claude-plugins-official` | e2e tests, screenshots, driving the app |
| `chrome-devtools-mcp@claude-plugins-official` | verify UI in Chrome, performance, console/network |

## Frontend and design

| Plugin | Used for |
|---|---|
| `frontend-design@claude-plugins-official` | UI redesigns |
| `taste-skill@taste-skill` | better-looking frontends |
| `figma@claude-plugins-official` | designs from/to Figma |
| `playground@anthropic-plugin-directory` | interactive HTML playgrounds |

## Code intelligence

`typescript-lsp`, `pyright-lsp`, `gopls-lsp` (all `@claude-plugins-official`): TS/Nuxt, Python/FastAPI, Go.

## Claude setup

| Plugin | Used for |
|---|---|
| `claude-md-management@claude-plugins-official` | keep CLAUDE.md short and current |
| `skill-creator@claude-plugins-official` | write and test new skills for skillet |
| `claude-code-setup@anthropic-plugin-directory` | automation recommendations for a repo |
| `feature-dev@claude-plugins-official` | code-explorer / code-architect agents |
| `pydantic-ai@claude-plugins-official` | building Pydantic AI agents |

## Services

`sentry`, `slack`, `atlassian` (`@claude-plugins-official`), `linear`, `google-multi-account` (`@anthropic-plugin-directory`).
They need a login the first time they're used.

## Music (`./install.sh --music`)

`bitwize-music@bitwize-music`: Suno prompts, lyrics, mastering. Enable it only in the music folder.

## Built into Claude Code (nothing to install)

`claude-in-chrome`, `run`, `claude-api`, `anthropic-skills:deep-research` / `pdf` / `docx` / `xlsx`, `/schedule`, `/loop`,
`/simplify`, `/fewer-permission-prompts`, `/security-review`.

## Left out on purpose

- `be-energysage`, `fe-energysage` (`es-claude-plugins`): work only.
- `oracle-ai-data-platform-workbench-databricks-migrator`: work only.
- `mattpocock-skills@claude-plugins-official`: a duplicate of `@mattpocock`.
