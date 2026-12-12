# <project> — Conventions

> Read when: writing or reviewing code in this repo: where a change goes, what to inherit, how errors and logs are shaped.

<one paragraph: the architecture in one sentence, plus the sentence "only the project-specific parts are
documented here" — anything a competent engineer of this stack would do by default is not a convention and
does not belong in this file.>

## Layer responsibilities
| Layer / directory | What lives there |
|---|---|
| TODO: fill | who may call whom, and where business logic is forbidden |

## Base classes and extension points
| Class / hook | Where | Use for |
|---|---|---|
| TODO: fill | | the thing to inherit or register instead of hand-writing |

## Adding a typical feature
<the numbered recipe for the change this project makes most often: which files are touched in which order,
including the registration steps that are easy to forget (route tables, manifests, build files, codegen).>

1. TODO: fill

## Error model
| Situation | Representation | Reaches the caller as |
|---|---|---|
| TODO: fill | | |

Which error kinds must never be collapsed into one another, and where the mapping happens.

## Logging and observability
- Which logger, which levels are compiled in, where the log actually lands (and in which encoding).
- The idiomatic temporary trace for diagnosis and how to remove it afterwards.

## Naming and generated code
- Naming patterns worth knowing: files, classes, test names, generated artifacts.
- Which files are generated and must be edited at their source instead — link `../rules/source-files.md`.

## Language in this repo (descriptive — do not "fix")
<what language comments, logs and user-visible texts use today. Record it so nobody "translates" it; the
portable rule for dev-tool output is `<up>../rules/conventions.md`.>

## Pitfalls
- TODO: fill — the conventions that break silently when ignored.