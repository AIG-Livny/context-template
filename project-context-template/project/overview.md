# <project> — Overview

> Read when: you need the big picture — what this project is for, what it talks to, how a request flows, where the code sits.

<one paragraph: the project's role in one or two sentences, in terms of who calls it and what it makes
possible. This is the paragraph an agent reads to know whether it is in the right place.>

## Stack
| Concern | Choice |
|---|---|
| Language / framework | TODO: fill |
| Storage | TODO: fill |
| Messaging / protocols | TODO: fill |
| Build | TODO: fill → `project/commands.md` |

## Directory map
| Path | Contents |
|---|---|
| TODO: fill | one row per top-level directory: what lives there and whether it is edited by hand, generated or vendored |

## Key entry points
| File | Role |
|---|---|
| TODO: fill | where execution starts, where a request is dispatched, where the configuration is read |

## Processes and daemons
<what runs in production and what each process does; which of them a local environment starts; note any
process that is required for a test to pass and is easy to forget.>

## Data flows
<2-5 numbered paths, from an outside trigger to the persisted result, naming the file or module that owns
each hop: "caller → `x_handler` → `y_service` → table `z`". This is the section that saves the most time, so
keep each hop verifiable against the code.>

## Neighbours
| Peer | Direction | Purpose |
|---|---|---|
| TODO: fill | in / out | what crosses the boundary, over what, and who owns the contract (link the other project's context when it has one) |

## Environments
| Env | Address / instance | Notes |
|---|---|---|
| TODO: fill | | where the values come from, which ones are secrets, and where they are **not** written |

## Related context
Commands: `project/commands.md` · Conventions: `project/conventions.md` · Contracts: `api/` · Tests:
`testing/framework.md` · Ownership: `map/file-map.md`

## Pitfalls
- TODO: fill — one line each, in the shape "X looks like Y but is Z".