# Refused Bequest

Object-Orientation Abusers · <https://refactoring.guru/smells/refused-bequest>

## What it is

A subtype that inherits behaviour it does not want: it overrides methods to throw, to do nothing, or
to return a neutral value, and callers cannot rely on the parent's contract.

## Symptoms

- Overrides whose whole body is `throw new UnsupportedOperation`.
- Inherited methods that are never called on the subtype, or that the subtype's own code works around.
- The subtype uses only part of the parent's fields and methods.
- A hierarchy where siblings share a base only to reuse a few helper methods.
- The `is-a` claim only holds in a diagram; in code, the subtype is "a thing that happens to reuse
  code from" the parent.
- Callers guard with `if (x is SubType)` before using the inherited method.

## Why it hurts

- Substitutability breaks: code written against the base cannot accept every subtype, which defeats the
  point of the hierarchy.
- The parent accumulates flags and overrides to accommodate children — the base becomes a union of
  exceptions.
- Every caller must know the concrete type, so polymorphism buys nothing.

## Fixes

| Move | When it applies |
| --- | --- |
| **Replace Inheritance with Delegation** | The subtype wants the parent's behaviour, not its identity. |
| **Extract Superclass** | Siblings genuinely share a contract, but the current base mixes in too much. |
| **Push Down Method / Push Down Field** | The member is only used by one subtype. |
| **Replace Subclass with Delegate** | The variation is a role the object plays, not a kind of object. |
| **Extract Interface** | Callers need only the shared subset; inherit nothing. |

## Example

```pseudo
class Bird { function fly() { ... } function layEggs() { ... } }
class Penguin extends Bird { function fly() { throw Unsupported } }
```

```pseudo
class Bird { function layEggs() { ... } }
interface Flying { function fly() }
class Penguin extends Bird                   // no fly at all
class Sparrow extends Bird implements Flying
```

## Guardrails

- Refusing a *small* part of a large base is a design signal, not necessarily a redesign: extract the
  interface the callers actually use first, and see if the hierarchy still hurts.
- An empty override that narrows behaviour in a documented way (e.g. no-op cleanup) is acceptable if
  the base contract allows it. A throwing override never is.
- Prefer composition at the first sign of refusal; retrofitting is expensive because callers already
  depend on the base type.

## Related

- [Alternative Classes with Different Interfaces](alternative-classes-with-different-interfaces.md) —
  what you get when subtypes cannot be used interchangeably.
- [Speculative Generality](../dispensables/speculative-generality.md) — hierarchies built for variants
  that refuse the base.