# Readability checklist

Ask: could a teammate who wasn't in the conversation understand and safely change this? Readability is never a `blocker`. Skip anything a formatter or linter enforces. Keep `nit`s to five; pick the ones with the most payoff.

## Names
- Names that don't say what a thing is or does (`data`, `info`, `handle`, `tmp`, `flag`, `doStuff`).
- Names that lie: `getX` that also writes, `isValid` that throws, `list` that's a map.
- Booleans phrased negatively (`notDisabled`) or positional boolean arguments (`save(true, false)`).
- Inconsistent terms for the same concept within the diff.

## Flow
- Deep nesting where early returns would flatten it.
- Functions doing several things at different levels of abstraction.
- Hidden state: values mutated far from where they're read; long-lived mutable variables.
- Magic numbers or strings without a named constant.
- Clever one-liners that need a second read.

## Comments
- Comments that restate the code: suggest deleting.
- Missing "why" comment where the code is non-obvious for a real reason (workaround, external constraint, ordering requirement).
- Commented-out code: delete it; git keeps history.
- TODOs without an owner or ticket.

## Tests as documentation
- Test names that don't describe the behaviour under test.
- Test setup so large the assertion is hard to find.

## PR hygiene
- Unrelated refactors or formatting mixed into a behaviour change: suggest splitting.
- PR description missing the "why" or how it was verified.
