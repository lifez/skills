# Correctness checklist

Find inputs or states where the code produces the wrong result. Every finding needs a concrete scenario.

## Against intent
- Requirements in the PR description or ticket that are missing or partial. Quote the line.
- Behaviour added that nobody asked for (scope creep), especially if it changes existing behaviour.
- Requirements that look implemented but the logic is wrong.
- Factual claims in the PR description: counts (methods, cases, tests), "no production change", "only X changed", listed files, verification results. Check each against the diff and code; a stale or false claim misleads every later reviewer. Usually `nit`, but `blocker` when the claim hides behaviour (e.g. "test only" with a production file in the diff).

## Logic
- Boundary values: empty, zero, one, max, negative, off-by-one in loops and slices.
- Null / undefined / missing keys / optional fields; parsed external data trusted without validation.
- Wrong operator or inverted condition; short-circuit hiding a side effect.
- Time: time zones, DST, date-only vs datetime, clock skew, business-day logic.
- Money and numbers: floating point for currency, rounding mode, integer overflow, unit mismatches.
- String handling: encoding, case, locale (including Thai text), trimming.

## State and side effects
- Partial failure: what state is left if step 3 of 5 throws? Is it retried, and is the retry idempotent?
- Transactions: writes that must be atomic but aren't; reads outside the transaction they depend on.
- Concurrency: shared mutable state, check-then-act races, missing locks, non-atomic counters.
- Caches: invalidated on every write path? Stale reads acceptable here?
- Ordering assumptions on async work, events, or queues.

## Errors
- Swallowed errors, empty catch, errors logged but execution continues with bad data.
- Error paths that return success codes or default values that look like real data.
- Resource cleanup on error (files, connections, locks, subscriptions).

## Contracts
- Changed function signature, API response, DB schema, event payload, or config key: are all consumers updated? Is it backward compatible during deploy (old and new versions running side by side)?
- Migrations: reversible? Safe on existing rows? Locks a large table?

## Tests
- Does a test exercise the changed behaviour and fail if it broke? A risky path without a test is `should-fix`.
- Tests asserting implementation details instead of observable behaviour.
- Tests that can't fail (no assertion, mocked-away subject).
