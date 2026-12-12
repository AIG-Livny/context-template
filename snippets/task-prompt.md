# Task prompts — the read-first directive

> Read when: you start a session and the tool does not load `AGENTS.md` automatically.

The whole system is designed so that **naming the entry file is enough**: `INDEX.md` carries the discipline,
`<ctx>/map/file-map.md` picks the one file to read, `rules/knowledge.md` says how to write back. `create.sh` prints
that path when it builds a context, and it is already written into each project's `AGENTS.md`.

`<ENTRY>` below is that path: `<kb>/<name>-context/INDEX.md` in a complex, `<kb>/INDEX.md` in a one-project
KB. `<kb>` is the KB's absolute path, `<template>` the folder holding `create.sh`.

```
Read <ENTRY> and follow it.
Then: <the task>
```

## Several projects in one task (a complex)

```
Read <kb>/INDEX.md, then <a>-context/INDEX.md and <b>-context/INDEX.md, and follow them.
The change crosses the boundary between the two — the contract is owned by <a>, document it there.
Task: <the task>
```

## Investigate, change nothing

```
Read <ENTRY> and follow it.
Task: find out why <symptom>. Do not edit anything; report the evidence and where the KB is wrong or thin.
```

## Knowledge-only session (document what the last one learned)

```
Read <ENTRY>, then <kb>/rules/knowledge.md.
Document what we learned in the last session about <topic>: extend the file the index assigns, no new
files unless the index has no row for it, no session narrative. Run scripts/kb_check.py and commit the KB.
```

## Add a project to an existing KB

```
Read <kb>/INDEX.md § Adding a project context, run <template>/create.sh new <name> --repo <repo> --agents
--kb "<kb>", then fill what you can prove.
Seed only what you can verify by reading the code: quick facts, commands, the source-file map, the rules
about its own sources. Mark everything else in the context's INDEX.md § Not yet documented.
```

## What makes the one-liner work

- `INDEX.md` is written so that reading it changes behaviour — it is not a table of contents.
- Every context file declares its own trigger (`> Read when:`), so grep finds the right file even when the
  index is not read.
- The write-back step is part of the boot sequence, so "update the KB" needs no separate instruction; it is
  step 5 whether you ask or not.