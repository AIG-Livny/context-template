# _template — an interface contract (`api/<name>.md`)

> Read when: you are deciding how to document one interface of this project. Copy me to `api/<name>.md`,
> fill it in, delete me if unused, and add a row to `../map/file-map.md`.

One file per interface the project exposes or consumes across a boundary a caller can see: an HTTP API, a
queue payload, a CLI surface, a file format another system reads. Split it when callers ask unrelated
questions; merge it when one question needs two files.

Deliberately **not** here: the internal design (that is `domain/`), the wire framing (that is `protocols/`),
the exhaustive schema — link the contract file or the generator instead of transcribing it.

```
# <Interface name>
> Read when: <paths, message names, error codes, header names, symptoms>

<one paragraph: what this interface is for, which single file is the authoritative contract, where the
generated models come from, and which list wins when the docs and the code disagree.>

## Endpoints / messages
| Path or message | Means | In | Out | Notes |
|---|---|---|---|---|
One line each: the verb, whether it is public / internal / debug, cached, idempotent.

## Contract rules
<versioning, adding and removing fields, defaults, nullability, compatibility promises.>

## Errors
| Condition | Status / code | Body or header |
|---|---|---|

## Headers / metadata
| Name | Set by | Meaning |
|---|---|---|

## Related
<the implementation files in `../map/file-map.md`, the converter between this contract and the internal model,
and the other project's context that owns the same contract on its side.>

## Pitfalls
- <a documented behaviour that differs from the implemented one, and which of them the client sees.>
```