# Portable Conventions (project-agnostic)

> Read when: you write or change documentation here, a dev tool, a build/test script, or anything that
> prints to a console in any project of this KB.

Scope: the shared habits of this KB and of the tooling around it. Application code follows
`<ctx>/project/conventions.md`; never restyle or "translate" product code, its comments or its docs on your
own initiative.

## Decide once per KB
These are decisions, not facts. Fix them before the first context grows, then keep them stable: an agent
that meets two answers stops trusting either.

| Decision | Default here | Set it to |
|---|---|---|
| Language of the KB itself | English | `<…>` |
| Language of new code comments | whatever the file already uses | `<…>` |
| Console output of dev tools | English | `<…>` |
| Commit policy in `<kb>` / in project repos | commit here, never there, never push | `<…>` |
| Name of the shared dev tool | `tools/<shared tool>.md` | `<…>` |

Why these defaults: English KB text and English console output are locale-independent, greppable and
readable by CI and by any model; comments keep the language of the file because rewriting them is churn, not
information.

## Writing conventions for the KB
- Tables for mappings and enumerations, prose for causality, fenced code for exact snippets.
- `→` points at the file that explains something: a source-file row ending in `` `domain/<module>.md` ``
  means "read the details there". One arrow per row is enough.
- `§ Heading` references a section of the same file or of the linked file. The validator checks it: link
  sections that exist and name them exactly as written.
- `TODO: verify <what>` marks an unproven claim (budget: `rules/knowledge.md` § Staleness). `TODO: fill`
  marks template scaffolding and must not survive into a real context.
- Exact literals — commands, flags, paths, table and column names, error codes — in backticks, verbatim from
  the source.
- File names: `kebab-case`, one topic per file, in the directory assigned by
  `rules/knowledge.md` § Where to write.
- Dates are absolute (`2026-12-04`), never "recently" or "last sprint".

## Output language of tools
- **Everything a dev tool writes to the console is English**: help and usage, prompts, progress and status
  lines, error messages.
- **Code comments keep whatever language the file already uses** — this rule never asks to rewrite comments.
- The output of the product itself (service logs, API error texts) is a project decision, recorded in
  `<ctx>/project/conventions.md`, not here.

## Where to write a convention
| Scope | File |
|---|---|
| Portable (every project in this KB) | this file |
| One project's code style, errors, logging, localization, access control | `<ctx>/project/conventions.md` |
| One project's rules about its own sources (encoding, generated files, formatter) | `<ctx>/rules/<tool>.md` |
| A decision only one tool makes | `<ctx>/tools/<tool>.md` |

Related: `INDEX.md` § Version control (commit only in `<kb>`, never in a project repo, never push).