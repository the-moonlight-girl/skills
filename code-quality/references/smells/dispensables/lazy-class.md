# Lazy Class

Dispensables · <https://refactoring.guru/smells/lazy-class>

## What it is

A type that does so little it does not justify its own existence: it forwards calls, wraps a single
field, or holds one trivial method.

## Symptoms

- Most methods are one-line delegations to another object.
- The type has one field and no logic beyond get/set.
- An abstract base with exactly one implementation, adding no shared behaviour.
- A class created to satisfy a diagram, a naming convention, or a "layer" that has nothing to do.
- Removing it would delete references but change no behaviour.

## Why it hurts

- Every read and every change hops through a place that adds nothing.
- Navigation cost grows with the number of empty layers.
- The type becomes a place where unrelated things accumulate later (see
  [Large Class](../bloaters/large-class.md)).
- Tests and mocks multiply for indirection with no policy.

## Fixes

| Move | When it applies |
| --- | --- |
| **Inline Class** | Fold the type into its only user. |
| **Collapse Hierarchy** | The subclass adds nothing to the base. |
| **Inline Method** | The single method only returns another call. |
| **Merge with a neighbour** | Two small types always used together. |

## Example

```pseudo
class UserValidator { function validate(u) { return rules.check(u) } }
class UserRules     { function check(u) { ... } }
```

```pseudo
class UserRules { function check(u) { ... } }   // UserValidator deleted; callers use UserRules
```

## Guardrails

- **Indirection is sometimes the point.** An interface with one implementation can be a test seam, a
  boundary against a third-party API, or the place a second implementation will plug in *now*. Judge by
  whether the indirection earns its cost today, not by count alone.
- Do not inline a type that carries a contract: if it validates, translates, or enforces ordering, it
  has behaviour even when short.
- Removing a lazy class that appears in a public API is a breaking change; inline behind an alias
  first.
- Beware the opposite failure — merging unrelated types to reduce the count produces
  [Divergent Change](../change-preventers/divergent-change.md).

## Related

- [Middle Man](../couplers/middle-man.md) — the delegation view of the same problem.
- [Speculative Generality](speculative-generality.md) — why the empty layer was created.