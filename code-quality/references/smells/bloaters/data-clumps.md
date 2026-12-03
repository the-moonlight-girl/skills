# Data Clumps

Bloaters · <https://refactoring.guru/smells/data-clumps>

## What it is

The same small group of values keeps travelling together — through parameter lists, fields, and local
variables — without ever becoming a type.

## Symptoms

- Three or more values appear together in several signatures: `(street, city, postalCode)`.
- Several classes hold the same field group, and every class validates or formats it separately.
- Deleting one value means editing every place the group appears.
- The group is passed around only to be unpacked a moment later.
- Duplicated null/empty checks on all members of the group at every consumer.

## Why it hurts

- A missing concept: the group has rules (all-or-nothing, formatting, comparison) that live nowhere.
- Duplication spreads: every consumer re-implements the same checks.
- Changes ripple: one new member of the group touches many files (see
  [Shotgun Surgery](../change-preventers/shotgun-surgery.md)).

## Fixes

| Move | When it applies |
| --- | --- |
| **Extract Class** | The group is stored in one or more types and carries rules. |
| **Introduce Parameter Object** | The group only travels in signatures so far. |
| **Preserve Whole Object** | A caller already holds the object that owns the group. |
| **Move Method** | Behaviour scattered around the clump belongs on the new type. |

## Example

```pseudo
function shipOrder(street, city, postalCode, country, items) ...
function estimateDelivery(street, city, postalCode, country) ...
class Warehouse { street, city, postalCode, country }
```

```pseudo
class Address { street, city, postalCode, country; function isValid(); function formatted() }
function shipOrder(to: Address, items) ...
function estimateDelivery(to: Address) ...
class Warehouse { location: Address }
```

## Guardrails

- A group is a clump only when it has a **shared reason to exist** — validation, formatting, a
  lifecycle. Two values that happen to be passed together once are not a concept.
- Do not invent a type that merely bundles values and forwards getters; give it the rules it was
  already enforcing by hand.
- Watch for a clump that is really a
  [Primitive Obsession](primitive-obsession.md) in disguise: `(amount, currency)` wants a `Money`, not
  an `AmountWithCurrency` container.

## Related

- [Long Parameter List](long-parameter-list.md) — the usual entry point for this smell.
- [Data Class](../dispensables/data-class.md) — the risk when the clump is extracted without rules.