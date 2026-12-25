# skillet

Zoran's Claude Code marketplace: skills, agents, hooks and templates. The repo is **public**: no customer names,
addresses, prices or secrets in any file, example, commit or PR.

## Verify (before every commit)
- `./scripts/check.sh`, then the "try it" step in `.claude/skills/verify/SKILL.md` for a changed skill.

## Conventions
- A change under `plugins/<name>/` bumps that plugin's `version`; without it nobody gets the update. `workflow` changes also get a CHANGELOG entry.
- New skill: also update `marketplace.json` (new plugin), the README and, if the flow needs it, the `required` list in `install.sh`.
- Skills are short and in English, with Serbian trigger words in the `description` where Zoran would use them.
- Outside plugins are listed in `PLUGINS.md` and `install.sh`; keep both the same.
- Never push to main; Zoran merges the PR.

## Things Claude gets wrong
- Calling this repo private. It is public.
