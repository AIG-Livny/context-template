# AGENTS.md block — the text `install.sh --agents` writes into a project repo

> Read when: you want to add the read-first directive to a project repo by hand, or to change its wording.

`install.sh new <name> --repo <path> --agents` extracts the fenced block below, substitutes the
placeholders and appends it to `<repo>/AGENTS.md` (it refuses to duplicate an existing block). Placeholders:
`@KB@` = absolute path of the KB root, `@CTX@` = this project's context directory, `@PROJECT@` = display
name, `@REPO@` = absolute path of the checkout.

Edit the block here, not in a project: every future `--agents` run picks the change up. Existing repos are
updated by hand or by `install.sh new <name> --repo <path> --agents --force`.

```markdown
<!-- context: @CTX@ -->
# @PROJECT@ — agent directives

## Context: where the knowledge lives
`@KB@/@CTX@` — the knowledge base for this project.
The code is the source of truth about behaviour; the context is the source of truth about rules,
invariants, ownership, the environment and the traps. When they disagree, the code wins and you
correct the context in the same session.

Before working (not after, not "if needed"):
1. `@KB@/INDEX.md` — boot sequence + working discipline. Once per session.
2. `@KB@/@CTX@/INDEX.md` — quick facts + what is not documented yet.
3. `@KB@/@CTX@/map/file-map.md` → choose **one** row → read that one file.
Follow a link inside that file only when the task needs a second domain. Never read the whole context
directory, and never grep it instead of using the index.

Before reading or editing sources, obey `@KB@/@CTX@/rules/` — encoding, generated files, and the tools
you must not use on them.

## Hard rules in this repo
- **Never commit here.** Finish, show the diff, stop. Committing and pushing are the human's steps.
- The only repository you commit in is `@KB@` (the KB); you never push it either.
- The KB's own validator must pass before such a commit: `python3 @KB@/scripts/kb_check.py`.

## After the task: write back what you learned
1. Gate: durable, verified, and it would save the next session time
   (`@KB@/rules/knowledge.md` § What counts as knowledge). Task notes and chronology are not
   knowledge — do not write them.
2. Write into the file the index already assigns; add a section rather than a file. A new file needs a
   row in `@KB@/@CTX@/map/file-map.md` in the same change.
3. Validate, then commit the KB — small, focused, one topic per commit.
4. In your report, name the files and sections you changed, or say "nothing durable learned".
<!-- /context: @CTX@ -->
```

The two HTML comments delimit the block: `install.sh … --agents --force` rewrites only what is between
them, so a moved KB can be re-pointed without touching anything a human wrote in the same file.