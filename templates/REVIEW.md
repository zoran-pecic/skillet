# Review instructions (copy to the repo root)

## Passes
Run three passes and tag each finding with its pass:
- **Bugs:** logic errors, broken edge cases, regressions, missing error handling that loses data.
- **Security:** auth/permission gaps (tenant isolation, role checks), injection, secrets or PII in logs/responses.
- **Plan:** the diff matches `docs/superpowers/plans/<this change>.md` and its intent; nothing promised is missing, nothing unasked was added.

## Important vs nit
Important = breaks behaviour, leaks data, breaks a convention in CLAUDE.md, or makes tests slow (real DB where a fake would do).
Everything else (naming, style) is a nit. Report at most 5 nits; count the rest.

## Do not report
Generated files, lockfiles, formatting that the formatter/linter already enforces.

## Feedback loop
If the same finding appears a second time across PRs, propose one line for CLAUDE.md "Things Claude gets wrong".
