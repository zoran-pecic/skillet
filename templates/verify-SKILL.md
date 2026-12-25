---
name: verify
description: Runs this app and checks a change end to end. Use before every commit that changes behaviour, before a PR, and when asked "does it work?".
---
<!-- Copy to <repo>/.claude/skills/verify/SKILL.md, fill in, delete this line. In the cloud it only works if the start commands do. -->

# Verify <project>

1. **Start:** `<docker compose up -d …>` · `<dev command>` → http://localhost:<port>. Ready when `<health URL>` answers 200.
2. **Sign in as:** test user from `<seed file>` (never real credentials).
3. **Main flow, always:** `<open … → create … → see it in the list>`.
4. **The change:** use it like a user would, then try to break it: empty input, double click, wrong role, reload in the middle.
5. **Gate:** `<lint · types · tests>`.

**Passes when** every step works, the browser console and server log have no new errors, and the gate is green.
**Evidence:** screenshot of the changed screen (or the response), last lines of the gate, and what was not checked.
