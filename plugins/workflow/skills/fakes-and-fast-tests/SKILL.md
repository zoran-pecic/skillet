---
name: fakes-and-fast-tests
description: The user's architecture and testing rule for FE and BE — integrations behind per-domain client interfaces with real and in-memory implementations, injected as parameters, chosen only in the composition root; pure typed functions for logic; fast unit/API tests on fakes. Use when adding an endpoint, business rule, integration (DB, mail, files, HTTP, clock), service/composable, or any test, or when tests are slow.
---

# Clients, fakes and fast tests

Unit and API tests must be fast. Nothing reaches for a global: every integration is a client passed in.

## Shape
- **Per-domain client interface** (e.g. `UsersClient`: get/list/create/update/deactivate) — Python `Protocol` on the BE, TS interface on the FE.
- **Two implementations:** real (DB/HTTP) and in-memory fake. Same signature, same errors for the same bad input.
- **Composition root is the only place that picks one:** BE `create_app(settings, db, mailer, files, …)` in `main.py`; FE `plugins/services.ts` (Nuxt). Swapping one class should be enough to split a domain into its own service.
- **Signatures:** business params first, clients last, fully typed:
  `async def set_status(quote_id: UUID, body: StatusIn, tenant: Tenant, db: Database, mailer: Mailer) -> QuoteOut`
- **Handlers only: load → call a pure function → write.** Any decision from plain values goes in a pure typed function with no client.
- Outbound side effects (mail, SMS, webhooks, deletes of blobs) run after the DB commit, never before.

## Adding an integration (one change)
1. Interface/Protocol in its own module, only what the app needs.
2. Real implementation, built from settings.
3. Fake, recording calls so tests can assert on them.
4. Composition-root parameter (default → real).
5. Dependency accessor for handlers (BE) / injected service (FE).
6. Test harness parameter defaulting to the fake.

## Pick the cheapest test layer that can fail
| Layer | For | Speed |
|---|---|---|
| Pure function | rules, calculations, transitions, parsers | µs |
| App on fakes | wiring, auth checks, request/response shape, error mapping | ms |
| Real database | only behaviour that lives in the DB: filters, unique indexes, locks, migrations, transactions | slow, run in parallel |

Never fake the DB to test something only the DB does. Say which tests need the real DB and offer a fast loop (`pytest -m "not db"`, `vitest related`). E2E runs weekly / on demand, not on every PR.
