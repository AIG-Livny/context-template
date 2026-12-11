#!/usr/bin/env bash
# install.sh — the only supported way to build, wire and merge contexts in this KB.
# See `./install.sh help`.
set -euo pipefail

KB="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TPL="$KB/project-context-template"
CTX=""; TITLE=""; REPO=""; ABOUT=""; FORCE=0

step() { printf '\n\033[1m[%s]\033[0m %s\n' "$1" "$2"; }
die()  { printf '\033[31merror:\033[0m %s\n' "$1" >&2; exit 1; }
run()  { printf '  + %s\n' "$*"; "$@"; }
esc()  { printf '%s' "$1" | sed -e 's/[&|]/\\&/g'; }      # escape for a sed replacement
abs()  { local p="${1/#\~/$HOME}"; printf '%s' "$(cd -- "$p" 2>/dev/null && pwd || printf '%s' "$p")"; }

usage() {
  cat <<'USAGE'
install.sh — build, wire and merge contexts in this knowledge base. Every path it writes is derived from
its own location, so the KB can live anywhere; re-run it after moving the KB to rewrite what it stored.

  ./install.sh single <name> [--repo <path>] [--agents]     one project, one KB: name the KB + its context
  ./install.sh kb <Title>                                   name this KB and make it a git repository
  ./install.sh new <name> [options]                         add a project context to this KB
  ./install.sh import <src> [--into <kb>] [options]         bring an existing context or whole KB in here
  ./install.sh check [name]                                 validate + list what is still to fill
  ./install.sh help

Options for `new` / `single`:
  --repo <path>     checkout of the project (recorded in the context, in INDEX.md and in AGENTS.md)
  --title <text>    display name used in the file titles            (default: <name>)
  --about <text>    one line for the context list in INDEX.md       (default: asked, or TODO)
  --agents          write the context directive into <repo>/AGENTS.md
  --force           re-substitute placeholders / re-register / replace an existing AGENTS.md directive

Options for `import` (src = a `*-context` directory, or a KB root — then every context inside it is moved):
  --into <kb>       destination KB (default: the KB this script is in)
  --name <name>     new project name when the directory is renamed
  --force           overwrite a destination context of the same name

What it writes:  <name>-context/  (a copy of project-context-template/, never the other way round), one row
in INDEX.md § Contexts in this KB, and the directive in <repo>/AGENTS.md. It never commits anything, never
overwrites filled content, and installs nothing into the project repo except that one block.
USAGE
}

need_kb()  { [ -f "$KB/INDEX.md" ] && [ -d "$TPL" ] || die "run this from a KB root (a copy of the template)"; }
need_kb2() { [ -f "$1/INDEX.md" ] || die "no INDEX.md in $1 — not a KB root"; }

ask() {  # ask <prompt> <default>
  local prompt="$1" def="${2:-}" reply=""
  if [ ! -t 0 ]; then printf '%s' "$def"; return; fi
  printf '  %s' "$prompt"; [ -n "$def" ] && printf ' [%s]' "$def"
  printf ': '; IFS= read -r reply || true
  printf '%s' "${reply:-$def}"
}

# ------------------------------------------------------------------ naming the KB
do_kb() {
  local title="${1:-}"
  [ -n "$title" ] || die "usage: ./install.sh kb <Title>"
  step "1/2" "naming the KB: $title"
  local f="$KB/INDEX.md" tmp; tmp="$(mktemp)"
  sed -e "s|^# <kb name> — Index|# $title — Index|" "$f" > "$tmp" && cat "$tmp" > "$f" && rm -f "$tmp"
  if grep -qF "# $title — Index" "$f"; then printf '  INDEX.md title is set\n'
  else printf '  note: the title was set before — left as it is\n'; fi
  step "2/2" "git"
  if [ -d "$KB/.git" ]; then printf '  already a git repository: %s\n' "$KB"
  else
    run git -C "$KB" init
    printf '  commit the skeleton:  git -C "%s" add -A && git -C "%s" commit -m "KB skeleton"\n' "$KB" "$KB"
  fi
}

# ------------------------------------------------------------------ creating a context
sub_dir() {  # replaces the placeholders this script is able to know
  local dir="$1" f
  while IFS= read -r -d '' f; do
    local tmp; tmp="$(mktemp)"
    {
      printf 's|<name>-context|%s|g\n' "$(esc "$CTX")"
      printf 's|<project>|%s|g\n'      "$(esc "$TITLE")"
      [ -n "$REPO" ] && printf 's|<repo>|%s|g\n' "$(esc "$REPO")"
    } > "$tmp.c"
    sed -f "$tmp.c" "$f" > "$tmp.o" && cat "$tmp.o" > "$f"
    rm -f "$tmp" "$tmp.c" "$tmp.o"
  done < <(find "$dir" -name '*.md' -print0)
}

register_in_index() {  # CTX ABOUT REPO
  local target="${1:-$KB/INDEX.md}"
  CTX="$CTX" ABOUT="$ABOUT" REPO="${REPO:--}" TARGET="$target" python3 - <<'PY'
import os, re, sys
p = os.environ["TARGET"]
ctx, about, repo = os.environ["CTX"], os.environ["ABOUT"], os.environ["REPO"]
row = f"| `{ctx}/` | {about} | `{repo}` |"
lines = open(p, encoding="utf-8").read().split("\n")
if any(l.startswith("|") and f"`{ctx}/`" in l for l in lines):
    print(f"  `{ctx}/` is already in the context list"); raise SystemExit
start = next((i for i, l in enumerate(lines) if re.match(r"^#{1,6}\s+Contexts in this KB", l)), None)
if start is None:
    sys.exit("error: no 'Contexts in this KB' section in " + p)
end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("#")), len(lines))
rows = [i for i in range(start, end) if lines[i].startswith("|")]
if not rows:
    sys.exit("error: the Contexts table has no rows to extend")
last = rows[-1]
if "one line: what this project is" in lines[last]:      # the unfilled example row of the template
    lines[last] = row
else:
    lines.insert(last + 1, row)
open(p, "w", encoding="utf-8").write("\n".join(lines))
print(f"  registered `{ctx}/` (repo {repo})")
PY
}

# the AGENTS.md block: written once, then replaced only between its two markers
write_agents() {
  local repo_dir="$1" f block marker end_marker tmp
  [ -d "$repo_dir" ] || die "--repo points to no directory: $repo_dir"
  f="$repo_dir/AGENTS.md"
  marker="<!-- context: $CTX -->"; end_marker="<!-- /context: $CTX -->"
  block="$KB/snippets/agents-block.md"
  [ -f "$block" ] || die "no $block — the text the installer writes is missing"
  if [ -f "$f" ] && grep -qF "$marker" "$f" && [ "$FORCE" != 1 ]; then
    printf '  %s already has the %s directive (--force rewrites it between its markers)\n' "$f" "$CTX"; return
  fi
  tmp="$(mktemp)"
  sed -n '/^```markdown$/,/^```$/p' "$block" | sed '1d;$d' \
    | sed -e "s|@KB@|$(esc "$KB")|g" -e "s|@CTX@|$(esc "$CTX")|g" \
          -e "s|@PROJECT@|$(esc "$TITLE")|g" -e "s|@REPO@|$(esc "$repo_dir")|g" > "$tmp"
  CTX_MARK="$marker" CTX_END="$end_marker" BLOCK_FILE="$tmp" TARGET="$f" python3 - <<'PY'
import os, sys
p, m, e = os.environ["TARGET"], os.environ["CTX_MARK"], os.environ["CTX_END"]
block = open(os.environ["BLOCK_FILE"], encoding="utf-8").read().rstrip("\n")
if not block.endswith(e):
    sys.exit("error: the block template does not end with its end marker")
if not os.path.isfile(p):
    open(p, "w", encoding="utf-8").write(block + "\n"); print(f"  wrote {p}"); raise SystemExit
txt = open(p, encoding="utf-8").read()
i = txt.find(m)
if i == -1:
    open(p, "w", encoding="utf-8").write(txt.rstrip("\n") + "\n\n---\n\n" + block + "\n")
    print("  appended the directive to " + p)
elif txt.find(e, i) == -1:
    sys.exit(f"error: {p} has the start marker without the end marker — move the directive between two markers by hand")
else:
    j = txt.find(e, i) + len(e)
    open(p, "w", encoding="utf-8").write(txt[:i] + block + txt[j:])
    print("  rewrote the directive between its markers in " + p)
PY
  rm -f "$tmp"
  printf '  commit it in the project repo — that is the human'"'"'s step, not yours\n'
}

parse_new_args() {  # fills REPO TITLE ABOUT AGENTS from "$@"
  AGENTS=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --repo)   REPO="${2:-}"; shift 2 ;;
      --title)  TITLE="${2:-}"; shift 2 ;;
      --about)  ABOUT="${2:-}"; shift 2 ;;
      --agents) AGENTS=1; shift ;;
      --force)  FORCE=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [ -n "$REPO" ] && REPO="$(abs "$REPO")"
  TITLE="${TITLE:-$NAME}"
  [ "$AGENTS" = 1 ] && [ -z "$REPO" ] && die "--agents needs --repo"
  [ -z "$ABOUT" ] && ABOUT="$(ask "one line for INDEX.md: what is $NAME and who calls it" "TODO: describe $NAME")"
  [ -z "$REPO" ]  && REPO="$(ask "path of the $NAME checkout (Enter to skip)" "")"
  [ "$AGENTS" = 1 ] && [ -z "$REPO" ] && die "--agents needs a repo path"
  return 0
}

create_context() {  # NAME + parsed options -> <name>-context, registered, wired
  CTX="$NAME-context"; SRC="$KB/$CTX"
  if [ -d "$SRC" ] && [ "$FORCE" != 1 ]; then
    die "$CTX/ already exists — --force re-substitutes its placeholders and re-registers it"
  fi
  step "1/6" "copy the template -> $CTX/"
  if [ -d "$SRC" ]; then printf '  exists: files kept, placeholders re-substituted\n'
  else run cp -r "$TPL" "$SRC"; fi

  step "2/6" "substituting placeholders (project=$TITLE, repo=${REPO:-<repo>})"
  sub_dir "$SRC"
  printf '  %s files updated\n' "$(find "$SRC" -name '*.md' | wc -l | tr -d ' ')"

  step "3/6" "registering the context in INDEX.md"
  register_in_index

  step "4/6" "shared vs project-specific tooling"
  if find "$KB/tools" -name '*.md' ! -name 'README.md' 2>/dev/null | grep -q .; then
    printf '  shared tool docs exist in tools/ — %s/tools/ keeps only what differs here\n' "$CTX"
  else
    printf '  no shared tool documented; when a second project uses the same tooling, move that half up to tools/\n'
  fi

  step "5/6" "project repo wiring"
  if [ "$AGENTS" = 1 ]; then write_agents "$REPO"
  elif [ -n "$REPO" ]; then printf '  %s/AGENTS.md not touched (add --agents to write it)\n' "$REPO"
  else printf '  no repo given: the context still says <repo> — re-run with --repo <path> --force\n'
  fi

  step "6/6" "validating"
  if python3 "$KB/scripts/kb_check.py" "$KB"; then printf '  kb_check: clean\n'
  else printf '  kb_check reported the problems above — fix them before committing\n'; fi

  local left
  left="$(grep -rc 'TODO: fill' --include='*.md' "$SRC" 2>/dev/null | awk -F: '{s+=$2} END{print s+0}')"
  printf '\n\033[1m%s created. Next:\033[0m\n' "$CTX"
  printf '  1. %s/_INIT.md lists the remaining steps — work through it, then delete it.\n' "$SRC"
  printf '  2. Fill the %s "TODO: fill" markers; prove each fact from the code or leave it out.\n' "$left"
  printf '  3. Re-check:  ./install.sh check %s\n' "$NAME"
  printf '  4. Commit:    git -C "%s" add -A && git -C "%s" commit -m "add %s context"\n' "$KB" "$KB" "$NAME"
  printf '\n  Start every task in the project with:\n      Read %s/%s/INDEX.md and follow it. Task: ...\n' "$KB" "$CTX"
}

do_new() {
  need_kb
  NAME="${1:-}"; shift || true
  [ -n "$NAME" ] || die "usage: ./install.sh new <name> [--repo <path>] [--agents]"
  printf '%s' "$NAME" | grep -Eq '^[a-z0-9][a-z0-9._-]*$' \
    || die "the name must be lowercase kebab-case (letters, digits, dot, dash): got '$NAME'"
  parse_new_args "$@"
  create_context
}

do_single() {  # one project, one KB: kb + new, in the right order
  need_kb
  NAME="${1:-}"; shift || true
  [ -n "$NAME" ] || die "usage: ./install.sh single <name> [--repo <path>] [--agents]"
  printf '%s' "$NAME" | grep -Eq '^[a-z0-9][a-z0-9._-]*$' \
    || die "the name must be lowercase kebab-case: got '$NAME'"
  local n; n="$(find "$KB" -mindepth 1 -maxdepth 1 -type d -name '*-context' | wc -l | tr -d ' ')"
  [ "$n" = 0 ] || printf '\033[33mnote:\033[0m this KB already has %s context(s) — `new` is what you want then\n' "$n"
  parse_new_args "$@"
  do_kb "${TITLE:-$NAME}"
  printf '\n'
  create_context
  printf '\n  One project, one KB: the layout stays the same as a multi-project KB, so adding a second\n'
  printf '  project later is just ./install.sh new <other> --repo <path> --agents — nothing in this context\n'
  printf '  has to move, and the prompt you use every day does not change.\n'
}

# ------------------------------------------------------------------ import / merge
do_import() {
  local src="${1:-}"; shift || true
  [ -n "$src" ] || die "usage: ./install.sh import <context-or-kb> [--into <kb>] [--name <name>] [--force]"
  src="$(abs "$src")"
  [ -d "$src" ] || die "no such directory: $src"
  local DEST="$KB" NEWNAME=""
  FORCE=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --into) DEST="$(abs "${2:-}")"; shift 2 ;;
      --name) NEWNAME="${2:-}"; shift 2 ;;
      --force) FORCE=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  need_kb2 "$DEST"
  [ "$DEST" = "$KB" ] || printf '  destination KB: %s\n' "$DEST"

  # what is the source: a KB root, or one context directory?
  local -a import_ctx=()
  local root_tools=""
  if find "$src" -mindepth 1 -maxdepth 1 -type d -name '*-context' | grep -q .; then
    step "1/5" "source is a KB root — importing every context inside it"
    while IFS= read -r d; do import_ctx+=("$d"); done < <(find "$src" -mindepth 1 -maxdepth 1 -type d -name '*-context' | sort)
    root_tools="$src/tools"
    printf '  %s\n' "${import_ctx[@]##*/}"
  elif [ -f "$src/INDEX.md" ]; then
    step "1/5" "source is one context — importing it"
    import_ctx=("$src")
    printf '  %s\n' "${src##*/}"
  else
    die "$src is neither a KB root (no *-context inside) nor a context (no INDEX.md)"
  fi

  step "2/5" "copying into $DEST"
  local d name dest single_ctx=1
  [ "${#import_ctx[@]}" -eq 1 ] || { [ -z "$NEWNAME" ] || printf '\033[33mnote:\033[0m --name applies to a single context, ignoring it\n'; NEWNAME=""; }
  for d in "${import_ctx[@]}"; do
    name="${d##*/}"
    [ -z "$NEWNAME" ] || name="$NEWNAME-context"
    case "$name" in *-context) : ;; *) name="$name-context" ;; esac
    dest="$DEST/$name"
    if [ -e "$dest" ]; then
      [ "$FORCE" = 1 ] || die "$name already exists in $DEST — --name <other> or --force to replace it"
      run rm -rf "$dest"
    fi
    run cp -r "$d" "$dest"
    if [ -n "$NEWNAME" ]; then find "$dest" -name '*.md' -exec sed -i "s|${d##*/}|$name|g" {} +; fi
    printf '  %s/ ready\n' "$name"
  done

  step "3/5" "registering each imported context"
  local info
  for d in "${import_ctx[@]}"; do
    name="${d##*/}"
    [ -z "$NEWNAME" ] || name="$NEWNAME-context"
    case "$name" in *-context) : ;; *) name="$name-context" ;; esac
    CTX="$name"
    info="$(SRC_INDEX="$d/INDEX.md" SRC_PARENT="$(dirname "$d")/INDEX.md" CTX="$name" SRC_CTX="${d##*/}" python3 - <<'PY'
import os, re
ctx, src_ctx = os.environ["CTX"], os.environ["SRC_CTX"]
about = repo = ""
names = {ctx, src_ctx}                        # --name renames the directory
own = open(os.environ["SRC_INDEX"], encoding="utf-8").read() if os.path.isfile(os.environ["SRC_INDEX"]) else ""
for p in (os.environ["SRC_PARENT"], os.environ["SRC_INDEX"]):   # the source KB's table wins
    if not os.path.isfile(p):
        continue
    m = re.search(r"^#{1,6}\s+Contexts in this KB\s*$(.*?)(?=^#{1,6}\s|\Z)",
                  open(p, encoding="utf-8").read(), re.M | re.S)
    if not m:
        continue
    for line in m.group(1).splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if cells and cells[0].strip("`").rstrip("/") in names:
            about = " ".join(cells[1].split()) if len(cells) > 1 else ""
            repo = cells[2].strip("`") if len(cells) > 2 else ""
            break
    if about or repo:
        break
if not repo:                                    # a lone context: its own INDEX.md names the checkout
    r = re.search(r"repo `([^`]+)`", own)
    repo = r.group(1) if r else ""
print(about + "\t" + repo)
PY
)" || true
    ABOUT="${info%%	*}"
    REPO="${info##*	}"
    ABOUT="${ABOUT:-TODO: describe $name}"
    REPO="${REPO:--}"
    register_in_index "$DEST/INDEX.md"
  done

  step "4/5" "shared tool docs"
  if [ -n "$root_tools" ] && [ -d "$root_tools" ]; then
    local t
    for t in "$root_tools"/*.md; do
      [ -e "$t" ] || continue
      [ "${t##*/}" = "README.md" ] && continue
      if [ -e "$DEST/tools/${t##*/}" ]; then
        printf '  keep both by hand: %s and the imported copy describe the same tool — merge them\n' "tools/${t##*/}"
      else
        run cp "$t" "$DEST/tools/"
      fi
    done
  else
    printf '  nothing shared to copy (one context, its tool docs stay inside %s/tools/)\n' "${import_ctx[0]##*/}"
  fi

  step "5/5" "validating the destination"
  if python3 "$KB/scripts/kb_check.py" "$DEST"; then printf '  kb_check: clean\n'
  else printf '  kb_check reported the problems above — fix them before committing\n'; fi

  printf '\n\033[1mImported into %s. Three things to check by hand:\033[0m\n' "$DEST"
  printf '  1. rules/conventions.md § Decide once per KB — two KBs can disagree (documentation language,\n'
  printf '     tool output, commit policy). One KB answers each question, so pick one answer here.\n'
  printf '  2. Tooling now used by 2+ projects: write it once in tools/<tool>.md and leave only the\n'
  printf '     per-project half in <ctx>/tools/. If the same tool has two docs, merge them.\n'
  printf '  3. Facts that turned out to be portable belong in this root, not in two contexts.\n'
  printf '\n  Re-point each imported project repo at the new path:\n'
  printf '      ./install.sh new <name> --repo <path> --agents --force\n'
  printf '  Then:  git -C "%s" add -A && git -C "%s" commit -m "import contexts from %s"\n' "$DEST" "$DEST" "${src##*/}"
}

# ------------------------------------------------------------------ check
do_check() {
  need_kb
  local only="${1:-}" scope="$KB"
  if [ -n "$only" ]; then
    [ -d "$KB/$only-context" ] || die "no $only-context in $KB"
    scope="$KB/$only-context"
  fi
  step "1/2" "validator"
  python3 "$KB/scripts/kb_check.py" "$KB" && printf '  clean\n' || die "fix the problems above"
  step "2/2" "unfilled spots in ${scope#$KB/}"
  local hits
  hits="$(grep -rn 'TODO: fill\|<project>\|<repo>\|<kb name>\|<shared tool>\|<tool>' --include='*.md' "$scope" \
           2>/dev/null | grep -v 'project-context-template/' || true)"
  if [ -z "$hits" ]; then printf '  none\n'
  else printf '%s\n' "$hits"; printf '\n  %s lines left\n' "$(printf '%s\n' "$hits" | wc -l | tr -d ' ')"; fi
}

case "${1:-help}" in
  single)      shift; do_single "$@" ;;
  kb)          shift; do_kb "$@" ;;
  new)         shift; do_new "$@" ;;
  import)      shift; do_import "$@" ;;
  check)       shift; do_check "$@" ;;
  help|-h|--help) usage ;;
  *) usage >&2; exit 1 ;;
esac