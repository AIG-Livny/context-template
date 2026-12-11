# AGENTS.md directive — pointing a project repo at its context

> Read when: you add a project to the KB and want the agent to find the context without being told, or you
> want to change the wording of that directive.

## How to install it

```bash
./install.sh new <name> --repo <path-to-checkout> --agents
```

It appends the block from `agents-block.md` to `<repo>/AGENTS.md` with the real paths substituted, and refuses
to add a second copy of it. Several tools also read CLAUDE.md — make it a symlink to AGENTS.md rather than a
second file. Commit the project repo yourself: an agent working in that repo never commits there.

**The canonical text of the block is `agents-block.md`.** This file only explains it. Edit it there, then
re-run the installer with `--force` to refresh the existing repos.

Two rules decide the wording: the block is a **pointer**, never a summary — a fact duplicated from the
context drifts, and an agent that meets two answers trusts neither. And it must state the *order* of reading,
not just the folder: naming a directory is only useful when the file inside says what to read next.

## What each part is for
| Part | Why it is there |
|---|---|
| The three-step read order (KB `INDEX.md` → context `INDEX.md` → one row of the map) | makes "read `<name>-context`, here is the task" complete — nothing else has to be explained |
| "one row, one file", "never read the whole context" | the biggest single defence against context blow-up |
| "the code wins, correct the context" | keeps the KB from freezing into a description of the past |
| `rules/` before editing sources | a wrong tool corrupts files silently; the pointer is cheap, the mistake is not |
| Commit ban in the repo + a single commit target (the KB) | protects the project tree and keeps knowledge durable across sessions |
| The validator before a KB commit | a broken index is invisible until an agent wastes a session on it |
| The write-back gate | stops the KB from filling with session trivia |
| "name the files you changed in the report" | makes the update observable, so an agent that skipped it is noticed |

## Minimal variant
For a repo whose agents are already told the drill elsewhere, three lines are enough — the paths are what
matters, and `install.sh` prints them:

```markdown
<!-- context: <name>-context -->
# <project> — agent directives
Context: `<KB>/<name>-context`. Read its `INDEX.md`, then one file from `map/file-map.md`, before you touch
code. Obey `<name>-context/rules/` before editing sources. Never commit in this repo; commit durable
findings into `<KB>` (after `scripts/kb_check.py` passes), never push.
```

## If your tool does not read AGENTS.md
Use `task-prompt.md` — the same contract as one line of the prompt.