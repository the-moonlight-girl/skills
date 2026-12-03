# Switch Statements

Object-Orientation Abusers · <https://refactoring.guru/smells/switch-statements>

## What it is

A `switch` or a chain of `if/else` on a type code, repeated wherever the variants need handling,
instead of letting each variant carry its own behaviour.

## Symptoms

- The same switch on the same field appears in more than one function.
- Each place handles the same set of cases in a slightly different way, and one place is always
  missing the newest case.
- Adding a variant means editing every switch: a diff full of unrelated files.
- The branches are one-liners that call different methods with the same shape.
- A `default` branch that throws "unknown type", which means the compiler cannot help you.

## Why it hurts

- Adding a variant is an edit in N places, and nothing tells you when you missed one — the compiler
  only sees a missed *switch*, not the missing behaviour.
- The knowledge "what a variant does" is scattered, so no single file describes a variant fully.
- Each new case grows every switch, so the functions bloat (see
  [Long Method](../bloaters/long-method.md)).

## Fixes

| Move | When it applies |
| --- | --- |
| **Replace Conditional with Polymorphism** | The same set of cases is dispatched repeatedly. |
| **Replace Type Code with Subclasses** | The code is the only thing distinguishing variants. |
| **Replace Type Code with State/Strategy** | The variant changes at runtime, or must be injected. |
| **Replace Conditional with Visitor** | The variant set is stable but the operations keep growing — avoids editing every variant per operation. |
| **Extract Method** on each branch | Only one switch exists; it is long but not repeated. |

## Example

```pseudo
function area(shape):
    switch shape.kind:
        case CIRCLE:    return PI * shape.radius * shape.radius
        case RECT:      return shape.w * shape.h
        case TRIANGLE:  return 0.5 * shape.base * shape.height

function perimeter(shape):
    switch shape.kind: ...same cases...
```

```pseudo
interface Shape { function area(); function perimeter() }
class Circle    implements Shape { function area() ... ; function perimeter() ... }
class Rectangle implements Shape { ... }
class Triangle  implements Shape { ... }
```

## Guardrails

- **A single switch is fine.** The smell is repetition plus growth, not the keyword. A switch that
  appears once, at the boundary where an external code becomes a domain type, is the right design.
- Polymorphism is not free: it turns a data value into a type, which matters for persistence and
  serialisation. Keep the wire format a code; convert at the edge.
- Do not introduce an interface with one implementation "for later" — that is
  [Speculative Generality](../dispensables/speculative-generality.md).
- If the branches compute different *kinds* of result rather than dispatching behaviour, a lookup
  table or data mapping may be simpler than a hierarchy.

## Related

- [Refused Bequest](refused-bequest.md) — a hierarchy created for dispatching where subtypes reject
  most of the base.
- [Divergent Change](../change-preventers/divergent-change.md) — the same file edited for every new
  variant.