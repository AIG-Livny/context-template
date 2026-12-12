# _template — a business module (`domain/<module>.md`)

> Read when: you are deciding how to document one module or subsystem. Copy me to `domain/<module>.md`,
> fill it in, delete me if unused, and add a row to `../map/file-map.md`.

One file per module: a business object, a subsystem, a flow that has a name in the team's language. The test
for a new file is "does the agent arrive here with its own question?" — if the question belongs to a
neighbouring module, write a row in that file and an arrow here.

Size discipline: a module file answers four questions and nothing else — **what the module is for, where it
happens, how it decides, what breaks silently**. Anything else is a link.

```
# <Module>
> Read when: <identifiers, table names, function names, symptoms the user reports>

<one paragraph: what this module produces and who consumes it; the one mental model that is not obvious
from the code.>

## Where it happens
| Piece | File / function |
|---|---|
| | the entry, the owner of the decision, the writer of the data |

## Rules and decisions
<the branch logic as rules, not as prose: "when X and not Y → Z". This is the section worth reading twice;
if the rules are exhaustive, they are in the code — document the surprising ones and the reason.>

## Data
<which tables or stores this module reads and writes, which columns matter and why, which values are
computed rather than stored. Link `../data/tables.md` for the schema itself.>

## States / lifecycle
<the states, the transitions that are legal, the terminal ones — as a table or a short list. Skip it when
there is no lifecycle.>

## Invariants
<only the ones local to this module; anything another module must respect goes to `invariants.md`.>

## Related
<adjacent modules, the contract it implements (`<up>api/…`), the cross-module rules it must obey.>

## Pitfalls
- <one line each: "X silently does Y — do Z".>
```