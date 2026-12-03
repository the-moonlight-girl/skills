# Primitive Obsession

Bloaters · <https://refactoring.guru/smells/primitive-obsession>

## What it is

Using a bare primitive — string, integer, float, boolean, list — where the domain has a concept with
rules of its own.

## Symptoms

- A string holds an email, a phone number, a currency code, a slug, a URL; every consumer re-validates
  or re-parses it.
- An integer holds money in cents, a duration, a percentage, or an id — and the unit lives in a
  variable name or a comment.
- Validation for the same field is copy-pasted at several entry points and disagrees in the details.
- A boolean parameter decides behaviour (`send(email, true)`), so the call site is unreadable.
- Helpers named `parseX`, `formatX`, `normalizeX`, `isValidX` scattered across modules, all operating
  on the same primitive.
- Type codes as magic numbers or strings: `status == 3`.

## Why it hurts

- Invalid states are representable, so every consumer has to defend against them.
- Rules drift: three copies of the validation, two of them stale.
- Argument order mistakes compile: `transfer(amount, account)` and `transfer(account, amount)` look
  the same.
- Units are lost in transit, producing silent factor-of-100 bugs.

## Fixes

| Move | When it applies |
| --- | --- |
| **Replace Data Value with Object** | The primitive has rules (format, range, normalisation) and is used in more than one place. |
| **Introduce Parameter Object** | A group of primitives travels together through signatures. |
| **Replace Type Code with Class / Subclasses / State or Strategy** | A finite set of values drives behaviour. |
| **Replace Array with Object** | Positional tuples: `row[0]` is a name today and a phone tomorrow. |
| **Replace Magic Number with Constant** | The value is fixed and only its meaning is missing. |

## Example

```pseudo
function sendInvoice(email: string, amountCents: int, currency: string):
    if not email.contains("@"): return error("invalid email")
    if amountCents <= 0: return error("invalid amount")
    ...
```

```pseudo
class Email:      value; constructor(s) { if not valid(s) throw } ; function domain() ...
class Money:      cents, currency; constructor requires currency and cents >= 0
                  function add(other) requires same currency ...
function sendInvoice(to: Email, total: Money) ...
```

## Guardrails

- Wrap only primitives that carry **rules or units**. Wrapping every string in a class is ceremony and
  produces a [Large Class](large-class.md) of one-line types.
- Keep the value type small: validation plus the operations it owns, not a mini-framework.
- Do not hide a value type behind getters that return the primitive — then nothing was gained
  (see [Inappropriate Intimacy](../couplers/inappropriate-intimacy.md)).
- Serialisation boundaries still need primitives; convert at the edge, keep the type inside.

## Related

- [Data Clumps](data-clumps.md) — primitives that always travel together.
- [Long Parameter List](long-parameter-list.md) — often a pile of primitives that should be one value.