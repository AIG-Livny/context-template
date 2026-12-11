# Directive — working in this knowledge base

This repository is a **KB**: context files for AI agents. It is not application code and it is not
documentation for humans. Read `<kb>/INDEX.md` before doing anything here: it carries the boot sequence and
the working discipline every context file relies on.

Hard rules, in short:

1. **Entry point.** `<kb>/INDEX.md` → `<ctx>/INDEX.md` → exactly one file from `<ctx>/map/file-map.md`.
   Never read a whole context directory.
2. **This is the only repository you commit in.** Small focused commits, one topic each, after
   `python3 scripts/kb_check.py` exits 0. Never push. Never commit in a project repository — there show the
   diff and stop.
3. **Edit, do not append.** Read the section you are about to change; correct it in place; never add a fact
   that already exists elsewhere (link instead); never report existing content as new.
4. **Write less, not more.** The gate, the size budgets and the deletion rules are in
   `rules/knowledge.md`. A note that only records what you did is not knowledge — do not write it.
5. **Keep the index honest.** A new context file needs its row in `<ctx>/map/file-map.md` § Context files;
   a new context needs its row in `INDEX.md` § Contexts in this KB.

Creating a context? Run `./install.sh new <name> --repo <path> --agents` — it does the copying,
substitution, registration and validation in one pass; `./install.sh check` re-runs the checks. Do not copy
folders by hand and do not invent your own layout.

Working on a *project* rather than on the KB? The block that belongs in the project's own `AGENTS.md` is in
`snippets/agents-block.md` (`snippets/project-agents.md` explains it).