# _INIT — instantiating this context (delete this file when done)

> Read when: you have just copied `project-context-template` to `<name>-context`.

Created by `../install.sh new <name> --repo <path>` (that script lives in the KB root, not here)?
Steps 1 and 6 are already done: the directory is named, `<project>` and `<repo>` are substituted, and the
context is registered in `../INDEX.md`. Doing it by hand: start from step 1. `../install.sh check <name>`
re-runs steps 8 and 4 at any time.

1. The directory name must be `<name>-context` — the validator only audits directories ending in
   `-context`, and `../INDEX.md` § Contexts in this KB is what points agents at it.
2. Fill `INDEX.md`: quick facts (≤ 10) and the not-yet-documented list. This is the file every session
   opens first; a thin one makes every later session slower.
3. Fill `map/file-map.md`: keep a row per file that exists, delete the rest, and add a row for every file
   you create.
4. Replace every `<project>`, `<repo>` placeholder and every `TODO: fill` — before committing, this must be
   empty: `grep -rn "TODO: fill\|TODO: verify\|<project>\|<repo>" .`
   (`TODO: verify` is allowed only for a claim you could not check yet, ≤ 5 per file.)
5. Delete the skeletons you do not need — an empty file is worse than no file:
   - `api/_template.md`, `domain/_template.md`, `protocols/_template.md` are copy-me skeletons: delete them
     all, or copy one to a real `<name>.md` and add its row to the map.
   - `rules/source-files.md` — if the sources are plain UTF-8 and nothing is off-limits, delete the file and
     state that as a quick fact instead. Keep it the moment an encoding, a generator or a forbidden tool
     appears.
   - `project/debugging.md` — fine to delete now and create later, when you first need the debugger.
   - `domain/invariants.md` — keep. If there is nothing to say yet, write "none found so far"; it grows.
6. Register the context in `../INDEX.md` § Contexts in this KB (name, one-line description, repo path).
7. Seed only what you can prove by reading the code or running it: quick facts, commands, the source-file
   map, the rules about the sources. A 30% context that is true beats a 100% context of guesses — the gaps
   are self-healing, the wrong facts are not.
8. `python3 ../scripts/kb_check.py` from here, or `../install.sh check <name>` from the root (both
   silent when clean) → commit in the KB, never here. Then paste the AGENTS.md block
   into the project repo: `../snippets/project-agents.md`.