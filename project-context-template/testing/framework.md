# Testing

> Read when: you write or run a test, need a mock, or must prove a test actually executed.

How this project proves it works. Two questions matter most and are answered below explicitly: **which
command runs which tests**, and **how to tell that your test really ran** — a green run that executed
nothing is the most expensive failure a project can have.

## Suites
| Suite | What it covers | Runner | Size / duration (verified <date>) |
|---|---|---|---|
| TODO: fill | | | |

Which suites the default command runs and which ones it silently skips (including the ones CI excludes — a
"regression" from a suite CI never runs is not a regression).

## Running one test
```bash
# the exact command, the path form it expects, and how to select a single case
TODO: fill
```
- Where the log of a run lands, in which encoding, and which file is truncated by the runner.
- Build and test must never be issued in one parallel batch (`<up>../INDEX.md` § Verification).

## Did it really run?
<the signature: a line in the log, a counter in a summary, an artifact's timestamp, a row in a table. Name
the failure modes that produce exit code 0 while running nothing: a test file not registered in the build,
a filter matching no case, a runner that swallows a missing binary, a suite that "does not exist".>

## Writing a test
| Concern | Convention |
|---|---|
| Where the file goes | TODO: fill |
| How it is registered | |
| How the program is started | |
| How data is seeded | |
| How the result is asserted | |

Include the registration step that is easy to forget — it is the #1 cause of a test that never runs.

## Mocks and test doubles
| Double | Replaces | Use for |
|---|---|---|
| TODO: fill | | |

What has no double and must be stubbed by hand; which stubs return canned answers that must not be used to
learn real behaviour.

## Test data and state
<fixtures and where they come from; whether the database is reset per run or per suite; how to leave data
behind for inspection; how to snapshot and restore a store.>

## Coverage map
| Area | Tests |
|---|---|
| TODO: fill | one line pointing at the test files or directories |

## Pitfalls
- TODO: fill — the assertions that always pass, the fixture that silently stops matching after a format
  change, the suite that depends on configuration drift between two config files.