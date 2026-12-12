# _INIT — filling this context (delete this file when done)

> Read when: the context was just created and is still full of `TODO: fill`.

`<toolbin>` created this folder, substituted `<project>` and `<repo>` and wrote the one-line description into
`INDEX.md`. What is left is knowledge, and only you (or an agent doing real work in the code) can supply it.
`<toolbin> check` re-runs the checks at any time: it prints every unfilled spot and stays silent when clean.

1. Fill `INDEX.md`: the quick-facts bullets (≤ 10, each ending with the file that owns the detail) and the
   list of areas not documented yet; every session opens this file first, a thin one slows down all of them.
2. Fill `map/file-map.md` — keep a row per file that exists, delete the rows of files you removed, add a row
   for every file you create. Each row needs a `Read when:` trigger, that is what makes the one-file rule work.
3. Replace every `<project>`, `<repo>` placeholder and every `TODO: fill`; before committing this must be
   empty: `grep -rn "TODO: fill\|TODO: verify\|<project>\|<repo>" .`
   (`TODO: verify` is allowed only for a claim you could not check yet, ≤ 5 per file.)
4. Delete the skeletons you do not need — an empty file is worse than no file:
   - `api/_template.md`, `domain/_template.md`, `protocols/_template.md` are copy-me skeletons: delete them
     all, or copy one to a real `<name>.md` and add its row to the map.
   - `rules/source-files.md` — if the sources are plain UTF-8 and nothing is off-limits, delete the file and
     state that as a quick fact instead. Keep it the moment an encoding, a generator or a forbidden tool appears.
   - `project/debugging.md` — fine to delete now and create later, when you first need the debugger.
   - `domain/invariants.md` — keep. If there is nothing to say yet, write "none found so far"; it grows.
5. Seed only what you can prove by reading the code or running it: quick facts, commands, the source-file
   map, the rules about the sources. A 30% context that is true beats a 100% context of guesses — the gaps
   are self-healing, the wrong facts are not.
6. `<toolbin> check` (silent when clean) → commit here, never in the project repo. Then paste the directive
   into the project repo so an agent opened there finds this folder: `<toolbin> new … --agents` writes it,
   `<up>snippets/project-agents.md` shows the text.