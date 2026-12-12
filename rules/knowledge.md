# Knowledge Base Rules (project-agnostic)

> Read when: you learned something durable and want to record it, or you are restructuring a context.

`<kb>` = the context root, `<ctx>` = one project's context directory inside it. This file is portable: it is
read from `<kb>`, never copied into a context. Written for AI agents; humans do not maintain it.

The whole system in one sentence: **a fact is written once, in the smallest file that owns it, phrased as a
rule, and everywhere else it is a link.**

## What counts as knowledge
Before writing, answer all three; one "no" means do not write it:

1. **Will it change what the next agent does?** A decision, an invariant, an ownership map, an exact command,
   a trap — yes. A description of what the code plainly says — no.
2. **Is it stable for longer than this task?** A rule about the system — yes. The value a fixture used, the
   symptom of one bug, what you tried first — no.
3. **Did I verify it?** Read the code or ran the command — yes. Inference, a comment, a commit message —
   write `TODO: verify <what>` or leave it out.

### Record
- Invariants and rules ("every timestamp is stored UTC", "this column is what the client sees").
- Ownership: which file/module/table owns a thing, which one is a copy, which one is dead.
- The exact commands that work, including how to prove the command did what you claim.
- Silent failure modes: things that break without an error, and how you noticed.
- Boundaries between projects/systems: who converts what, where a format changes, who owns an identifier.
- Decisions and their reason, when the reason is not in the code and reversing it is expensive.

### Do not record
- Anything a single search or one command answers in seconds: file listings, full schemas, every enum value,
  every flag of a tool that has `--help`, the contents of a config file.
- Task trivia and narrative: what you changed, what you tried, session notes, a bug's story, a chronology.
  There is no journal in the KB and no file for one.
- Restatements of another file — link it (`see domain/<module>.md`) instead.
- Generic engineering knowledge the model already has.
- New files nobody asked for: a changelog, a dashboard, an index generator, a per-session log, a second
  "AI instructions" file per project. The machinery is `INDEX.md` + `rules/` + one
  `<ctx>/map/file-map.md` per context, and the validator is one silent script.
- Line numbers as truth: cite path + function name; a line number is a hint and drifts.

### The anti-bloat budget
- **One knowledge item = one bullet or one table row.** Two sentences of prose maximum per item.
- **A `## Pitfalls` bullet is one line**, in the shape "X silently does Y — do Z".
- Prefer a table row to a paragraph. Prefer a corrected sentence to a new section. Prefer a link to a
  paraphrase.
- **Never grow a file to hold what belongs to a neighbour.** If the fact is about another module, it goes to
  that file, and this one gets an arrow.
- Deletion is a normal edit: superseded facts are corrected or removed (note the correction only when the
  wrong fact was actively dangerous).
- Unfinished documentation goes to `<ctx>/INDEX.md` § Not yet documented — never into a topic file as a
  placeholder paragraph.

## Size budgets
| Unit | Budget | On overflow |
|---|---|---|
| Context file | ~400 lines | split by topic; the index gets one row per new file |
| Section | ~40 lines | split it or move it to a better file |
| `<ctx>/INDEX.md` § Quick facts | ≤ 10 bullets, ≤ 2 lines each | move the detail to its topic file, keep the pointer |
| `<ctx>/map/file-map.md` § Source files row | one line | the explanation belongs in the context file it points to |
| `TODO: verify` markers | ≤ 5 per file | verify or delete the oldest on sight |
| Files per `<ctx>` | ~25 | the topic split is wrong: merge neighbours or group by subsystem |

Budgets are ceilings for *useful* content, not targets to fill. A shorter file that answers the question is
a success; a complete file nobody can read in one read is a failure.

## File anatomy
Every context file has the same shape. Spell a path relative to the file that names it: a file in a
subdirectory reaches a sibling folder with `../`, the way a shell would. The one exception is the rows of the
context map — they are read from the context root, because the map lists the whole context at once from the
folder the map itself sits in.

```
# <Title>
> Read when: <trigger phrases that should send you to this file>
<one-paragraph purpose: what this file owns and what it deliberately does not>
## <topic sections>
## Pitfalls
```

The `> Read when:` line is what makes the index skippable and grep useful: keep it accurate, keyword-rich
(symptom words, identifiers, file names, error texts), and update it when the file's scope changes. A file
whose trigger line is stale will not be found even when it holds the answer.

## Where to write
| Topic | File |
|---|---|
| Working discipline, boot sequence, search strategy, list of contexts (portable, one copy) | `<kb>/INDEX.md` |
| KB maintenance + formatting + size rules (portable, one copy) | `<kb>/rules/knowledge.md` |
| Portable conventions, per-KB decisions (portable, one copy) | `<kb>/rules/conventions.md` |
| A dev tool shared by several projects (ports, env, instances, generated files) | `<kb>/tools/<tool>.md` (portable, one copy) |
| Rules about the project's own sources: encoding, generated files, formatter, forbidden tools | `<ctx>/rules/<tool>.md` |
| Stack, directories, entry points, processes, data flows, environments | `<ctx>/project/overview.md` |
| Build / run / debug / DB commands | `<ctx>/project/commands.md` |
| Code style, errors, logging, naming, config, localization, access control | `<ctx>/project/conventions.md` |
| Debugger, inspection, crash capture | `<ctx>/project/debugging.md` |
| Rules of the system that must never break, cross-module | `<ctx>/domain/invariants.md` |
| What a caller sends and gets: endpoints, payloads, headers, status codes | `<ctx>/api/<name>.md` |
| Wire format, framing, on-the-wire encodings | `<ctx>/protocols/<name>.md` |
| One business module or subsystem | `<ctx>/domain/<module>.md` (create it) |
| Persisted data: tables, schema facts, computed columns, migrations | `<ctx>/data/tables.md` |
| How tests are structured, run and proven; how to add one | `<ctx>/testing/framework.md` |
| A second testing concern (macro/fixture library, a suite family, data state) | `<ctx>/testing/<area>.md` |
| The project-specific half of its dev environment | `<ctx>/tools/<tool>.md` |
| Every context file + its `Read when` trigger | `<ctx>/map/file-map.md` (**every context has exactly one**) |
| Source file → responsibility → which context file explains it | `<ctx>/map/file-map.md` § Source files |

Portable knowledge stays in `<kb>` and is linked from context files; it is never duplicated into `<ctx>`.
Project-specific rules (encodings, build tooling, a proprietary CLI) belong in `<ctx>/rules/` and
`<ctx>/tools/`. If a fact turns out to be portable after all, move it to `<kb>` and fix the links — do not
leave a copy in both.

## Choosing the file
1. Search `<ctx>/map/file-map.md` for the topic; if a row fits, write there, even if the section does not exist
   yet — create the section, not the file.
2. Grep the keyword across `<ctx>`: a hit in a `> Read when:` line means that file owns the topic; a hit in
   the body means the fact is already there. Correct it in place.
3. Only if no row fits, create a file: one topic, a name a grep would find, a row added to
   `<ctx>/map/file-map.md` in the same commit.
4. A protocol or tool owned by one project is documented **in that project's context**; a consumer in another
   context links to that section and records only its own side.

## How to write
- KB language: `conventions.md` § Decide once per KB.
- Short sections with headings; tables for mappings; fenced code for exact snippets.
- Cite sources: repo-relative path plus the function or section name.
- Paste at most 5-15 lines of code — only the instructive part. Prefer a table of names to a code dump.
- Phrasing: imperative and conditional ("do X", "when Y, Z happens"), not narrative ("we looked and found").
- **One canonical home per fact.** Other files link to it, never copy it.
- **Read the section you are about to change, not just grep it.** If the fact is there, correct it in place
  and say so; never quote a rule (a limit, a flag, a path) from memory
  (`../INDEX.md` § Read before you act).
- Never delete knowledge you have not proven wrong; correct it in place and note the correction.
- Keep `<ctx>/map/file-map.md` in sync — it is the only file listing of a context: every context file has exactly
  one row with its trigger; every source file you learned about gets a line.

## Staleness
- A volatile fact is marked `verified <date>`; stable facts get no date.
- `TODO: verify <what>` is the only allowed uncertainty marker, and it is a debt: the next agent in that
  file verifies it or deletes it (budget: § Size budgets).
- When the code and the context disagree, the code wins — correct the context in the same session. A fact
  nobody re-checked is a fact that quietly became wrong.
- A whole file that smells stale is re-verified in one pass; never leave two versions of a fact on the
  assumption that one of them is right.
- Split by **question the agent arrives with**, not by code directory. If two questions are always asked
  together, they belong in one file.
- A file must be answerable in one read: purpose, where it happens, how, and what breaks silently.
- `project/` = the mechanics of working here; `domain/` = how the system behaves; `api/` + `protocols/` = the
  contracts; `data/` = what persists; `testing/` = how to be sure; `rules/` + `tools/` = how to touch the
  sources and the environment.
- Cross-cutting facts that several modules must obey go to `<ctx>/domain/invariants.md`; each module file
  links to it rather than restating them.
- Two files disagreeing is worse than a gap: when you notice, merge into the canonical one and leave an
  arrow in the other.

## Checking
After any batch of edits run `python3 <kb>/scripts/kb_check.py [kb-root]` (silent + exit 0 = clean;
otherwise it prints `file:line: problem` lines and exits 1; the default root is the directory above
`scripts/`). It audits:
- every doc reference in backticks resolves — tried relative to the referencing file, then to `<ctx>`, then
  to `<kb>`, and a bare `README.md` against the checkout registered for that context in `../INDEX.md`;
- every `§ Heading` reference names a heading that exists in the target (a reference to the current file is
  allowed; the nearest preceding doc wins);
- `<ctx>/map/file-map.md` § Context files has exactly one row per context file — no missing file, no missing
  row, no duplicate row;
- every `*-context` directory is registered in `../INDEX.md` § Contexts in this KB;
- every context file carries the `> Read when:` trigger on its second line;
- no broken markdown table row (a line that starts with `|` must end with `|`);
- no duplicated word (`the the`) — the usual scar of a hand-joined sentence.

Fix the KB when it complains; change the checker only when it is provably wrong. Then **commit `<kb>`** — it
is the only repository you commit in (`../INDEX.md` § Version control); never leave knowledge uncommitted.

The checker is plain UTF-8 Python 3, stdlib only, with no configuration beyond the root argument, so it is
safe to extend — keep it silent on success. Placeholders written as `<something>` are ignored by it on
purpose, so a template stays clean until it is filled in.