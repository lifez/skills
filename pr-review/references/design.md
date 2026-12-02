# Design checklist

Judge whether the change sits in the right place with the right boundaries. Design findings are usually `should-fix` or `question`; a design issue is a `blocker` only when it breaks a contract or makes the next obvious change unsafe.

A documented repo convention always overrides this list.

## Placement and boundaries
- Does the logic live in the layer that owns it (domain vs transport vs persistence)? Business rules inside controllers, UI components, or SQL are a smell.
- Does the change reach across module boundaries into another module's internals?
- Validation and error handling concentrated at system boundaries, not repeated in every internal function.

## Shape
- Types that allow illegal states (a status string plus three optional fields that are only valid together). Prefer a union / enum / separate types.
- Primitive standing in for a domain concept (raw strings for IDs, money, currency, email).
- Same few parameters always travelling together: a type wanting to exist.
- The same `switch`/`if` cascade on the same type in several places.

## Size of the abstraction
- Speculative generality: options, hooks, base classes, or config added for needs nobody has. Delete until a second caller exists.
- Middle men and one-caller wrappers that only forward.
- Duplication of a non-trivial logic shape across files in the diff.

## Change cost
- Shotgun surgery: one logical change needed edits in many unrelated files — is there a missing module?
- Divergent change: one file edited for several unrelated reasons.
- New coupling: does this make an unrelated module harder to change or test?

## Consistency
- Does it follow the patterns already used in this codebase for the same problem? A second way of doing the same thing needs a reason.
- Public API or interface changes: named and shaped consistently with neighbours.
