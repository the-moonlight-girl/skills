# Feature Envy

Couplers · <https://refactoring.guru/smells/feature-envy>

## What it is

A method that is more interested in another object's data than in its own: it calls that object's
getters repeatedly and computes with the results, instead of asking the object for the answer.

## Symptoms

- The method body reads mainly `other.a`, `other.b`, `other.c`.
- Getter chains feed a calculation, and the calculation belongs to the data's owner.
- A helper function lives in a service module but only ever operates on one type.
- Two objects are passed in, and one is used solely as a data bag.
- Moving the method to the other type would remove imports and parameters from the current file.

## Why it hurts

- The data owner's invariants are enforced nowhere: consumers combine fields in ways the owner never
  validated.
- The same computation is re-implemented next to each consumer (see
  [Duplicate Code](../dispensables/duplicate-code.md)).
- Changes to the data layout break every consumer — the owner cannot evolve.

## Fixes

| Move | When it applies |
| --- | --- |
| **Move Method** | The method uses only the other object's data. |
| **Extract Method, then Move** | Part of the method is envious; split off that part first. |
| **Move Field** | The field is used mainly by the other type. |
| **Tell, don't ask** | Replace getter-plus-decision with one operation on the owner. |

## Example

```pseudo
class InvoiceService:
    function total(invoice):
        sum = 0
        for line in invoice.lines:
            sum += line.unitPrice * line.quantity * (1 - line.discountRate)
        return sum + invoice.shippingCost

```

```pseudo
class Invoice:
    lines; shippingCost
    function total():
        sum = 0
        for line in lines: sum += line.subtotal()
        return sum + shippingCost

class Line:
    unitPrice; quantity; discountRate
    function subtotal(): return unitPrice * quantity * (1 - discountRate)
```

## Guardrails

- **Orchestration is not envy.** A use-case or handler that touches many objects to coordinate them
  (load, validate, save, notify) is doing its job; envy is when *one* object dominates the body.
- Watch for the trap of moving behaviour that needs a repository or clock: that would drag
  infrastructure into the domain type ([Divergent Change](../change-preventers/divergent-change.md)).
  Pass the result in, or keep it in the use case.
- A method that reads another object because it *translates* between two models legitimately lives
  outside — it belongs to neither.
- Prefer "tell, don't ask": if the consumer only reads a field to branch on it, give the owner the
  branch.

## Related

- [Data Class](../dispensables/data-class.md) — the owner side: data without the behaviour.
- [Message Chains](message-chains.md) — the navigation form of reaching into another object.
- [Inappropriate Intimacy](inappropriate-intimacy.md) — when both sides do it.