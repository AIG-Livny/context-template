# _template — a wire format (`protocols/<name>.md`)

> Read when: you are deciding whether this project needs a `protocols/` file. Copy me to
> `protocols/<name>.md`, fill it in, delete me if unused, and add a row to `../map/file-map.md`.

Create this only when bytes cross a boundary in a format the code has to obey exactly: a binary frame, a
legacy text protocol, a checksum, a fixed-width record, an envelope another system parses. Field-by-field
semantics of your own API belong in `api/`; here lives the **shape of the transport** and everything that
must be byte-exact.

If the format is owned by another project, document it **in that project's context** and link it from here:
one description, one owner. This file then holds only this side of the boundary.

```
# <Protocol name>
> Read when: you touch framing, offsets, encodings, checksums, timeouts of <protocol>

<one paragraph: what the protocol carries, who speaks it, who owns its definition, which file is the
authoritative description.>

## Framing
| Field | Width / offset | Meaning |
|---|---|---|
Byte-exact, with theendianness and the padding rules. Verify against the code, not against a comment.

## Encoding and integrity
<character set of the body, compression, checksum and how it is computed, escaping rules.>

## Envelope
<the common wrapper every message carries: identities, session, mode, tracing — and which fields the caller
supplies versus the transport filling in.>

## Timing
<connect and response deadlines, retry and idempotency expectations, what a timeout usually means here.>

## Code map
| Piece | File |
|---|---|

## Pitfalls
- <an offset that shifted with a version, an encoding that only appears at the boundary, a slow answer that
  is normal and not a bug.>
```