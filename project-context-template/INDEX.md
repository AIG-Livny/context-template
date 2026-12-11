# <project> Context — Index

> Read when: any session in <project> — quick facts, and what is not documented yet.

Knowledge base for AI agents working on **<project>** (repo `<repo>`). Written for machines, not for humans.

Everything project-agnostic (boot sequence, working discipline, recording rules, search strategy) lives one
level up: `../INDEX.md` and `../rules/knowledge.md`. Pick the one file you need from
`map/file-map.md` § Context files.

## Read in this order
1. § Quick facts below — the handful of facts that change how you work here.
2. One row of `map/file-map.md` → read that file. The repo's own README only if the context has no answer —
   and verify what it says against the code.
3. Before reading or editing sources: `rules/source-files.md` (encodings, generated files, forbidden tools).

## Quick facts
Budget: ≤ 10 bullets, ≤ 2 lines each (`../rules/knowledge.md` § Size budgets). Each bullet ends with the file
that owns the detail; the bullet is the warning, the file is the explanation.

- TODO: fill — how to build and run here, and what it costs (time, containers) → `tools/dev-environment.md`
- TODO: fill — the encoding or tooling trap of these sources, if any → `rules/source-files.md`
- TODO: fill — how to prove a test really ran (a green exit code is not proof) → `testing/framework.md`
- TODO: fill — the invariant that breaks silently → `domain/invariants.md`
- TODO: fill — where the truth lives when two places hold the same data → `domain/invariants.md`
- TODO: fill — the entry point and the shape of a request → `project/overview.md`

## Not yet documented
Areas known to exist with no context file yet: TODO: fill.

Create the file the moment you learn something durable about one of them (row in `map/file-map.md` in the
same commit) and drop it from this list. This is the only backlog the KB keeps — never leave "to be
documented" notes inside topic files.