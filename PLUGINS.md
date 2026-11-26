# Plugins and skills I use (outside this marketplace)

Install everything on a new machine with `./install.sh` (core + optional) or `./install.sh --all` (also work + extras).
Each line: `plugin@marketplace` — what it's for — source.

## Marketplaces

| Marketplace | Source | Add with |
|---|---|---|
| `claude-plugins-official` | https://github.com/anthropics/claude-plugins-official | built in (or `claude plugin marketplace add anthropics/claude-plugins-official`) |
| `anthropic-plugin-directory` | Anthropic plugin directory | built in |
| `ponytail` | https://github.com/DietrichGebert/ponytail | `claude plugin marketplace add DietrichGebert/ponytail` |
| `mattpocock` | https://github.com/mattpocock/skills | `claude plugin marketplace add mattpocock/skills` |
| `taste-skill` | https://github.com/Leonxlnx/taste-skill | `claude plugin marketplace add Leonxlnx/taste-skill` |
| `bitwize-music` | https://github.com/bitwize-music-studio/claude-ai-music-skills | `claude plugin marketplace add bitwize-music-studio/claude-ai-music-skills` |
| `es-claude-plugins` | https://github.com/EnergySage/claude-code-config (private, work account) | `claude plugin marketplace add EnergySage/claude-code-config` |

## Core — every machine, the workflow depends on them

| Plugin | Used for |
|---|---|
| `ponytail@ponytail` | smallest complete change; `ponytail-review`, `ponytail-debt`, `ponytail-audit` |
| `superpowers@claude-plugins-official` | brainstorming → specs, writing-plans, TDD, worktrees, verification |
| `mattpocock-skills@mattpocock` | `tdd`, `domain-modeling`, `pr`, `resolving-merge-conflicts` (spisara working agreement) |
| `commit-commands@claude-plugins-official` | `/commit`, `/commit-push-pr` |
| `code-review@claude-plugins-official` | `/code-review` before PRs |
| `pr-review-toolkit@claude-plugins-official` | test-coverage, silent-failure and type reviewers |
| `playwright@claude-plugins-official` | e2e and screenshot checks |
| `chrome-devtools-mcp@claude-plugins-official` | drive the app in Chrome to verify UI (okno-lab CLAUDE.md) |
| `frontend-design@claude-plugins-official` | UI redesigns |
| `taste-skill@taste-skill` | better-looking frontends (spisara, svorc) |
| `claude-md-management@claude-plugins-official` | keep CLAUDE.md short and current |
| `skill-creator@claude-plugins-official` | write and test new skills for this marketplace |
| `typescript-lsp@claude-plugins-official` | TS code intelligence (Nuxt apps) |
| `pyright-lsp@claude-plugins-official` | Python code intelligence (FastAPI apps) |
| `security-guidance@claude-plugins-official` | security hints while editing |

## Optional — install when the project needs it

| Plugin | Used for |
|---|---|
| `gopls-lsp@claude-plugins-official` | Go (qr-code-generator backend-go) |
| `feature-dev@claude-plugins-official` | code-explorer / code-architect agents |
| `code-simplifier@claude-plugins-official` | simplify after a big change |
| `sentry@claude-plugins-official` | production errors → intents |
| `figma@claude-plugins-official` | designs from/to Figma |
| `claude-code-setup@anthropic-plugin-directory` | automation recommendations for a repo |
| `playground@anthropic-plugin-directory` | interactive HTML playgrounds |
| `google-multi-account@anthropic-plugin-directory` | Gmail/Drive across accounts |

## Work only (EnergySage account) — enable per work repo, not globally

`be-energysage@es-claude-plugins`, `fe-energysage@es-claude-plugins`, `atlassian@claude-plugins-official`,
`slack@claude-plugins-official`, `linear@anthropic-plugin-directory`, `coderabbit@claude-plugins-official`,
`pydantic-ai@claude-plugins-official`, `oracle-ai-data-platform-workbench-databricks-migrator@claude-plugins-official`

## Hobby

`bitwize-music@bitwize-music` — Suno prompts, lyrics, mastering. Enable only in the music folder.

## Built into Claude Code (nothing to install)

`claude-in-chrome`, `run`, `claude-api`, `anthropic-skills:deep-research` / `pdf` / `docx` / `xlsx`, `/schedule`, `/loop`,
`/simplify`, `/fewer-permission-prompts`, `/security-review`.

Note: `mattpocock-skills` was installed twice (from `mattpocock` and `claude-plugins-official`); keep the `@mattpocock` one.
