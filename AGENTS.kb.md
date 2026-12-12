# Directive — this folder is a knowledge base

Context files for AI agents: read before touching project code, updated when something durable is learned.
Not application code, not documentation for humans. Nothing here is repeated elsewhere — `INDEX.md` next to
it carries the boot sequence, the working discipline, what counts as knowledge and the size budgets. Read it
before writing anything in this folder.

Two shapes, read the same way (the index → one row of `<ctx>/map/file-map.md` → exactly one file):

- **one project** — this folder *is* the context: its index, then `map/`, `project/`, `domain/`, `rules/`, …
- **a complex** — several projects: this folder holds the shared rules, each project lives in `<name>-context/`

`scripts/kb_check.py` tells the two apart by the file map living here rather than in `<ctx>/`.

Three mechanical facts, because guessing them is expensive:

- **The tool is not in this folder.** `create.sh` lives in the template folder and acts on this KB from its
  current directory or via `--kb <path>`: `create.sh check --kb <here>`, `create.sh new <name> --repo <path>
  --agents --kb <here>`, `create.sh grow <Complex name>` to turn a one-project KB into a complex. Copying a
  skeleton by hand or inventing a layout is how a KB starts to rot; `create.sh help` lists the commands.
- `python3 scripts/kb_check.py` exits 0 before any commit here — `INDEX.md` § Version control. Never push.
- There is no README here on purpose: this paragraph and `INDEX.md` are the entry points, and a second
  explanatory file is a second thing to keep honest.

The directive an agent reads inside a *project* is that project's own `AGENTS.md`; `create.sh … --agents`
writes it, `snippets/project-agents.md` explains the block.