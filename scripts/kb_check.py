#!/usr/bin/env python3
"""KB audit (`<kb>/scripts/kb_check.py`).

Two shapes: a complex keeps one `<name>-context/` per project under a root holding the shared discipline;
a one-project KB has no wrapper — its context files (map/, project/, domain/, …) sit in the KB folder, and
`map/file-map.md` there is what marks the shape. The KB's own docs (`rules/knowledge.md`, `rules/conventions.md`,
`scripts/`, `snippets/`, `AGENTS.md`) are machinery, never context files.

  1. every `*.md` reference in a context file resolves (KB-relative, ctx-relative, repo README, ~ path);
  2. every `§ Heading` reference matches a real heading in the target file;
  3. `<ctx>/map/file-map.md` § Context files lists every context file exactly once;
  4. every `*-context` directory is registered in `INDEX.md` § Contexts in this KB;
  5. every knowledge file carries the `> Read when:` trigger as its second line;
  6. no broken markdown table row (a line starting with `|` must end with `|`);
  7. no duplicated word (`the the`, `of of`) introduced by an edit; grammatical repeats that are
     legitimate ("that that") are in OK_REPEATS.

Usage: kb_check.py [kb-root]     silent + exit 0 = clean, prints the problems + exit 1 otherwise.
Defaults to the directory above scripts/. Placeholders written as <something> and fenced code blocks are
ignored on purpose, so a template stays clean until it is filled in.
"""
import os, re, sys, glob

KB = os.path.abspath(os.path.expanduser(sys.argv[1] if len(sys.argv) > 1
                                       else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
if not os.path.isdir(KB):
    sys.exit(f"KB root does not exist: {KB}")

problems = []

# repeated words that are grammatical in English prose — rephrasing them would be wrong
OK_REPEATS = {"that that", "had had", "has has", "very very", "so so", "will will", "can can"}

CTXES = sorted(os.path.basename(d) for d in glob.glob(os.path.join(KB, '*-context'))
               if os.path.isfile(os.path.join(d, 'INDEX.md')))
FLAT = os.path.isfile(os.path.join(KB, 'map', 'file-map.md'))   # one project: the KB folder IS the context
if not CTXES and not FLAT:
    sys.exit(f"{KB}: neither a complex (no *-context/ with an INDEX.md) nor a one-project KB "
             f"(no map/file-map.md) — build it with <template>/create.sh")

# the KB's own machinery: in a one-project KB it shares the folder with the context files and is not mapped
MACH_DIRS = ('.git', 'scripts', 'snippets', 'project-context-template')
MACH_FILES = ('README.md', 'AGENTS.md')
SHARED_RULES = ('rules/knowledge.md', 'rules/conventions.md')

def is_machinery(rel):
    return rel.split(os.sep)[0] in MACH_DIRS or os.path.basename(rel) in MACH_FILES or rel in SHARED_RULES

files = [f for f in sorted(glob.glob(KB + '/**/*.md', recursive=True)) if '/.git/' not in f]
if not files:
    sys.exit(f"no markdown files under {KB} — wrong root?")

def headings_of(f):
    return [re.sub(r'[`*]', '', m.group(1)).strip()
            for m in (re.match(r'^#{1,6}\s+(.*?)\s*$', l) for l in open(f, encoding='utf-8')) if m]
HEAD = {f: headings_of(f) for f in files}

def contexts_table():
    """{context dir: repo path} from `INDEX.md` § Contexts in this KB (rows with <placeholders> skipped)."""
    root = os.path.join(KB, 'INDEX.md')
    if not os.path.isfile(root):
        return {}
    m = re.search(r'^#{1,6}\s+Contexts in this KB\s*$(.*?)(?=^#{1,6}\s|\Z)',
                  open(root, encoding='utf-8').read(), re.M | re.S)
    if not m:
        return {}
    out = {}
    for line in m.group(1).splitlines():
        if not line.startswith('|') or '<' in line:
            continue
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        nm = re.match(r'`([^`]+?)/?`', cells[0]) if cells else None
        if not nm or not nm.group(1).endswith('-context'):
            continue
        repo = ''
        if len(cells) > 2:
            r = re.match(r'`([^`]+)`', cells[2])
            repo = r.group(1) if r else ''
        out[nm.group(1)] = repo
    return out

REPO = contexts_table()
for c in CTXES:
    if c not in REPO:
        problems.append(f'{c}: not registered in INDEX.md § Contexts in this KB')

def ctx_of(path):
    """The context a file belongs to: its first-level directory, when that directory is a context root."""
    top = os.path.relpath(path, KB).split(os.sep)[0]
    return top if os.path.isfile(os.path.join(KB, top, 'INDEX.md')) else ''

def keys(s):
    """Normalized candidate spellings of a heading or of a heading reference."""
    s = re.sub(r'[`*"\u2026]', ' ', s)
    s = re.split(r'[\u2014\u2013]| -{2,} ', s)[0]
    full = re.sub(r'\s+', ' ', s).strip(' .:;,').lower()
    nopar = re.sub(r'\(.*?\)', ' ', full)
    nopar = re.sub(r'\s+', ' ', nopar).strip(' .:;,')
    out = set()
    for v in (full, nopar):
        out.add(v)
        out.update(x.strip(' .:;,') for x in v.split(':'))
    return {o for o in out if len(o) >= 2}

def matches(ref, hs):
    """True when the reference names a heading: exact, shorter-than-heading, or running on past it."""
    for k in keys(ref):
        for h in hs:
            w = k.split()
            if (k == h or h.startswith(k + ' ') or h.startswith(k + ':') or h.startswith(k + ',') or
                k.startswith(h + ' ') or h in k.split() or k in h.split() or
                (len(k) > 8 and (k in h or h in k)) or
                any(' '.join(w[:n]) == h for n in range(len(w), 0, -1))):
                return True
    return False

def repo_side(r, base):
    """True when a reference points outside the KB: a bare `README.md` is the project repo's own README,
    and any path that leaves the KB is a checkout the KB cannot guarantee (absent, or without a README)."""
    if r == 'README.md' or r.startswith(('~', '/')):
        return True
    p = os.path.abspath(os.path.join(base, r))
    return not (p == KB or p.startswith(KB + os.sep))


def try_file(r, base, ctx):
    if r.startswith('~'):
        return [os.path.expanduser(r)]
    cands = [os.path.normpath(os.path.join(base, r))]
    if not r.startswith('/'):
        cands += [os.path.normpath(os.path.join(KB, ctx, r)) if ctx else None,
                  os.path.normpath(os.path.join(KB, r))]
        if r == 'README.md':                       # a bare README.md = the project repo's README
            for c in ([ctx] if ctx in REPO else list(REPO)):
                if REPO.get(c):
                    cands.append(os.path.join(os.path.expanduser(REPO[c]), 'README.md'))
    return [c for c in cands if c and os.path.exists(c)]

def ref_secs(line):
    """(doc, section) for `doc.md` § X, § X of `doc.md`, README § X and bare § X."""
    docs = [(m.start(), m.group(1)) for m in re.finditer(r'([A-Za-z0-9_.~/-]+\.md)', line)]
    out = []
    for m in re.finditer(r'§\s*([^|`\n]+?)(?=\s*(?:§|of\b|\||[),;:]|[—–])|[,;)]|$)', line):
        before = [(pos, d) for pos, d in docs if pos < m.start()]
        doc = before[-1][1] if before else ('README.md'
              if re.search(r'README\s*$', line[:m.start()]) else None)
        out.append((doc, m.group(1)))
    return out

def needs_trigger(rel):
    b = os.path.basename(rel)
    if b.startswith('_') or b in ('README.md', 'AGENTS.md'):
        return False
    if FLAT:
        return rel == 'INDEX.md' or not is_machinery(rel)
    return rel == 'INDEX.md' or rel.split(os.sep)[0] in CTXES + ['rules', 'tools', 'snippets']

for f in files:
    base, ctx, rel = os.path.dirname(f), ctx_of(f), os.path.relpath(f, KB)
    fence = False
    for ln, line in enumerate(open(f, encoding='utf-8'), 1):
        if line.lstrip().startswith('```'):
            fence = not fence
            continue
        if fence:
            continue
        if line.startswith('|') and not line.rstrip().endswith('|'):
            problems.append(f'{rel}:{ln}: broken table row (no closing "|")')
        dup = re.search(r'\b(\w{2,}?)[ \t]+\1\b', re.sub(r'`[^`]*`', '#', line), re.I)
        if dup and dup.group(0).lower() not in OK_REPEATS:    # "the the", "of of", "он он"
            problems.append(f'{rel}:{ln}: duplicated word "{dup.group(1)}"')
        if rel.endswith('map/file-map.md') and line.startswith('|'):
            continue                                   # the map lists source paths, not doc links
        for r in re.findall(r'`([^`"\s]+\.md)`|(?<![\w/`])((?:\.\./)+[\w./-]+\.md)', line):
            r = (r[0] or r[1]).strip('`')
            if '<' in r or '$' in r:
                continue
            if not try_file(r, base, ctx) and repo_side(r, base):
                continue                               # the project checkout is not ours to guarantee
            if not try_file(r, base, ctx):
                problems.append(f'{rel}:{ln}: missing file -> {r}')
        for doc, sec in ref_secs(line):
            if len(sec.strip()) < 3:
                continue
            tgt = (try_file(doc, base, ctx) or [None])[0] if doc else f
            if not tgt:
                continue
            hs = set()
            for h in (HEAD.get(tgt) or headings_of(tgt)):
                hs |= keys(h)
            if not matches(sec, hs):
                problems.append(f'{rel}:{ln}: no heading "{sec.strip()}"'
                                f'{f" in {doc}" if doc else " (same file)"}')

    if needs_trigger(rel):
        nz = [l for l in open(f, encoding='utf-8').read().splitlines() if l.strip()][:2]
        if len(nz) < 2 or not nz[1].lstrip().startswith('> Read when:'):
            problems.append(f'{rel}: "> Read when:" must be the second line (title first)')

units = [(c, os.path.join(KB, c)) for c in CTXES]
if FLAT:
    units.append(('.', KB))          # the root is audited as its own context

for ctx, d in units:
    label = '' if ctx == '.' else ctx + '/'
    here = '' if ctx == '.' else ctx
    mapf = os.path.join(d, 'map/file-map.md')
    if not os.path.isfile(mapf):
        problems.append(f'{label}no map/file-map.md — every context needs exactly one')
        continue
    txt = open(mapf, encoding='utf-8').read()
    if '## Context files' not in txt:
        problems.append(f'{label}map/file-map.md: no "## Context files" section')
        continue
    body = txt.split('## Context files', 1)[1].split('\n## ')[0]
    rows = [r for r in re.findall(r'^\|\s*`([^`]+\.md)`\s*\|', body, re.M) if '<' not in r]
    for r in rows:
        if not try_file(r, d, here):
            problems.append(f'{label}map/file-map.md: row without a file -> {r}')
    listed = {os.path.normpath(os.path.join(d, r)) for r in rows if not r.startswith('../')}
    on_disk = set()
    for r, sub, fs in os.walk(d):
        top = os.path.relpath(r, d).split(os.sep)[0]
        if top != '.' and top in MACH_DIRS:
            continue
        for x in fs:
            if not x.endswith('.md') or x.startswith('_'):
                continue
            full = os.path.normpath(os.path.join(r, x))
            prel = os.path.relpath(full, d).replace(os.sep, '/')
            if prel == 'INDEX.md' or prel.startswith('map/'):
                continue
            if ctx == '.' and is_machinery(prel):
                continue
            on_disk.add(full)
    for x in sorted(on_disk - listed):
        problems.append(f'{label}context file with no file-map row -> {os.path.relpath(x, d)}')
    for x in sorted({r for r in rows if rows.count(r) > 1}):
        problems.append(f'{label}duplicate file-map row -> {x}')

if problems:
    print('\n'.join(sorted(set(problems))))
    sys.exit(1)