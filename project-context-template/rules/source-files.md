# Source Files: Encoding, Generated Code, Editing Tools

> Read when: you are about to read, edit, generate or search the project's sources, or you wonder which tool is allowed on them.

The rules that decide **how** a source file may be touched. Getting one of them wrong corrupts files without
any error message, so this file is read before the first edit, not after the first broken diff.

Delete this file — and say so in `INDEX.md` § Quick facts — when none of the below applies: the sources are
plain UTF-8, nothing is generated, and the normal file tools are safe. A file like this one earns its place
only by holding a trap.

## Encoding
| Path | Encoding | How to read | How to edit |
|---|---|---|---|
| TODO: fill | | | |

- Which paths are the exception (a legacy tree, fixtures, logs) and which are plain UTF-8.
- The tool that must be used for the non-UTF-8 paths, with the exact commands: read a region, replace an
  exact block, insert by line number, search recursively. Copy-pasteable, with the working directory it
  expects.
- What is **forbidden**: built-in readers/editors on those paths, `iconv` round-trips over a directory,
  setting a git encoding option. Say what each one destroys.
- Where the same bytes are converted legitimately (a wire boundary, a log pipeline) so nobody "fixes" it.

## Generated and vendored code
| Path | Generated from | Regenerate with |
|---|---|---|
| TODO: fill | | |

- Never hand-edit a generated file: name the source of truth and the command that regenerates it.
- Whether the generated output is committed (then a contract change must land together with its
  regeneration) or rebuilt every time.
- Directories that are read-only in practice (`vendor/`, submodules): what to do instead.

## Formatting and hygiene
- Formatter, linter and the config they read; the command that applies them; whether it runs in CI.
- Line endings, trailing-newline and BOM rules; tabs vs spaces when the file already disagrees with itself.
- Which files must never be reformatted as a side effect of a change.

## Verifying an edit
1. Read back the changed region with the tool that understands the encoding — not with `git diff`, when the
   diff shows raw bytes.
2. Confirm no marker or placeholder of your own tooling survived in the file.
3. Rebuild before judging the result.

## Pitfalls
- TODO: fill — the failures that look like a code bug but are an encoding or a regeneration mistake.