# Code smells

A smell is a surface symptom of a deeper design problem: something readable enough to ship, but
expensive to change later. A smell is not a bug — nothing crashes — which is exactly why it survives
review unless it is named.

Source for the taxonomy: <https://refactoring.guru/refactoring/smells>.

Each leaf file here is an original summary written for this repository — the smell's name and the
refactoring names are the shared vocabulary, the wording and examples are ours. The link at the top of
every file points at the canonical page, which is the place to read the full treatment.

## How to use this catalog

1. Read the triage table below and match it against the code in front of you.
2. Open only the files for the smells that matched.
3. Read the smell's *guardrails* before refactoring — most of them exist to stop a fix that trades one
   smell for another.

## Triage

| What you observe in the code | Suspect |
| --- | --- |
| A function you cannot name without "and"; comments splitting it into sections | [Long Method](bloaters/long-method.md) |
| A type with many fields and methods, or a name ending in Manager/Helper/Util | [Large Class](bloaters/large-class.md) |
| Strings, ints or booleans standing for a domain concept (email, money, status) | [Primitive Obsession](bloaters/primitive-obsession.md) |
| Signatures with four-plus parameters, or call sites passing `nil`/`0`/`false` | [Long Parameter List](bloaters/long-parameter-list.md) |
| The same two or three values travelling together through many signatures | [Data Clumps](bloaters/data-clumps.md) |
| The same switch or if-chain over the same type code in several places | [Switch Statements](object-orientation-abusers/switch-statements.md) |
| Two types doing the same job under different method names | [Alternative Classes with Different Interfaces](object-orientation-abusers/alternative-classes-with-different-interfaces.md) |
| A subtype that overrides methods to throw or do nothing | [Refused Bequest](object-orientation-abusers/refused-bequest.md) |
| Fields that are only valid during some flows, guarded by null checks | [Temporary Field](object-orientation-abusers/temporary-field.md) |
| One file modified by unrelated changes | [Divergent Change](change-preventers/divergent-change.md) |
| One conceptual change requiring edits across many files | [Shotgun Surgery](change-preventers/shotgun-surgery.md) |
| A new subclass in one hierarchy forcing a new subclass in another | [Parallel Inheritance Hierarchies](change-preventers/parallel-inheritance-hierarchies.md) |
| The same logic written twice with small local variations | [Duplicate Code](dispensables/duplicate-code.md) |
| A type that only stores data while its logic lives elsewhere | [Data Class](dispensables/data-class.md) |
| Anything unused, unreachable, or behind a flag that never changes | [Dead Code](dispensables/dead-code.md) |
| A type or abstraction that only forwards or wraps one thing | [Lazy Class](dispensables/lazy-class.md), [Middle Man](couplers/middle-man.md) |
| Hooks, parameters, layers or generics with no current caller | [Speculative Generality](dispensables/speculative-generality.md) |
| A method that mostly reads another object's data | [Feature Envy](couplers/feature-envy.md) |
| Two types reaching into each other's internals | [Inappropriate Intimacy](couplers/inappropriate-intimacy.md) |
| A missing operation on a third-party type worked around at every call site | [Incomplete Library Class](couplers/incomplete-library-class.md) |
| `a.b().c().d()` reaching through a graph to fetch a value | [Message Chains](couplers/message-chains.md) |
| Comments restating the code, or commented-out code | [Comments](dispensables/comments.md) |

## Categories

### Bloaters

Things that have grown until they are hard to work with. Usually accumulate gradually, one small
addition at a time.

- [Long Method](bloaters/long-method.md) — one function doing several jobs.
- [Large Class](bloaters/large-class.md) — one type carrying too many fields and responsibilities.
- [Primitive Obsession](bloaters/primitive-obsession.md) — primitives used where a domain type belongs.
- [Long Parameter List](bloaters/long-parameter-list.md) — signatures that no caller can use safely.
- [Data Clumps](bloaters/data-clumps.md) — groups of values that always travel together.

### Object-Orientation Abusers

Incomplete or incorrect use of inheritance and polymorphism: the mechanism is there, the design
behind it is not.

- [Alternative Classes with Different Interfaces](object-orientation-abusers/alternative-classes-with-different-interfaces.md) — same role, incompatible shapes.
- [Refused Bequest](object-orientation-abusers/refused-bequest.md) — a subtype that rejects what it inherits.
- [Switch Statements](object-orientation-abusers/switch-statements.md) — type codes dispatched by conditionals instead of polymorphism.
- [Temporary Field](object-orientation-abusers/temporary-field.md) — state that exists only during some flows.

### Change Preventers

Shapes where a single change has to be spread across the codebase, so change becomes expensive and
error-prone.

- [Divergent Change](change-preventers/divergent-change.md) — one type changed for unrelated reasons.
- [Parallel Inheritance Hierarchies](change-preventers/parallel-inheritance-hierarchies.md) — two hierarchies that must grow in lockstep.
- [Shotgun Surgery](change-preventers/shotgun-surgery.md) — one change, many files.

### Dispensables

Things the code would be better without: they add reading cost and carry no behaviour that is needed.

- [Comments](dispensables/comments.md) — commentary standing in for clear code.
- [Duplicate Code](dispensables/duplicate-code.md) — the same logic maintained in more than one place.
- [Data Class](dispensables/data-class.md) — a domain type with data and no behaviour.
- [Dead Code](dispensables/dead-code.md) — code nothing can reach.
- [Lazy Class](dispensables/lazy-class.md) — a type that does too little to justify itself.
- [Speculative Generality](dispensables/speculative-generality.md) — machinery built for a future that never came.

### Couplers

Excessive coupling between units: too much knowledge of each other, or delegation that carries no
policy.

- [Feature Envy](couplers/feature-envy.md) — behaviour living away from the data it uses.
- [Inappropriate Intimacy](couplers/inappropriate-intimacy.md) — units depending on each other's internals.
- [Incomplete Library Class](couplers/incomplete-library-class.md) — a library missing what you need, worked around locally.
- [Message Chains](couplers/message-chains.md) — long navigation chains through other objects' structure.
- [Middle Man](couplers/middle-man.md) — a unit that only delegates.

## Before you refactor

- The behaviour must be covered by tests. If it is not, write the test first.
- Refactor in small steps that keep the build green; do not mix a refactor with a behaviour change in
  one diff.
- Prefer the smallest move that removes the smell. Big-bang redesigns hide regressions.