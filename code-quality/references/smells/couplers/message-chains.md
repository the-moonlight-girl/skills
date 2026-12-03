# Message Chains

Couplers · <https://refactoring.guru/smells/message-chains>

## What it is

A caller navigates through several objects to reach a value: `a.b().c().d()`. The caller now depends on
the shape of a graph it does not own.

## Symptoms

- Long dotted chains, especially with method calls rather than field access.
- Chains repeated in several places, sometimes with slight differences.
- Tests must build a deep fake graph to exercise one call.
- Reordering or renaming any intermediate object breaks unrelated callers.
- The chain ends with a getter that just returns a field.
- A helper whose only job is to run the chain.

## Why it hurts

- The caller is coupled to every link: any change in the middle propagates outward.
- The graph's shape becomes public API by accident.
- Fakes and mocks mirror the graph, so tests encode the same coupling.
- Reading the call tells you how the data is stored, not what the caller wants.

## Fixes

| Move | When it applies |
| --- | --- |
| **Hide Delegate** | Put one method on the first object that returns the answer. |
| **Extract Method, then Move Method** | A chain repeats and belongs to one of the objects. |
| **Add the operation where the data lives** | The caller wants a value, not a route to it. |
| **Introduce a view / projection** | Multiple callers need the same slice of the graph. |

## Example

```pseudo
function managerOf(employee):
    return employee.department().manager().profile().name
```

```pseudo
function managerOf(employee):
    return employee.department().managerName()

class Department:
    function managerName(): return manager.profile().name   // chain stays inside one owner
```

## Guardrails

- **Chains of your own fluent API are not the smell**: builders, query DSLs and stream pipelines return
  the same type on purpose and expose no internal structure.
- A chain of field reads on one object (`order.customer.address.city`) is a data-shape decision, not a
  delegation problem — fix it with a projection or a value object if it repeats, not with Hide Delegate.
- Hide Delegate on every link turns the intermediate objects into
  [Middle Man](middle-man.md); hide the chains that repeat, not all of them.
- Do not add a method to an object purely to avoid one call site's chain.

## Related

- [Feature Envy](feature-envy.md) — the computation belongs to the object at the end of the chain.
- [Middle Man](middle-man.md) — the over-correction.
- [Inappropriate Intimacy](inappropriate-intimacy.md) — the two-object version of the same coupling.