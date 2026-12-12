# Dev Environment: <tool>

> Read when: you need to start or stop the dev environment for this project, reach its data stores, understand where its ports, ids and paths come from, or a build fails for a reason that smells like the environment.

<one paragraph: which command drives the environment, where it lives on disk, what it starts, and which
checkout it applies to. If part of this tool is shared by several projects in this KB, that half is
documented once in the shared `tools/` of this KB and this file holds only what differs here — do not restate
it.>

## Start / stop
```bash
TODO: fill — start, find out the id, check readiness, stop
```

## What one instance is
| Component | What it is | Notes |
|---|---|---|
| TODO: fill | the build/run container, the databases, side services | names, images, ports, where their data lives and what dies with the instance |

## Environment inside
| Group | Values that matter |
|---|---|
| TODO: fill | paths, connection strings, build flags — the names, not the secret values |

- Where these values are defined and when they are rendered.
- Which shell actually sees them: a bare container `exec` typically starts with a default `PATH` and no
  project tools — name the wrapper that fixes it and why.
- Bind mounts: which host directory appears where, and therefore **where build artifacts land** (a host path
  that is 4 GB is worth knowing before anyone runs a wipe).

## Timings (measured <date>)
| Step | Time | Note |
|---|---|---|
| TODO: fill | | a warm path and a cold path, separately — the difference decides what an agent dares to run twice |

## Layout of the tool itself
| Path | Role |
|---|---|
| TODO: fill | the entry script, its config, the per-instance templates, the scripts it installs on `PATH` |

## Pitfalls
- TODO: fill — an action that is slow and affects every later instance; leftover state from a previous
  instance; two ways to run the same command as different users, and the ownership mess that follows; which
  container has no persistence and therefore loses the database on stop.