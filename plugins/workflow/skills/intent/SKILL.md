---
name: intent
description: Capture a new idea, feature, bug or change request as docs/intent/<date>-<slug>.md before any spec, plan or code. Use when the user describes something new they want built or changed in a repo ("I want…", "add…", "can we have…"), and when new requests arrive while a plan is already being implemented.
---

# Intent first

Every change starts as one committed file the next stage can read. Nothing is planned or built from chat alone.

## Steps

1. Ask only what is missing for the five sections below (scope, users, constraints, what "done" looks like). Batch questions; don't interrogate.
2. Write `docs/intent/YYYY-MM-DD-<slug>.md`:

```markdown
# Intent: <title>
Author: <user>. Status: draft.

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
```

3. Show it to the user, apply corrections, commit it (`docs: intent <slug>`).
4. Only after the user accepts it: brainstorm the spec and write the plan (superpowers brainstorming / writing-plans), each committed next to the intent.

## Requests that arrive mid-build

If a plan is already being implemented, do not silently grow it. Append the new ask to a new or existing *draft* intent and tell the user: "parked in docs/intent/<file>; it goes in after the current plan merges — or say 'add now' to change the running plan". Only change the running plan when the user says so, and update the plan file in the same commit.
