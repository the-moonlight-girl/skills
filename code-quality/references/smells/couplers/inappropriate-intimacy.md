# Inappropriate Intimacy

Couplers · <https://refactoring.guru/smells/inappropriate-intimacy>

## What it is

Two units that know too much about each other's internals: they reach into private details, hold
bidirectional references, or one digs into the other's data structures.

## Symptoms

- Class A calls B's getters to mutate what B owns, or sets B's fields directly.
- Bidirectional references: `order.customer` and `customer.orders`.
- A subclass poking at protected fields of the base instead of calling its methods.
- One module importing internal packages/files of another module.
- A test must construct half the system to instantiate one unit.
- Comments like "must be updated together with X" — coupling written down instead of removed.

## Why it hurts

- Changes propagate in pairs, always; neither side can be understood alone.
- Invariants are split between two owners, so neither can guarantee them.
- Units cannot be tested or reused in isolation; mocks leak into production code.
- Bidirectional references invite inconsistent state and infinite traversal.

## Fixes

| Move | When it applies |
| --- | --- |
| **Move Method / Move Field** | The member belongs to the unit that owns the data it touches. |
| **Extract Class** | The shared knowledge is a concept with no home yet. |
| **Change Bidirectional Association to Unidirectional** | One direction is derived; drop it. |
| **Replace Inheritance with Delegation** | The subtype reaches into the base because it inherited the wrong axis. |
| **Hide behind a narrow interface** | Callers only need a couple of operations. |

## Example

```pseudo
class Order:
    customer; customerOrders      // bidirectional
    function total(): sum(customer.discounts[j] for j in customer.activeDiscounts)
```

```pseudo
class Order:
    customerId
    function total(discount: Discount) { ... }

class Customer:
    function discountFor(order): ...     // owns its own rules; Order never reads its internals
```

## Guardrails

- Some intimacy is structural: parent/child, entity/repository, aggregate/its members. The question is
  whether an explicit boundary *explains* it. Parent/child with a documented contract is fine;
  parent/child where each edits the other's fields is not.
- Bidirectional navigation in an ORM model is often unavoidable — keep the write path in one direction
  and let the other be read-only.
- Do not "fix" intimacy with a getter wrapper: exposing the internals through a method keeps the
  coupling and hides it.
- Reducing coupling can cost cohesion; if the two units genuinely change together for one reason, they
  may belong in one module ([Divergent Change](../change-preventers/divergent-change.md) is the
  counterweight).

## Related

- [Feature Envy](feature-envy.md) — one-sided intimacy.
- [Message Chains](message-chains.md) — reaching through several objects at once.
- [Refused Bequest](../object-orientation-abusers/refused-bequest.md) — inheritance that forces the
  intimacy.