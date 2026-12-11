# Invariants and Cross-Module Rules

> Read when: a change touches more than one module, you are unsure what may break elsewhere, or two modules store the same value.

The rules that outlive any single module: what must always be true, who enforces it, and what happens
silently when it is violated. One line per invariant — the explanation belongs in the module file that owns
the topic.

Format: `<rule> — enforced by <code/tests> — breaks as <symptom>`.

## Data
| Invariant | Enforced by | Breaks as |
|---|---|---|
| TODO: fill | | |

## Identifiers and codes
<which identifier is stable and which is mutable; which one crosses the boundary outward; which two must
never be compared; which one is the key and which one is only a display value.>

| Invariant | Enforced by | Breaks as |
|---|---|---|
| TODO: fill | | |

## Time and ordering
<where time is stored, in which frame, and where it is converted; which comparisons are safe; what is
zone-dependent.>

## Side effects
<what must happen before what, and what must be idempotent: publication before commit, cache invalidation
after a write, a retry that must not double-apply.>

## Ownership boundaries
<which module or project owns which fact, and which copies of it exist elsewhere. Name the canonical place
first: reading a copy is how a stale value reaches production.>

## Pitfalls
- An invariant with no enforcement is a wish: if nothing checks it, say so here and point at the cheapest
  test that would.