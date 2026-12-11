# Context Template — a knowledge base for AI agents

Copy this folder anywhere and start a **KB**: context files that an AI agent reads before it touches code and
updates after it learns something durable. Agents write the KB and read it; this README is the only file
meant for a human, and `install.sh` is the only tool you need to start.

One KB serves one project or several related ones. The structure is identical in both cases, so a KB that
starts with one project grows into a multi-project KB by adding a folder — nothing is rewritten.

Two layers, and they never swap content:

| Layer | Path | Owns |
|---|---|---|
| KB root | `<kb>/` | boot sequence + working discipline (one copy), maintenance rules, the validator, the list of contexts, docs of tools shared by 2+ projects |
| Project context | `<kb>/<name>-context/` | everything that is true about **one** project |

A fact about one project never lands in the root; a rule valid for every project never lands in a context.

## Which file belongs to what

| Group | Files | Written by |
|---|---|---|
| **Template / KB level** — one copy per KB, shared by every context | `README.md`, `install.sh`, `.gitignore`, `INDEX.md`, `AGENTS.md`, `rules/knowledge.md`, `rules/conventions.md`, `scripts/kb_check.py`, `tools/README.md`, `snippets/*` | you (rarely); the agent edits `INDEX.md`'s context list and `tools/<tool>.md` |
| **Template machinery** — the skeleton a context is copied from | `project-context-template/**` | you, only to improve the skeleton; the validator never audits it |
| **A project's context** — created by `install.sh`, lives only inside the KB | `<name>-context/**` | the agent, during real work |
| **Outside the KB** | `<repo>/AGENTS.md` (one delimited block per context) | `install.sh --agents`, committed by you in the project repo |

`install.sh` and `README.md` are **never** copied into a context: `new` copies only the content of
`project-context-template/`. A context therefore contains no rules of its own — it links up to the root, which
is why updating one file changes the behaviour of every project in the KB.

```
<kb>/
├── README.md                   this file (human)
├── install.sh                  kb / single / new / import / check
├── INDEX.md                    agent entry point: boot sequence + working discipline + context list
├── AGENTS.md                   short directive for an agent opened at the KB root
├── rules/knowledge.md          what counts as knowledge, file anatomy, size budgets, deletion rules
├── rules/conventions.md        portable conventions + § Decide once per KB
├── scripts/kb_check.py         validator: dead links, § refs, orphan files, broken tables, missing triggers
├── tools/                      docs of dev tools shared by 2+ projects (README.md = the rules for this folder)
├── snippets/                   agents-block.md (the AGENTS.md directive) + task-prompt.md
└── project-context-template/   INDEX.md · _INIT.md · map/ · project/ · rules/ · tools/ · domain/ · api/ · protocols/ · data/ · testing/
```

## install.sh

Run it from the KB root. Every path it writes is derived from its own location, so the KB can live anywhere.

| Command | What it does | Writes |
|---|---|---|
| `./install.sh single <name> [--repo <path>] [--agents]` | **one project, one KB**: names the KB, creates its first context, wires the repo | `INDEX.md` title, `git init`, `<name>-context/`, `<repo>/AGENTS.md` |
| `./install.sh kb <Title>` | name an existing KB and make it a git repo | `INDEX.md` title, `.git/` |
| `./install.sh new <name> [options]` | **add a project** to this KB (also `--force` to re-substitute and re-register) | `<name>-context/`, one row in `INDEX.md`, `<repo>/AGENTS.md` |
| `./install.sh import <src> [--into <kb>] [--name <n>] [--force]` | **turn a single-project KB into a multi-project one**: bring in one `<x>-context`, or every context of another KB root (with its `tools/` docs) | copies + rows in the destination `INDEX.md` |
| `./install.sh check [name]` | run the validator, then list every `TODO: fill` and leftover placeholder | nothing |
| `./install.sh help` | the reference below | nothing |

| Option | Meaning |
|---|---|
| `--repo <path>` | the project checkout: recorded in the context (replacing `<repo>`), in the context list, and in the directive; `~` is expanded |
| `--title <text>` | display name in the file titles (default: `<name>`) |
| `--about <text>` | the one line describing the project in the context list (asked if omitted) |
| `--agents` | write or refresh the directive in `<repo>/AGENTS.md` |
| `--force` | re-substitute an existing context / replace an existing `AGENTS.md` directive / overwrite a context on import |

What it **never** does: commit or push anything; touch project code; copy a root file into a context; replace
filled content (a context that exists is only re-substituted, never re-copied); edit anything in
`<repo>/AGENTS.md` outside the two `<!-- context: … -->` markers.

`new` prints the ready-made first line of every future session for that project; `check` prints what is still
unfilled. After **moving a KB**, re-run `./install.sh new <name> --repo <path> --agents --force` per project:
it rewrites the directive in the repo with the new absolute paths. The context files themselves keep using
relative links, so nothing inside the KB needs rewriting.

## Daily use

```
Read <kb>/<name>-context/INDEX.md and follow it. Task: …
```

That is the whole interface: `INDEX.md` carries the discipline, the context's own `INDEX.md` carries the quick
facts, `<ctx>/map/file-map.md` picks the **one** file to read, and `rules/knowledge.md` says how to write the
result back (step 5 of the boot sequence — the agent updates the KB whether you ask or not). For tools that
read `AGENTS.md` automatically, `--agents` puts the same contract in the project repo, so the prompt is not
even needed. Details: `snippets/project-agents.md`, `snippets/task-prompt.md`.

## Three rules that decide what gets written

1. **Reference, not diary.** Invariants, ownership, exact commands, silent traps. No session notes, no task
   status, no chronology, no story of how a fact was found.
2. **One canonical home per fact.** Everywhere else it is a link. A second copy is a future contradiction.
3. **Tighter beats longer.** Rewrite rather than append; delete what is proven wrong. Every file has a size
   budget (`rules/knowledge.md` § Size budgets) and the index keeps navigation cheap by naming the one file
   to read.

## Adjust once per KB

Documentation language, tool output language, commit policy, the name of the shared dev tool: answers, not
facts — set them in `rules/conventions.md` § Decide once per KB. Keep the decisions stable: an agent that
meets two answers trusts neither.

## What is deliberately absent

No changelog, no dashboard, no index generator, no per-session log, no second "AI instructions" file per
project. `INDEX.md` + `rules/` + one `<ctx>/map/file-map.md` per context are the whole machinery, and the
validator is one silent script.