# Scheduled tasks worth having (create with `/schedule` or at claude.ai/code/routines)

Start with **one**. Add the next when you've merged its PR two weeks in a row; delete one whose PRs you keep closing.
Each run counts toward the plan's usage, and each PR costs you a review. They push to `claude/…` branches and never merge.
A scheduled task only knows what is in the repo or enabled on your claude.ai account.

## 1. Slow and flaky tests (weekly)
> Goal: the tests are reliable, and the fast loop stays under 15 s for the API and for the web. Use the CI history as the source of truth, not a few
> local runs. Fix causes, never skip, delete or loosen a test. Prove it with 20 green runs of what you fixed and
> before/after times. One PR with at most 300 changed lines. Nothing to fix: no PR, one line.

## 2. Dead code and shortcuts (every two weeks)
> Goal: less code, same behaviour. Remove code nothing uses, and resolve `shortcut:` comments whose limit has been
> reached. Show for each removal how you know it's unused. The full gate stays green. One PR with at most 300 changed
> lines, safest first.

## 3. Docs that no longer match (monthly)
> Goal: CLAUDE.md, README, GLOSSARY.md and docs/SECURITY.md are true and short. Check each command and claim against
> the code. Remove rules Claude follows anyway. One PR; list what you removed and why.
