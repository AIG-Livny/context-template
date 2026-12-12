# <project> Context — File Map

> Read when: you are choosing which context file to read, or need to find which source file owns a feature.

The single file listing of this context. § Context files is what the boot sequence sends you to;
§ Source files maps repo paths to the context file that explains them. Keep both in sync — one row per
context file, one line per source file you learned about (`<up>rules/knowledge.md`).

Legend: `→` points at the context file that explains the area. **Every path in § Context files is relative to
the context directory (the one holding `INDEX.md`), not to this `map/` file** — so `project/overview.md` is a file
of this context and `<up>INDEX.md` is the shared KB root.

## Context files
Pick exactly **one** row.

| File | Read when |
|---|---|
| `<up>INDEX.md` | Any session — boot sequence + mandatory working discipline; shared by every context |
| `<up>rules/knowledge.md` | You learned something durable and want to record it (shared, portable) |
| `<up>rules/conventions.md` | You write or change a dev tool / anything that prints to a console (shared, portable) |
| `<up>tools/<shared tool>.md` | Shared dev tool used by several projects — delete this row if this KB has none |
| `map/file-map.md` | Finding which source file owns a feature, or listing this context |
| `project/overview.md` | Big picture: role, stack, directories, entry points, processes, data flows, environments |
| `project/commands.md` | Build / run / stop / migrate / reach a database — the commands themselves |
| `project/conventions.md` | Writing code here: layers, base classes, naming, errors, logging, config |
| `project/debugging.md` | Debugging: attaching, inspection helpers, capturing a crash, cleanup |
| `rules/source-files.md` | Before reading/editing/grepping sources: encoding, generated files, forbidden tools |
| `tools/dev-environment.md` | The dev environment of this project: start/stop, instance, paths, timings |
| `domain/invariants.md` | The rules several modules must obey; what must never break and who enforces it |
| `data/tables.md` | Which table or store holds what, the column pattern, migrations |
| `testing/framework.md` | Writing and running tests; proving one actually ran; available mocks |

Every file you create needs a row here in the same commit, with a `Read when` trigger written as the
**symptoms and identifiers the agent is searching for**, not as an abstract subject ("endpoints, `POST /x`,
error 417, `idempotency-key`" beats "HTTP API"). No row = the file does not exist for the next session.

## Source files
One line per source file the KB touches: `path | what it owns → the context file that explains it`. Paths
relative to `<repo>`; group them into `### <area>` sections by subsystem, not by directory.

Rules:
- The map is an index, not documentation: a row is one line and the explanation lives behind the arrow.
- A file that appears in the map must be real; delete rows for files that are gone.
- Map the entry points, the owners of each behaviour and the files with traps. Do not list every file of the
  repo — a generated or trivial file earns no row.
- Cross-repo tooling (`<repo>-dock`, generators, deploy scripts) gets its own `### Dev tooling` section.