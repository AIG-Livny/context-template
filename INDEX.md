# <kb name> — Index

> Read when: any session in any project covered by this KB. This file is the whole entry point: boot
> sequence **and** the mandatory working discipline. Read it once per session; there is no second rules file.

`<kb>` = this directory — the shared root. `<ctx>` = one project's context directory inside it; § Contexts
in this KB below lists them. **A KB of one project has no wrapper: there `<ctx>` is `<kb>` itself**, and
the file map sits in this folder rather than in a subdirectory. `scripts/kb_check.py` uses exactly that
file to tell the two shapes apart; everything else in this file reads the same in both.

## Boot sequence (MANDATORY)
1. Read § Working discipline below — mandatory in every session, including short ones.
2. Open **`<ctx>/INDEX.md`** for the project at hand: quick facts and the areas that are not documented yet.
3. Pick exactly **one** topic file from `<ctx>/map/file-map.md` § Context files and read that file.
4. Follow a link inside it only when the task genuinely needs a second domain.
5. When the task is done: record durable knowledge per `rules/knowledge.md`; if you created a file, add its
   row to `<ctx>/map/file-map.md`; run `scripts/kb_check.py` (silent = clean) and **commit `<kb>`**
   (§ Version control). An uncommitted KB is a KB the next session will not read.

## Working discipline (project-agnostic)

### Read before you act (MANDATORY)
1. **Open the file, do not recall it.** Before applying a rule, a limit, a flag or a path, read the section
   that owns it and use its exact wording. A remembered number, flag or path is a guess: if you cannot point
   at the line, you have not read it.
2. **Read the target region before editing it.** A search hit proves a keyword occurs, not what the section
   says. Read the section, then decide: addition, correction, or nothing at all.
3. **Already documented = cite it, never re-add it.** Use it, tighten it in place, and say so in your report
   ("already covered by `<ctx>/…/file.md` § Y — wording tightened"). Never present existing content as
   something you added, never create a second copy.
4. **Then prove it.** Re-read the changed region or re-run the command before reporting it. For KB edits,
   `scripts/kb_check.py` must exit 0 (`rules/knowledge.md` § Checking).

### Recording knowledge: less, but exact
1. Write only what shortens a future session: invariants, who owns what, exact commands, silent traps.
   Everything else stays out — the gate is `rules/knowledge.md` § What counts as knowledge.
2. One fact = one bullet or one table row, in one canonical file. Everywhere else a link.
3. A missing fact costs one search; a wrong or bloated fact costs the whole file. When in doubt, add a row
   to `<ctx>/map/file-map.md`, not three paragraphs.
4. Never write a diary: no session notes, no task status, no chronology. Unfinished documentation work goes
   to `<ctx>/INDEX.md` § Not yet documented — that is the only backlog the KB keeps.

### File reading discipline (CRITICAL)
1. **Read narrowly.** Locate with a search tool first, then read only the region around the hit. Prefer line
   ranges over whole files; never dump a big file to see what is in it.
2. **Judge volume, not the number of calls.** There is no per-turn file quota: read as many files as the task
   needs. What kills the context is pulling in several whole large files.
3. **Summarize as you go.** After a read, write a 3-5 line summary; pick the next file from that summary, not
   from the first guess.

### Orchestration (MANDATORY)
1. **Work as an orchestrator.** Decompose the task, delegate what does not need your own context:
   exploration and wide searches, mechanical multi-file edits, log and fixture analysis. Keep the decisions
   and the integration in your own hands. Never delegate "finish this task" wholesale.
2. **Ask while working, not at the end.** The moment an ambiguity changes what you are about to write
   (naming, scope, another repo or interface, a destructive step), ask it then. A question costs a round
   trip; a wrong assumption costs the whole stage.
3. **Validate every closed stage independently.** After each stage you consider done, call a validator with a
   fresh context: give it the goal, the paths touched, the exact commands, and let it re-derive whether the
   stage holds (build green, the test really ran, the diff holds nothing unintended). Its verdict is
   evidence; your confidence is not. A stage closes when the validator passes or its objection is fixed.
4. **An honest failure beats a wrong result.** Report each stage as verified / failed / not verified with the
   observed output. Never dress an unverified stage as success, never soften a red test, say "I could not
   confirm X" out loud. A stated failure is fixable; a plausible wrong result is not.

### Bug-fix workflow (MANDATORY)
1. **A bug report is a hypothesis, not a fact.** Never start from the report alone. Write a test reproducing
   the reported scenario, run it, read the real output. Only a confirmed failure lets you touch production
   code. If the test passes, report "does not reproduce" instead of fixing something.
2. **Stop guessing, run the test.** No long speculation about how the code "should" behave. To learn runtime
   behaviour, add temporary traces, run, read the log, remove the traces.
3. **Fixed order:** reproducing test → run it with the project's runner and confirm the failure → fix →
   rebuild → re-run and confirm → run neighbouring tests for regressions.
4. **Evidence, not inference.** Every claim about the root cause is backed by observed output: test diff, DB
   dump, log line — not by reading code.

### Verification
- Rebuild after every code change; never trust a result produced by a stale binary.
- A green exit code is not proof: confirm the assertion you care about actually ran. The project's testing
  context file states how to prove a test executed.
- **Never run a build and a test in one parallel batch** — parallel runners race and the test may execute the
  previous binary and report a false failure. Chain them sequentially.
- Leave no debug traces in the code once the diagnosis is done.

### Long commands (portable)
- A long shell command may return without its output. Re-run it as `… > /tmp/out.log 2>&1` and read the file.
- If a build or run may exceed the tool timeout, detach it with a completion marker and poll the log:
  `nohup bash -c 'make -j4 > /tmp/build.log 2>&1; echo EXIT=$? >> /tmp/build.log' &`. Confirm by the marker,
  not by a quiet log.
- Do not batch a state-changing command (`git stash`, `git checkout`) with a read of the same file in one
  turn: the read can capture the pre-change content.

### Version control (MANDATORY)
- **Commits are allowed in exactly one repository: `<kb>`.** Every durable KB change is committed here by
  you, in small focused commits — one topic per commit, message = what was learned and why. Before any
  commit run `git rev-parse --show-toplevel` and confirm it prints the `<kb>` path; if it does not, do not
  commit.
- **Never commit in any other repository** — not a project repo, not its tooling. Finish the change, show
  the diff, stop. Committing and pushing there are the human's steps.
- **Never push — anywhere, including `<kb>`.**
- Scratch space is yours: copy a repo, clone it into a scratch dir, create a throwaway repo and commit there
  as much as you need for experiments, checkpoints or bisecting.
- Do not rewrite what the human made: no `commit --amend`, `rebase`, `reset --hard`, `checkout --`,
  `git clean`, branch deletion against their commits, index or tree unless explicitly asked. In `<kb>` you
  only ever add commits on top.
- Inspecting is always fine (`git status` / `diff` / `log`). Before touching a tree that already has
  uncommitted changes, read them and keep them intact — also in `<kb>`.
- Need a pre-change baseline without losing your edits: `git stash push -m x -- <paths>` → run →
  `git stash pop`. Side effect: the *other* modified paths end up **staged**.

## How to search a KB
- **Preferred:** `<ctx>/INDEX.md` → one row of `<ctx>/map/file-map.md` § Context files → read that file.
- **Fallback (keyword grep):** grep the keyword across `<ctx>`. Every file's second line is
  `> Read when: <trigger keywords>`: a match **there** means the file owns that topic; a match in the body
  means the fact is mentioned there. Prefer a file whose `Read when` line matches over one that mentions the
  keyword once.
- **By source file:** `<ctx>/map/file-map.md` § Source files maps repo paths to the context file that
  explains them.
- Respect the editing rules declared in `<ctx>/rules/` before grepping or reading project sources
  (encodings, generated files).

## Shared vs project-specific
| Path | Scope |
|---|---|
| `INDEX.md` | this file — boot sequence, working discipline, search strategy, list of contexts |
| `AGENTS.md` | the short directive auto-loaded when an agent opens `<kb>`; points here |
| `rules/knowledge.md` | KB maintenance + file anatomy + size budgets — **one copy for every context** |
| `rules/conventions.md` | portable conventions + per-KB decisions — **one copy for every context** |
| `scripts/kb_check.py` | the validator, run from `<kb>` — shared by every context |
| `tools/<shared tool>.md` | a dev tool used by 2+ contexts — **one copy for every context** (`tools/README.md`) |
| `<ctx>/INDEX.md` | project entry point: quick facts, areas not documented yet |
| `<ctx>/map/file-map.md` | **every context has one**: index of its own context files (each with a `Read when` trigger) + source file → responsibility map |
| `<ctx>/rules/*.md` | project-specific rules about the sources themselves (encodings, generated files, formatter) |
| `<ctx>/tools/*.md` | what is project-specific in its dev environment; the shared half stays in `tools/` |
| `<ctx>/project/` | stack, directories, entry points, commands, conventions, debugging |
| `<ctx>/api/` | interface contracts — what a caller sends and gets |
| `<ctx>/protocols/` | wire formats, framing, on-the-wire encodings (optional) |
| `<ctx>/domain/` | business logic, data models, invariants — one file per module |
| `<ctx>/data/` | persisted data: tables, schema facts, migrations |
| `<ctx>/testing/` | how tests are written, run, and proven to have run |

Never copy a portable rule into a context — link to `INDEX.md` / `rules/knowledge.md` instead.

## Contexts in this KB
Every context needs a row here, or no agent will find it. `Repo` = the project checkout (used by
`scripts/kb_check.py` to resolve a bare `README.md` reference); `-` when there is none. Replace this example
row; a row containing `<` is treated as unfilled and is skipped by the validator.

| Context | Project | Repo |
|---|---|---|
| `<name>-context/` | one line: what this project is and who calls it | `<path to the checkout>` |

## Adding a project context
`<name>` is lowercase kebab-case. The tool is not in this folder — it lives in the template folder and acts
on this KB from wherever you run it, so `create.sh` below means `<path to template>/create.sh` and the KB is
either your current directory or the one you name with `--kb`.

```bash
<template>/create.sh new <name> --repo <path-to-checkout> --agents --kb "<kb>"
<template>/create.sh grow "<Complex name>" --kb "<kb>"      # this one-project KB gains a second project
<template>/create.sh import <context-or-kb> --into "<kb>"   # an existing context joins this KB
<template>/create.sh check [name] --kb "<kb>"               # validator + every unfilled spot
```

`new` exists only in a complex: it copies the skeleton to `<name>-context/`, substitutes the project name and
the checkout path, adds the row to the table above, writes the `AGENTS.md` directive into the project repo and
runs the validator. In a one-project KB `new` refuses and points at `grow`, which moves the project down into
`<name>-context/`, splits `INDEX.md` at the `<!-- project sections -->` marker and re-points references that
now leave the context — one step, then the KB is a complex.

Afterwards: follow `<ctx>/_INIT.md` (fill the index and the file map from the code, delete what you do not
need, then delete it), and **do not** copy the working discipline or `rules/knowledge.md` into the
context — both are read from here. Project-specific rules about the sources belong in `<ctx>/rules/`; only
the project-specific half of its dev environment in `<ctx>/tools/`, the shared half in `tools/`.
