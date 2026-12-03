# Data Class

Dispensables · <https://refactoring.guru/smells/data-class>

## What it is

A type that only holds values and accessors while the behaviour that gives those values meaning lives
in other types, which read and write it from outside.

## Symptoms

- A domain type with fields, getters and setters, and no method that decides anything.
- Services full of `user.getA() + user.getB()` arithmetic — behaviour that belongs to the data.
- Validation of the type's own fields living in the caller, repeated at each entry point.
- Public mutable fields or setters that let any caller create an impossible state.
- An "anemic domain": entities are records, all rules live in services.

## Why it hurts

- Invariants are unenforceable: nothing stops a caller from setting an inconsistent combination.
- Rules drift between call sites (see [Duplicate Code](duplicate-code.md)).
- The type cannot be tested on its own, because its meaning is only expressed in its consumers.
- Every consumer must know the internal layout, which is [Inappropriate
  Intimacy](../couplers/inappropriate-intimacy.md) with extra steps.

## Fixes

| Move | When it applies |
| --- | --- |
| **Move Method** | The logic operating on the data already exists in a consumer. |
| **Encapsulate Field / Collection** | Direct reads and writes let callers break invariants. |
| **Remove Setting Method** | Mutation exists only to satisfy a framework or a test. |
| **Constructor enforces invariants** | Validation currently runs at every call site. |
| **Extract Method + Move** | A calculation appears inline in several consumers. |

## Example

```pseudo
class Order { items; status; }
class PricingService:
    function total(order):
        if order.status == CANCELLED: return 0
        sum = 0
        for i in order.items: sum += i.price * i.qty
        return sum
```

```pseudo
class Order:
    items; status
    function total():
        if status == CANCELLED: return 0
        return sum(i.price * i.qty for i in items)
    function cancel(): status = CANCELLED
```

## Guardrails

- **Data-only is correct at boundaries**: DTOs, request/response bodies, config structs, database rows,
  and serialisation types are supposed to be inert. Keep them that way and convert them into domain
  types at the edge.
- Do not move behaviour in just to satisfy symmetry; move the behaviour that *uses the type's
  invariants*.
- A record whose fields change together and whose only rule is "all present" may not need methods —
  judge by rules, not by method count.
- Watch for the reverse failure: a domain type that reaches into the database or HTTP layer is
  [Divergent Change](../change-preventers/divergent-change.md).

## Related

- [Primitive Obsession](../bloaters/primitive-obsession.md) — the same problem one level down.
- [Feature Envy](../couplers/feature-envy.md) — the consumer's view: the method wants to live here.