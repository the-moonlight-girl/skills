# Duplicate Code

Dispensables · <https://refactoring.guru/smells/duplicate-code>

## What it is

The same logic expressed in more than one place, so a fix or a rule change has to be applied
everywhere it was copied.

## Symptoms

- Two blocks with the same structure and renamed variables.
- The same fix appears twice in the history, often one commit behind the other.
- Two files must change together for one feature (see
  [Shotgun Surgery](../change-preventers/shotgun-surgery.md)).
- Slight variations: one copy handles the empty case, the other does not — a bug the duplication
  created.
- The same constants, format strings or validation lists repeated across modules.
- Copy-paste from a sibling module, followed by local edits.

## Why it hurts

- Fixes land in one copy; the others keep the bug and nobody notices until divergence is expensive.
- Readers must diff two implementations to know the real behaviour.
- Variations multiply: each copy grows its own conditions until they are no longer the same logic.

## Fixes

| Move | When it applies |
| --- | --- |
| **Extract Method** | The duplicate is a block inside functions. |
| **Extract Class** | The duplicate is a set of operations over the same data. |
| **Pull Up Method / Field** | The duplicate lives in sibling subtypes. |
| **Form Template Method** | Same steps, different details — the steps belong in the base, the details in hooks. |
| **Substitute Algorithm** | Two implementations of the same calculation; keep the clearer one. |
| **Parameterize** | The copies differ only in a value or a strategy. |

## Example

```pseudo
function monthlyTotal(orders):
    total = 0
    for o in orders:
        if o.status != CANCELLED and o.createdAt.month == currentMonth:
            total += o.amount - o.discount
    return total

function revenueByRegion(orders, region):
    total = 0
    for o in orders:
        if o.status != CANCELLED and o.region == region:
            total += o.amount - o.discount
    return total
```

```pseudo
function netAmount(order): return order.amount - order.discount
function billable(orders): return orders.filter(o => o.status != CANCELLED)

function monthlyTotal(orders):
    return sum(billable(orders).where(o => o.createdAt.month == currentMonth).map(netAmount))
```

## Guardrails

- **Deduplicate at the third copy, or when a shared reason to change is visible.** Two fragments that
  merely look alike today and are expected to diverge become *more* expensive when coupled by a
  premature abstraction.
- A shared helper should express the shared *rule*, not the shared *shape*. If the helper needs flags
  for each caller, the duplication was coincidental.
- Do not deduplicate test setup in a way that hides what each test depends on.
- In generated code or vendored files, duplication is expected — exclude it from the judgement.

## Related

- [Shotgun Surgery](../change-preventers/shotgun-surgery.md) — the change-side cost of duplication.
- [Speculative Generality](speculative-generality.md) — the abstraction created too early.