# <project> — Build, Run, Test

> Read when: you need to build, run, stop, test, migrate or reach a data store.

<one paragraph: where the commands run (host or container), which helper wraps them, and the one thing that
must be done first. Name the exact wrapper, never a paraphrase.>

## Everyday loop
```bash
# the shortest sequence that goes from a clean checkout to a green test, with the real commands
TODO: fill
```

## Commands
| Command | What it does |
|---|---|
| TODO: fill | the wrapper first, then the raw command it runs; state the working directory and the argument form the wrapper expects |

## Stages / scopes
<if building is staged or scoped (targets, suites, packages), document the stages in dependence order and
what each one destroys. State the cost of the expensive ones — it decides which one an agent dares to run.>

| Stage / scope | What it runs | Cost |
|---|---|---|
| TODO: fill | | |

## Data and configuration
| Task | Command / file |
|---|---|
| TODO: fill | migrations, seeding, reading a database, regenerating code — with the file that owns the schema |

Runtime configuration: which files and variables the program actually reads, and which of them hold
credentials (never paste those into reports or into the KB).

## Verifying a run
- How to tell the command really did the work: the signature line, the artifact, the exit code, the row in
  the database. A command that "returned 0" and did nothing is the most expensive failure mode here.
- Which outputs are normal noise and which mean a real problem.

## Pitfalls
- TODO: fill — e.g. "a build and a test must never run in the same parallel batch", "this flag wipes the
  artifacts you wanted to keep", "the run dir is rebuilt on every start, so edits there are lost".