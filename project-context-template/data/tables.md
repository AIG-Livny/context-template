# Data: Tables and Stores

> Read when: you need to know which table or store holds what, the column pattern, or how the schema is created and changed.

A map, not a dump: the schema itself lives in the migration files, and a transcription of it here would be
stale by next week. Record what a `describe` will not tell you — which store owns which truth, which columns
lie, which tables are copies, which are archives.

## Stores
| Store | Holds | Truth or copy | Owner |
|---|---|---|---|
| TODO: fill | | | |

Name the canonical store first wherever two hold the same data, and state what is allowed to be read from
the copy.

## Tables
| Table | Contents | Written by | Read by |
|---|---|---|---|
| TODO: fill | one line, no column list | | |

Group by area (`### <area>`) when there are more than ~15. Prefix conventions, archive/history tables and
soft-delete patterns belong here as one line each.

## Column patterns worth knowing
| Pattern | Meaning | Trap |
|---|---|---|
| TODO: fill | e.g. a `code`/`code_lat` pair, a computed column, a nullable-with-a-default, a day stored as a timestamp | |

## Migrations
- Where the schema is defined, in which order scripts are applied, whether the process is idempotent.
- Which environments get migrated by whom, and what the agent may **not** run against a real environment.
- How a schema change reaches the test data, and how long that takes (`../project/commands.md`).
- Whether a change needs a second half outside the repo (a data fix, a config row, a release note): name it,
  because a half-done migration is the classic silent breakage.

## Querying for diagnosis
| Store | The read-only command that works | Notes |
|---|---|---|
| TODO: fill | | quoting traps, encoding of the output, the client version that actually matches the server |

## Pitfalls
- TODO: fill — e.g. "the test store is rolled back after every run, so a post-run query shows 0 rows by
  design", "this column is soft-deleted, filtering is mandatory", "this table is an archive, never a source".