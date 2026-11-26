---
name: fakes-and-fast-tests
description: The user's architecture and testing rule for FE and BE — every data source and integration behind a per-domain client interface with a real and an in-memory implementation, all clients built in one composition root and injected, pure typed functions for logic, contract tests that keep fakes honest, fast unit/API tests on fakes. Use when creating a new app or module, adding an endpoint, business rule, integration (DB, mail, files, PDF, HTTP, clock, rate limit), a frontend service/composable, or any test, or when tests are slow.
---

# Clients, fakes and fast tests

**One rule, both apps:** app logic (routes, composables, components) depends on a per-domain client *interface*,
never on a data source. Each interface has a real implementation and an in-memory one. The composition root is the
only place that picks which. Switching a data source (SQL → HTTP service, fake → API) is a one-line change there.

Full copy-paste code for both apps: [references/wiring.md](references/wiring.md). Read it when setting up a new app
or module. Reference implementation: spisara (`docs/architecture.md`).

## Backend (FastAPI) shape

```
app/core/            settings, db (Database protocol), orm Base, files, ratelimit, security — no domain code
app/modules/<domain>/
  models.py          ORM tables, private to the module (table names prefixed: users_user)
  schemas.py         Pydantic in/out types — the module's public shapes
  client.py          <Domain>Client Protocol + Sql<Domain>Client + InMemory<Domain>Client
  routes.py          endpoints, depend on the Protocol only
app/clients.py       @dataclass Clients (every client) + sql_clients(settings, db, …)
app/deps.py          Annotated aliases reading clients off app.state
app/main.py          create_app(settings, clients)   ← composition root
tests/conftest.py    memory_clients(**overrides) + build_harness(clients) — the one place tests wire the app
tests/contracts/     one suite per client, parametrized over memory and sql
```

## Frontend (Nuxt) shape

```
app/services/index.ts            Services interface + ServicesKey
app/services/<domain>/types.ts   domain types + <Domain>Client interface (same names as API schemas)
app/services/<domain>/http.ts    createHttp<Domain>Client(apiBase, fetchFn)
app/services/<domain>/memory.ts  createMemory<Domain>Client(seed, opts)
app/services/create.ts           createHttpServices / createMemoryServices
app/plugins/services.ts          composition root: runtimeConfig.public.dataSource 'api' | 'memory'
app/composables/useServices.ts   the only way components get clients
test/helpers/services.ts         testServices() + mountWith(component, { services })
```

## Rules

- Signatures: business params first, clients last, everything typed.
- Handlers/composables only **load → call a pure function → write**. Decisions from plain values live in pure typed
  functions (`utils/<domain>/` on the web, pure modules on the API) with no client, no clock (`now` is a parameter), no I/O.
- A module owns its tables; other modules call its client, never join its tables.
- Integrations (mail, files, PDF, HTTP, clock, rate limit) are clients too, with a fake that records calls.
- Outbound side effects (mail, SMS, webhooks, blob deletes) run after the DB commit.
- Config only via `Settings` (api) / `runtimeConfig` (web), each with a local default and an `.env.example` line.

## New domain checklist (in this order)

schemas → contract tests → in-memory client → SQL client + models + migration → routes + route tests on fakes →
web client (`types.ts` + `memory.ts` + `http.ts` + contract tests) → component tests on the memory client → e2e for the main flow.

## Pick the cheapest test layer that can fail

Which tests to write for each kind of change, render tests for UI states, and the missing-cases checklist: `workflow:testing`.

| Layer | For | Speed |
|---|---|---|
| Pure function | rules, calculations, transitions, parsers | µs |
| Routes on in-memory clients (`build_harness`) | wiring, auth/permissions, request/response shape, error mapping | ms |
| Client contract suite (memory + sql) | every client behaviour: not found, filters, idempotency | ms / s |
| Real database | only DB behaviour: constraints, locks, migrations | slow, one DB per xdist worker |
| E2E (Playwright) | main user flows | minutes — weekly / on demand |

Fast loop: `uv run pytest -m "not db"` and `npm test`, each well under 15 s. Never fake the DB to test what only the DB does.
