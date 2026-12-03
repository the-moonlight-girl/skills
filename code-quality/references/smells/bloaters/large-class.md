# Large Class

Bloaters · <https://refactoring.guru/smells/large-class>

## What it is

A type that has accumulated too many fields and methods, usually because everything related to a
topic was added to the same place.

## Symptoms

- Many fields, often used in disjoint clusters: methods touch one group or another, almost never both.
- Field or method name prefixes repeating the class name (`userName`, `userEmail`, `userAddress`).
- The name carries a catch-all word: `Manager`, `Service`, `Helper`, `Util`, `Processor`.
- Subsets of the class are only ever exercised together by one caller.
- Two people editing the class rarely touch the same lines, yet they conflict.

## Why it hurts

- Many reasons to change in one file: unrelated features collide.
- Invariants become impossible to state, because no single person knows all fields at once.
- The class cannot be tested in parts; every test constructs the whole thing.

## Fixes

| Move | When it applies |
| --- | --- |
| **Extract Class** | A cluster of fields and the methods using them form a concept. |
| **Extract Subclass** | One cluster is only used in a particular mode or variant. |
| **Extract Interface** | Different callers use disjoint slices of the type — split what each one depends on. |
| **Move Method / Move Field** | The cluster belongs with another type that already holds related data. |

## Example

```pseudo
class Account:
    id, email, passwordHash, lastLoginAt          // identity
    street, city, postalCode, country              // address
    cardBrand, cardLast4, cardExpiry               // billing
    balance, currency, ledger                      // money

    function changeEmail(newEmail) ...
    function formatAddress() ...
    function chargeCard(amount) ...
    function deposit(amount) ...
```

```pseudo
class Account:      id, email, passwordHash, lastLoginAt, address, billing, wallet
class Address:      street, city, postalCode, country; function format() ...
class BillingInfo:  cardBrand, cardLast4, cardExpiry
class Wallet:       balance, currency, ledger; function deposit(amount) ...
```

## Guardrails

- Split along **axes of change**, not by alphabet. Group fields that are written by the same feature.
- Check cohesion before extracting: if every method uses every field, the class is large but
  coherent — the problem may be its interface, not its contents.
- Extracting a class that holds one field and no behaviour creates a
  [Data Class](../dispensables/data-class.md); extract only clusters with rules to protect.
- Do not split a type solely because a linter counts lines or methods.

## Related

- [Divergent Change](../change-preventers/divergent-change.md) — the same problem seen from the change
  side.
- [Long Method](long-method.md) — large classes are usually built from them.