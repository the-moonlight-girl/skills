# Middle Man

Couplers · <https://refactoring.guru/smells/middle-man>

## What it is

A type whose main job is to pass calls along: most of its methods delegate to another object without
adding policy of its own.

## Symptoms

- Half the methods are one-line `return other.sameMethod(...)`.
- The type exists to hold a reference it never uses for anything but forwarding.
- Removing it would leave the call graph shorter and the behaviour identical.
- Callers must know which of the two objects actually implements the operation.
- The class name ends in `Facade`, `Adapter`, `Proxy`, `Wrapper` but nothing is adapted, protected or
  wrapped.

## Why it hurts

- Every operation is read and debugged through an extra hop.
- The class becomes a dumping ground for the next unrelated thing (see
  [Large Class](../bloaters/large-class.md)).
- It hides the real boundary, so callers grow dependencies on the forwarding path itself.
- Tests mock the middle man instead of the behaviour, asserting delegation rather than outcome.

## Fixes

| Move | When it applies |
| --- | --- |
| **Remove Middle Man** | Callers can talk to the delegate directly. |
| **Inline Method / Inline Class** | The wrapper has one caller or no added logic. |
| **Delete the delegate** | The wrapped object exists only to serve the middle man. |

## Example

```pseudo
class UserView:
    function name(): return user.name()
    function email(): return user.email()
    function isActive(): return user.isActive()
```

```pseudo
// callers use `user` directly — nothing here added policy
class UserView:
    function displayLabel(): return user.name() + (user.isActive() ? "" : " (inactive)")
    // only the operation that adds something stays
```

## Guardrails

- **Delegation that adds a boundary is not a middle man.** An adapter over a third-party API, a facade
  that hides a multi-step protocol, a proxy that adds auth/caching/logging, and a repository that hides
  a database all forward calls *and* add policy or protection. Keep them; state the policy.
- An interface with one implementation may be a legal seam (tests, ports-and-adapters). If nothing plugs
  into it and no test uses it, it is this smell.
- Judge by what the type would have to change for: if a change in the delegate never requires touching
  the middle man, it is pure pass-through.
- Removing a middle man from a public API is a breaking change — deprecate, then inline.

## Related

- [Lazy Class](../dispensables/lazy-class.md) — the same type seen from the size angle.
- [Message Chains](message-chains.md) — the problem that over-corrects into this one.
- [Incomplete Library Class](incomplete-library-class.md) — a wrapper that adds operations legitimately.