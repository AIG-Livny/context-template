# Directive — this folder is the template

The skeleton knowledge bases are built from — not a KB: nothing to fill in here, and every edit changes the
KBs built afterwards. Keep it generic: no machine paths, no project names.

```bash
./create.sh                                   # asks: one or several → name → folder → per project:
                                              #   checkout, one line, AGENTS.md?
./create.sh ~/dev/parser --project parser --repo ~/src/parser --agents
./create.sh help                              # new · grow · import · check · kb
```

The script is never copied into a KB: it acts on one from this folder, by current directory or `--kb <path>`.

What a copy takes with it, and what stays:

- root files — `INDEX.md`, `AGENTS.kb.md` (installed as the KB's `AGENTS.md`), `rules/`, `scripts/`,
  `snippets/`, `tools/`, `.gitignore`
- `project-context-template/**` — the context skeleton: merged **into the KB folder** when the KB is one
  project, copied to `<name>-context/` when it is a complex
- stays here — `README.md` (the human doc of this folder), `create.sh`, `project-context-template/` (a KB
  never needs it: the script copies from here), `AGENTS.md` (this file)

Placeholders create.sh substitutes — keep the exact spellings:

- `<project>` `<repo>` `<kb name>` `<toolbin>` (the absolute path of this script)
- `<up>` — one level up in a complex, **nothing** in a one-project KB; that is the only difference between
  the two shapes, so a context file is written once and fits both
- `@KB@ @CTX@ @CTXDIR@ @ENTRY@ @MAP@ @SRULES@ @PROJECT@ @REPO@` in `snippets/agents-block.md`
- `scripts/kb_check.py` ignores anything inside `<…>` and inside fenced code, so a skeleton stays clean

`project-context-template/INDEX.md` holds only the project's own sections: a one-project KB gets them
appended under the `<!-- project sections -->` marker in its `INDEX.md`, and `grow` splits them back out when
the KB gains a second project.