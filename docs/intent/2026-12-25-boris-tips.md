# Intent: Adapt Boris Cherny's December tips to this workflow
Status: draft · Priority: P1 · Author: Zoran

## Problem
The flow is strong on planning, but the user is the bottleneck: up to four approvals per feature, asked one by one.
The setup also only works on a computer where `install.sh` ran, while recent work happens in the cloud and on the phone.

## Proposed outcome
- Questions and approvals come in one numbered list, answerable from the phone in one message.
- Small features need two approvals (intent, merge) instead of four.
- Every repo can prove a change works through its own `verify` skill; skillet has one itself.
- Supplier offers are translated the same way every time, starting with a check of which files arrived.

## Affected users and systems
`workflow` plugin, new `offers` plugin, templates, README.

## Constraints
The user keeps the merge. No customer data in this public repo.

## Out of scope
Dropping the gates for big features, automatic approval of PRs, Slack, `docs/PRODUCT.md` and `docs/DESIGN.md`.

## Open questions
None.

## Links
Source: https://x.com/bcherny/status/2135821781680509089 (read through published write-ups) · PR: –
