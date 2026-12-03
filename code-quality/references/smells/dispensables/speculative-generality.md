# Speculative Generality

Dispensables · <https://refactoring.guru/smells/speculative-generality>

## What it is

Structure built for a future that has not arrived: hooks nothing calls, parameters nothing passes,
layers with one implementation, generics with one instantiation.

## Symptoms

- A parameter, option or flag that no caller ever sets.
- An abstract class, interface or generic type with exactly one implementation and no test double.
- Extension points, registries or plugin systems with a single registered entry.
- Methods named `handleXxxEvent`, `onBeforeSave`, `custom...` that are never invoked.
- Comments justifying the shape with "in case we need", "for future", "might become".
- Unused fields or delegating methods kept for a subclass that may exist later.

## Why it hurts

- Complexity is paid now for a maybe: every reader and every change crosses the extra layer.
- Speculation is usually wrong in detail — the real second case needs a different seam, so the
  machinery is rewritten anyway.
- Unused paths are untested paths; a revival years later meets a changed codebase.
- It masks [Dead Code](dead-code.md) as intent.

## Fixes

| Move | When it applies |
| --- | --- |
| **Collapse Hierarchy** | A base with one subclass adds nothing. |
| **Inline Class / Method** | The indirection has one user. |
| **Remove Parameter** | Nothing passes a value for it. |
| **Simplify the signature** | Options exist to support a caller that does not exist. |
| **Delete the extension point** | Nothing extends it; re-add at the second case. |

## Example

```pseudo
interface Notifier { function send(msg) }
class EmailNotifier implements Notifier { function send(msg) { smtp.send(msg) } }
// plus: NotifierFactory, NotifierRegistry, notifierHooks.onBeforeSend ...
```

```pseudo
class EmailNotifier { function send(msg) { smtp.send(msg) } }
// when a second channel appears, introduce the seam then — with two real cases to shape it.
```

## Guardrails

- **Current needs are not speculation.** A seam required by tests, by a documented external boundary,
  or by an existing second caller is real even if it looks like one implementation.
- Do not confuse "few callers" with "no callers": a single caller that is the *reason* the abstraction
  exists (testability, portability) justifies it — say which, and keep the abstraction minimal.
- Removing speculative structure is a refactor: keep behaviour identical and keep the tests green.
- The opposite risk is real too — deleting the one seam that made a component testable. Check the test
  suite before inlining.

## Related

- [Dead Code](dead-code.md) — the unused parts this smell creates.
- [Lazy Class](lazy-class.md) — the empty types it leaves behind.
- [Parallel Inheritance Hierarchies](../change-preventers/parallel-inheritance-hierarchies.md) — what
  speculation grows into.