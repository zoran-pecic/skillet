---
name: testing
description: Which tests to write for what you are testing, and how to find the cases nobody covered — unit tests for logic, render tests with fake clients for UI components (every state and response), route tests on fakes, contract tests, integration tests on the real database, Playwright end-to-end tests for main flows. Use whenever writing, reviewing or planning tests, fixing a bug, adding a component, endpoint, client or business rule, or when asked "is this tested enough?".
---

# Testing: right test for the thing, then hunt the missing cases

## 0. Strategy: outside-in to decide, bottom-heavy to write

Neither pure top-down nor pure bottom-up:

- **Outside-in for *what* to test.** Start from the intent's outcome and the plan's behaviours ("an admin invites a
  lawyer by email; an unknown email gets a clear error"). Each behaviour is a row in the plan's **Test map**. Write the
  outermost test that proves it first and watch it fail (route test, or render test for UI; Playwright only for a top
  flow), then drive down: unit tests for the rules it needs, until it passes. This is the TDD double loop.
- **Bottom-heavy for *how many*.** Each case is tested **once, at the lowest layer that can catch it**. Most tests end
  up as unit and render/route tests on fakes (ms); a few integration tests for what only the DB does; very few
  end-to-end tests for the flows that hurt most if broken.

Pure bottom-up tests every function and still misses whether the feature works. Pure top-down puts edge cases into
slow, flaky end-to-end tests. Outside-in + bottom-heavy avoids both.

### The Test map (in every plan)

| Behaviour (from intent/spec) | Layer | Test |
|---|---|---|
| Admin invites lawyer → 201, one mail sent | route on fakes | `test_invite_sends_one_mail` |
| Unknown/invalid email → 422 with field error | route on fakes | `test_invite_rejects_invalid_email` |
| Email rules (case, whitespace, duplicates) | unit | `test_normalize_email[...]` table |
| Other office's lawyer → 404 | route on fakes | `test_invite_other_office_404` |
| Invite form: loading, success, 422 under field, 500 banner, double-click sends once | render with fakes | `InviteForm.test.ts` |
| Unique email per office in the DB | integration (`db`) | contract test `test_create_duplicate_email` |
| Admin invites, lawyer accepts and signs in | Playwright (top flow) | `invite.spec.ts` |

Every behaviour has exactly one row. The reviewer checks the diff against this map.

## Not over-testing, not under-testing

**Under-tested when:**
- a behaviour or acceptance criterion in the intent/plan has no row in the Test map;
- a branch, error response or role has no test (missing-cases checklist below);
- deleting or flipping a line of logic (`>` → `>=`, removing a permission check) breaks no test. Try this on the risky lines;
- a bug reached production. Add a test at the lowest layer that reproduces it, then fix.

**Over-tested when:**
- the same case is tested at several layers. Validation edge cases belong in unit tests, one route test proves the
  mapping to 422, and Playwright only covers the happy path;
- tests break on a refactor that changed no behaviour. They test internals, private methods or mock call order. Test the public surface instead;
- tests cover the framework or library (Pydantic validating a type, Vue rendering a prop) or trivial getters and pass-throughs;
- there are snapshot tests of whole pages or big JSON blobs. Assert the few things that matter;
- an end-to-end test exists for an edge case, or a test needs `sleep`/retries to pass;
- you're writing a test only to raise a coverage number. Coverage is a hint for finding gaps, never a target.

**Rule of thumb per feature:**
- one route test per status code the endpoint can return;
- one render test per UI state;
- one unit test table per rule;
- contract tests per client method;
- integration tests only for database behaviour;
- at most one Playwright spec per top user flow.

## 1. Pick the test types by what changed

| You changed | Write | Where / how |
|---|---|---|
| Business rule, calculation, parser, validation, date math, status transition | **Unit** (always) | pure function, table-driven, no clients, no clock (pass `now`) |
| UI component / page | **Unit** for its logic (`utils/<domain>/`) **+ render test with fake clients** | mount with `mountWith(Component, { services: testServices() })`; assert what is rendered |
| Composable (state + calls) | **Unit with fake clients** | call it with memory services; assert state over time (loading → data / error) |
| API endpoint | **Route test on fakes** (`build_harness(memory_clients(...))`) | status, body shape, permissions, error mapping, side effects on fakes |
| Client (real + fake) | **Contract test** | one suite run against memory always and SQL/HTTP when available |
| DB-only behaviour: query filters, unique indexes, locks, migrations, transactions | **Integration** on real Postgres (`db` marker) | one database per xdist worker |
| A main user flow across web + API | **End-to-end (Playwright)** | against the compose stack; one spec per flow; on demand / weekly in CI |
| Visual change | Playwright **screenshot** compared with the mock | iterate until it matches |
| Bug fix | **Failing test first** at the cheapest layer that reproduces it | commit it, then fix without editing it |

Most tests are unit and render/route tests on fakes (milliseconds). Integration only for what the DB does.
End-to-end only for the few flows that would hurt most if broken (sign in, the core create/edit flow, payment/export).

## 2. Render tests for UI components — cover every state

For each component, set the fake client up per case and assert what the user sees:

- **Loading:** skeleton/spinner shown, actions disabled.
- **Success:** the data renders, with formatting (money, dates, locale) as shown.
- **Empty:** the empty state, not a blank table.
- **Error:** each error the client can throw (not found, forbidden, validation 422 with field errors, conflict 409, server 500, network/timeout) → the right message, the form keeps its input, retry works.
- **Permissions/roles:** what each role sees and can't see (buttons hidden or disabled).
- **Interaction:** clicks, submit, keyboard, the calls the fake received (`fake.calls` / state after) and what re-renders.
- **Edge data:** very long text, unicode/Cyrillic and Latin (š, ć, đ, ж), zero/negative/huge numbers, many rows (pagination), missing optional fields, null dates.
- **Accessibility basics:** labels on inputs, buttons have names, focus after a modal opens/closes.

Make fake clients configurable per test: seed data, latency 0, and a way to make a method throw a given error.

## 3. Hunt the missing cases (do this before saying done)

Write a short "Cases" list in the test file or the PR, then check each one is covered or say why it's skipped:

- **Inputs:** empty, whitespace, max length + 1, wrong type, duplicate, invalid UUID, past/future date, timezone and DST edge, leap day, month end.
- **Responses:** every status the endpoint/client can return, including the ones "that never happen"; slow response; response arriving after the component unmounted; two quick submits (double click).
- **State:** first use (no data), one item, many items, after delete/deactivate (soft-deleted rows hidden), stale data after another user changed it.
- **Security:** unauthenticated → 401, other tenant/company's id → 404, wrong role → 403/hidden, expired session mid-action.
- **Money and numbers:** rounding, minor units, currency, totals of many lines, zero, discounts over 100%.
- **Side effects:** mail/notification sent once, and not sent when the request failed or rolled back.

If you think of a case the code doesn't handle, say so as a finding — don't silently write a test that encodes the bug.

## 4. Rules

- Test behaviour through the public surface (rendered output, HTTP response, client methods), not private internals.
- One reason to fail per test; names say the behaviour: `test_other_company_quote_returns_404`.
- Never weaken or delete a failing test to get green; fix the code or ask.
- Keep the fast loop fast: API `-m "not db"` and web unit < 15 s. Real DB and Playwright run in parallel.
- Run the repo's full gate before done and paste the output.

See `workflow:fakes-and-fast-tests` for how fakes and the test harness are wired.
