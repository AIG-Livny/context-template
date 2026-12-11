# tools/ — docs of dev tooling shared by several projects

> Read when: you are deciding where the documentation of a development tool belongs.

One file per tool that **two or more contexts** use, e.g. a container runner, a test runner, a code
generator, a deploy helper, used across the projects of this KB. Name the file after the command.

A tool used by **one** project is documented in that project: `<ctx>/tools/<tool>.md` — that file then
describes only what differs and links here for the shared half. The split is the point: the shared half is
written once.

## Anatomy of a shared tool file

```
# <tool> — what it is for
> Read when: you run <command>, or wonder where <ids, ports, paths> come from

<one paragraph: what the tool does, where it lives on disk, which projects use it,
 which file documents each project's specifics>

## Shared commands
| Command | Meaning |

## Model
<instances / ids / state / environment: how the tool decides what applies to this checkout>

## Pitfalls
- <a silent failure of the tool itself, and the workaround>
```

## Rules
- Document the interface an agent calls, not the implementation: commands, arguments, exit behaviour,
  environment, the gotchas that cost a session.
- Do not duplicate per-project values (paths, ports, images) here — that is `<ctx>/tools/<tool>.md`.
- A change to the tool's behaviour is documented in the same session that made it; a stale tool doc makes
  the next session repeat a failure.
- If a tool is shared by every project in the KB and has no project-specific half at all, it still gets its
  own file here — not a section of `INDEX.md`.