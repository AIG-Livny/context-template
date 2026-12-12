# context-template — README for humans

The skeleton a knowledge base (**KB**) is built from. A KB is context files an AI agent reads before it
touches code and updates after it learns something durable: the agent writes them, and a human almost never
opens them. So the rules live where the agent reads them (`INDEX.md`, `rules/`) and this file is only about
the two things a human does: start a KB, and tell `create.sh` what to create.

`create.sh` is the only tool and it stays in this folder — it is never copied into a KB. It acts on the KB
you are standing in, or the one you name with `--kb <path>`.

## Two shapes, one way of reading

| | one project (`[1]`, the default) | several (`[2]`) |
|---|---|---|
| what is created | `croft-context/` — the folder **is** the context | `komtex/` — a complex: shared rules + one `<name>-context/` each |
| the agent's entry | `croft-context/INDEX.md` | `komtex/<name>-context/INDEX.md` |
| the shared discipline | the same `INDEX.md`, next to `map/` and `project/` | `komtex/INDEX.md`, one level above the contexts |
| grows into the other shape | `create.sh grow <Complex name>` — moves the project into `<name>-context/` | stays as it is |

Both are read the same way: `INDEX.md` → `map/file-map.md` → **one** file. Nothing about the daily prompt or
the discipline changes when a KB grows, which is the only reason the second shape exists.

## Start here

```bash
./create.sh                                    # asks: one or several, name, folder, then per project
                                               # checkout, one line, AGENTS.md?
./create.sh ~/dev/croft --project croft --repo ~/src/croft --about "one line" --agents
                                               # the same without questions
./create.sh check --kb ~/dev/croft             # validator + every unfilled spot
./create.sh help                               # new · grow · import · check · kb
```

`create.sh` writes nothing until every answer is valid: a wrong name, a dead checkout path or an occupied
destination stops it, and this folder stays exactly as it was.

## What is copied, and what stays here

| Goes into every KB | |
|---|---|
| `INDEX.md` | boot sequence + working discipline + context list — the agent's entry point |
| `AGENTS.kb.md` | installed as the KB's `AGENTS.md`: the directive for a tool that loads it automatically |
| `rules/` | `knowledge.md` (what counts as knowledge, file anatomy, size budgets) + `conventions.md` (§ Decide once per KB) |
| `scripts/kb_check.py` | the validator: dead links, `§` references, orphan files, broken tables, missing triggers |
| `snippets/` | the `AGENTS.md` block for a project repo, and the task prompts |
| `tools/` | docs of a dev tool shared by 2+ projects (`tools/README.md` = the rules for that folder) |
| `project-context-template/**` | the context skeleton — merged into the KB folder for one project, copied to `<name>-context/` for a complex; **not copied at all**, the script copies straight from here |

| Stays in this folder | why |
|---|---|
| `README.md` | this file; a KB has no README on purpose — `INDEX.md` and `AGENTS.md` are its entry points |
| `create.sh` | one tool, one place: a KB never carries a copy that can go stale |
| `AGENTS.md` | describes the template; the KB gets `AGENTS.kb.md` instead, so each folder describes itself |
| `project-context-template/` | the skeleton itself; a KB has no reason to hold a second copy |

## create.sh

| Command | What it does |
|---|---|
| `./create.sh [folder] [--project <name>[,<name>…]] [options]` | start a KB, asking one or several → name → folder → per project: checkout, one line, `AGENTS.md?`; several → one `<name>-context/` each |
| `<tool> new <name> [--repo <path>] [--agents] --kb <kb>` | **add a project** to a complex (refuses in a one-project KB and points at `grow`) |
| `<tool> grow [<Complex name>] --kb <kb>` | turn a one-project KB into a complex: moves the project into `<name>-context/`, splits `INDEX.md`, re-points references that now leave the context |
| `<tool> import <context-or-kb> [--into <kb>] [--name <n>] [--force]` | bring an existing context, or every context of another complex, into this KB; a one-project KB contributes only its context and the shared half stays in the source |
| `<tool> check [name] --kb <kb>` | validator, then every `TODO: fill` and leftover placeholder |
| `<tool> kb <Title> --kb <kb>` | rename a KB / make it a git repo |
| `./create.sh help` | the reference above with all options |

| Option | Meaning |
|---|---|
| `--kb <path>` | the KB to act on (default: the folder you are in, or the nearest parent that is one) |
| `--project <name>` | the project; several, comma-separated, means a complex |
| `--complex <name>` | the complex's title — the group's name, never one project's |
| `--repo <path>` | the checkout: recorded in the context, in the context list and in the directive; `~` expands |
| `--title <text>` | display name of the project in file titles (default: the project name) |
| `--about <text>` | the one line describing the project in the context list (asked if omitted) |
| `--agents` | write the directive into `<repo>/AGENTS.md`; in an interactive run it is asked instead, and without a terminal nothing is written unless the flag is passed |
| `--force` | re-substitute placeholders / re-register / replace an `AGENTS.md` directive / overwrite on import / copy into a non-empty destination |

It asks only for what you did not pass, prints questions to **stderr**, and with no terminal takes every
default. What it never does: commit or push; touch project code; copy a root file into a context; replace
filled content; edit anything in `<repo>/AGENTS.md` outside the two `<!-- context: … -->` markers.

## Three rules that decide what gets written

1. **Reference, not diary.** Invariants, ownership, exact commands, silent traps. No session notes, no task
   status, no chronology, no story of how a fact was found.
2. **One canonical home per fact.** Everywhere else it is a link. A second copy is a future contradiction.
3. **Tighter beats longer.** Rewrite rather than append; delete what is proven wrong. Every file has a size
   budget (`rules/knowledge.md` § Size budgets) and the index keeps navigation cheap by naming the one file
   to read.

## What is deliberately absent

No changelog, no dashboard, no index generator, no per-session log, no second "AI instructions" file per
project, no README inside a KB. `INDEX.md` + `rules/` + one `map/file-map.md` per context are the whole
machinery, and the validator is one silent script.