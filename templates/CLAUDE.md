# <project> (copy to repo root; keep under ~60 lines — details go in docs/, linked)

One sentence: what this is and who uses it.

## Run
- Dev: `<command>` → http://localhost:<port>
- Local stack: `<docker compose up -d …>`

## Verify (run all before saying done; paste output)
- API: `<lint>` · `<format check>` · `<types>` · `<tests>` (fast loop: `<pytest -m "not db">`)
- Web: `<format>` · `<lint>` · `<typecheck>` · `<test>`
- E2E (on demand): `<playwright command>`
- End to end: the `verify` skill in `.claude/skills/verify/`

## Conventions
- <the 5–10 rules that matter; link docs/adr/ for the reasoning>

## Where things are
- Terms `GLOSSARY.md` (use these words in code and docs) · decisions `docs/adr/` · threat model `docs/SECURITY.md`
- Intents `docs/intent/` · specs `docs/superpowers/specs/` · plans `docs/superpowers/plans/`

## Things Claude gets wrong
- <add one line each time the same mistake happens twice>
