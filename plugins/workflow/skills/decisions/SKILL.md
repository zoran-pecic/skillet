---
name: decisions
description: Collects everything that waits for the user (intents to accept, open questions, plan concerns, PRs to merge, manual steps) into one short numbered list they can answer in one message from the phone, then keeps the agents busy until the next round. Use when the user asks "what do you need from me", "what's waiting on me", "where are we", "je l gotovo", "šta čeka na mene", "dokle smo stigli", when they have a few minutes to answer, and before a long unattended run.
---

# Decisions: one sitting, everything answered

Agents don't wait for each other much. They wait for the user: accepting, answering, merging, trying it on a device.
So treat the user's attention as the scarce thing and batch work around it.

## 1. Collect
Look, don't recall:
- `grep -H "^Status:" docs/intent/*.md`: `draft` ones to accept; `## Open questions` in drafts and `in-progress` ones
- the **Concerns** list in specs and plans that are not accepted yet
- open PRs and their checks: ready to merge, or waiting for an answer
- anything only the user can do: secrets, device tests, logins, a purchase

Decide yourself whatever is easy to undo, and only report it. Ask only what is the user's to choose.

## 2. Ask once
First line: is it done or not. Then at most 7 numbered questions, the one that unblocks the most work first:

```
Done: login, invites. Running: export (tests). Waiting on you: 3

1. Merge PR 14 (invites)? Checks green, tried in the browser. → I suggest: yes
2. Export as (a) PDF or (b) Excel? → I suggest: a, offers go out as PDF
3. Accept the intent "expense prices"? It lets staff edit prices per project. → I suggest: yes

Answer like "1 yes 2b 3 no". "ok" = all suggestions, except merges.
```

- Every question has a suggestion and makes sense without opening a file. Write in the user's language.
- "ok" never covers merges, deploys, deletes or spending money. Those need their own yes.
- Nothing waiting: say so in one line.

## 3. Use the answers
- Write each answer where the next agent reads it (intent `Status:`, spec, ADR), then start everything it unblocked, at most 3 tracks in parallel.
- New questions while they run go on the next list. Interrupt only when nothing can continue or something is about to break.
- **Before a long run**, do a round first: ask everything the run could stop on, so it can finish without the user.
- **Hands-on tests** (a device, a printer, a customer's screen): collect all changes for the same device into one build and one checklist, not one test per change.
