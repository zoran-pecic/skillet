---
name: intent
description: Capture ideas, features, bugs or change requests as one file each in docs/intent/, keep them as a backlog with a status, and pick the next one to implement. Use when the user describes something new they want built or changed ("I want…", "add…", "can we have…"), when new requests arrive while a plan is being implemented, and when the user asks "what's next", "show the backlog", or "implement the next intent".
---

# Intents: one file per idea, a backlog you implement one by one

Every change starts as one committed file the next stage can read. Nothing is planned or built from chat alone.

## Folder

```
docs/intent/
  2026-11-26-invite-lawyers.md      Status: accepted
  2026-11-27-expense-prices-api.md  Status: draft
  2026-11-20-soft-delete.md         Status: done
```

One idea per file — several ideas in one message become several files. Files never move; the `Status:` line is the state.

| Status | Meaning |
|---|---|
| `draft` | an idea written down; the user hasn't asked to build it yet |
| `accepted` | the user asked for it to be built; waiting its turn |
| `planned` | spec + plan written and linked |
| `in-progress` | being built (only one or a few at a time) |
| `done` | merged; PR link added |
| `dropped` | decided not to do it; one line why |

## Write an intent

1. Ask only what is missing for the sections below. Batch questions.
2. Write `docs/intent/YYYY-MM-DD-<slug>.md`:

```markdown
# Intent: <title>
Status: draft · Priority: P1|P2|P3 · Author: <user>

## Problem
What can't be done today, who it hurts.

## Proposed outcome
What better looks like, observable.

## Affected users and systems
Roles, apps (api/web), integrations.

## Constraints
Security, data, deploy, "must not change X".

## Out of scope
What we are deliberately not doing.

## Open questions
Anything unresolved.

## Links
Spec: – · Plan: – · PR: –
```

3. Asked to build it: set `Status: accepted`, commit (`docs: intent <slug>`) and go on to planning without waiting for approval. Only an idea for later: leave it `draft` and say so in one line.

## Backlog and "what's next"

- **Show backlog:** `grep -H "^Status:" docs/intent/*.md` → table of title, status, priority, date.
- **Next:** the `accepted` intent with the best priority, oldest first. Say which one and why, then hand it to planning (`workflow:planner`, or `workflow:agent-pipeline` if it's big).
- Update `Status:` and `## Links` as it moves: `planned` → `in-progress` → `done` (add the PR link), in the same commit as the work.
- Keep at most one or two intents `in-progress` at a time.

## Requests that arrive mid-build

Don't silently grow the running plan. Write each new ask as its own `accepted` intent and say: "parked in docs/intent/<file>; it goes after the current one — or say 'add now' to change the running plan". Only change the running plan when the user says so, and update the plan file in the same commit.
