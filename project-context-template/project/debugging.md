# <project> — Debugging

> Read when: you need to inspect a running process, set a breakpoint, capture a crash, or dump an internal value.

<one paragraph: what actually works in this environment and what the practical target is. Write it as
"debugging here works like this", not as a hope: an agent that assumes an interactive debugger will burn the
whole session on it.>

## Environment facts (verified)
| Fact | Consequence |
|---|---|
| TODO: fill | e.g. ptrace restrictions, single-process test mode, debug symbols, startup cost of loading symbols |

## Process model
<what spawns what, and which process a breakpoint must be set in. Include how the test runner starts the
program, because debugging usually bypasses the runner.>

## Methods
### 1. <the primary method — usually an interactive session in a terminal multiplexer>
```bash
TODO: fill — the exact commands, one step per call
```
### 2. <the batch method — scripted, deterministic, best for evidence>
```bash
TODO: fill — a script written to a file, run, and where the output lands
```
### 3. <remote / GUI, only if it is actually usable here>

## Useful anchors
| Where | Why |
|---|---|
| TODO: fill | the function every request passes through, the dispatcher, the last point before the data is lost |

## Helpers on PATH / in the repo
| Helper | What it adds |
|---|---|
| TODO: fill | the custom commands, pretty-printers and their limitations |

## Cleanup (mandatory)
<what must be killed after a session and how to check nothing was left behind. A stopped inferior blocks the
next run and looks like a hang.>

## Pitfalls
- TODO: fill — commands that are unsupported by this debugger version, files the inferior writes under a
  different name than usual, output truncation, an init script that fails silently and kills everything
  defined after it.