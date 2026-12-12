#!/usr/bin/env bash
# create.sh — builds and maintains knowledge bases.
#
# The script lives in the template folder and is never copied into a KB. Run it from here: it acts on the KB
# you are standing in, or on the one you name with --kb <path>. With no arguments it starts a new KB.
#
#   one project   ->  the folder it creates IS the context: INDEX.md, map/, project/, domain/, rules/, ...
#   several       ->  a complex: the folder holds the shared discipline and one <name>-context/ per project
set -euo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TPL="$HERE/project-context-template"
TOOL="$HERE/create.sh"
KB=""; CTX="."; UP=""; TITLE=""; COMPLEX=""; NAME=""; REPO=""; ABOUT=""; FORCE=0; AGENTS=0; NOREPO=0

step() { printf '\n\033[1m[%s]\033[0m %s\n' "$1" "$2"; }
die()  { printf '\033[31merror:\033[0m %s\n' "$1" >&2; exit 1; }
run()  { printf '  + %s\n' "$*"; "$@"; }
esc()  { printf '%s' "$1" | sed -e 's/[&|]/\\&/g'; }      # escape for a sed replacement
abs()  { local p="${1/#\~/$HOME}" d; if [ -d "$p" ]; then (cd -- "$p" && pwd); return; fi
           d="$(dirname -- "$p")"; if [ -d "$d" ]; then printf '%s/%s' "$(cd -- "$d" && pwd)" "$(basename -- "$p")"; else printf '%s' "$p"; fi; }
lc()   { printf '%s' "$1" | grep -Eq '^[a-z0-9][a-z0-9._-]*$' \
         || die "the name must be lowercase kebab-case (letters, digits, dot, dash): got '$1'"; }

usage() {
  cat <<'USAGE'
create.sh — builds knowledge bases (KB) and keeps them valid. It stays in this folder: run it standing
inside the KB it should act on, or name that KB with --kb <path>. Nothing here is copied into a KB.

  Start a KB:
    ./create.sh                                   asks in the order you answer it — one project or several,
                                                  the name, the folder, then per project: checkout, its one
                                                  line, whether to write AGENTS.md — and writes nothing
                                                  until every answer is valid (bad name, dead checkout,
                                                  occupied folder)
    ./create.sh ~/dev/croft --project croft --repo ~/src/croft --agents
        one project  [1] -> the folder it creates IS the context: its INDEX.md is both the KB's discipline
                             and the project's entry point, and map/ project/ domain/ ... sit next to rules/
        several      [2] -> a complex: asks the complex's name, then one name/checkout/description per
                             project, and gives each project a <name>-context/ inside that folder

  Grow an existing KB (run inside it, or pass --kb <path>):
    ./create.sh new <name> [--repo <path>] [--agents]      add a project to a complex
    ./create.sh grow [<Complex name>]                      turn a one-project KB into a complex: the project
                                                           moves into <name>-context/, the complex is named,
                                                           the project's one line moves into the context list
    ./create.sh import <context-or-kb> [--into <kb>]       bring in a context, or every context of a complex;
                                                           a one-project KB gives only its context, the shared
                                                           half stays in the source
    ./create.sh check [name]                               validator + every unfilled spot
    ./create.sh kb <Title>                                 rename this KB / make it a git repo
    ./create.sh help

Options:
  --kb <path>       the KB to act on (default: the folder you are in, or the nearest parent that is one)
  --repo <path>     checkout of the project (recorded in the context, in INDEX.md and in AGENTS.md)
  --project <name>  at creation: the project (several: comma-separated)
  --complex <name>  at creation with several projects: the complex's name — never one project's name
  --title <text>    display name of the project in the file titles (default: <project name>)
  --about <text>    one line for the context list in INDEX.md       (default: asked, or TODO)
  --agents          write the context directive into <repo>/AGENTS.md
  --force           re-substitute placeholders / re-register / replace an AGENTS.md directive / copy into a
                    non-empty destination / replace a context on import
  --into <kb>       import destination (default: the KB being acted on)
  --name <name>     import: name for a single context that is renamed
  -h, --help        this text

What it writes:  the KB (INDEX.md, AGENTS.md, rules/, scripts/, snippets/, tools/, and the project's own
map/, project/, domain/, ... when it is one project), one row per context in INDEX.md § Contexts in this KB
when it is a complex, and the directive in <repo>/AGENTS.md. It never commits anything, never overwrites
filled content, and installs nothing into a project repo except that one block.
USAGE
}

# ------------------------------------------------------------------ the two shapes
is_template_here() { [ -d "$TPL" ] && [ -f "$HERE/INDEX.md" ] && grep -qF '# <kb name> — Index' "$HERE/INDEX.md"; }
is_flat()          { [ -f "$KB/INDEX.md" ] && [ -f "$KB/map/file-map.md" ]; }
is_complex()       { find "$KB" -mindepth 1 -maxdepth 1 -type d -name '*-context' 2>/dev/null | grep -q .; }
kb_project() {  # the project a one-project KB holds: "<name>\t<repo>\t<about>", read back from its own index
  KB_PATH="$KB" python3 - <<'PY' || true
import os, re
m = re.search(r"This KB is one project: \*\*([^*]+)\*\*(?: — ([^(]*?))? \(checkout `([^`]*)`",
              open(os.environ["KB_PATH"] + "/INDEX.md", encoding="utf-8").read())
if m:
    print((m.group(1) or "") + "\t" + (m.group(3) or "") + "\t" + " ".join((m.group(2) or "").split()))
PY
}
find_kb() {  # the nearest folder from $PWD upwards that is a KB (an index that is not the template's)
  local d="$PWD"
  while [ -n "$d" ] && [ "$d" != "/" ]; do
    if [ -f "$d/INDEX.md" ] && ! grep -qF '# <kb name> — Index' "$d/INDEX.md" 2>/dev/null; then printf '%s' "$d"; return 0; fi
    d="$(dirname -- "$d")"
  done
  return 1; }

ask() {  # ask <prompt> <default> — the answer travels on stdout (the caller captures it in $(...)), so the
         # prompt itself has to go to stderr or it would be captured too
  local prompt="$1" def="${2:-}" reply=""
  if [ ! -t 0 ]; then printf '%s' "$def"; return; fi
  printf '  %s' "$prompt" >&2
  [ -n "$def" ] && printf ' [%s]' "$def" >&2
  case "$prompt" in *:) printf ' ' >&2 ;; *) printf ': ' >&2 ;; esac
  IFS= read -r reply || true
  printf '%s' "${reply:-$def}"
}

ask_agents() {  # wire <repo>/AGENTS.md?  --agents decides without asking; no terminal means no new files
  local repo="$1"
  [ "$AGENTS" = 1 ] && return 0
  [ -t 0 ] || return 0
  case "$(ask "Write the context directive into $repo/AGENTS.md? [Y/n]" "y")" in
    n|N|no|NO|No) AGENTS=0 ;;
    *)            AGENTS=1 ;;
  esac
  return 0
}

name_kb() {  # name_kb <INDEX.md> <title> — rewrites the H1, whether it still holds the placeholder or a previous name
  local f="$1" title="$2"
  if grep -qF "# $title — Index" "$f"; then printf '  INDEX.md already says "%s"\n' "$title"; return; fi
  KB_FILE="$f" KB_TITLE="$title" python3 - <<'PY'
import os, re
f, title = os.environ["KB_FILE"], os.environ["KB_TITLE"]
txt = open(f, encoding="utf-8").read()
new, n = re.subn(r"^# [^\n]*— Index[^\n]*$", "# " + title + " — Index", txt, count=1, flags=re.M)
if n:
    open(f, "w", encoding="utf-8").write(new)
    print('  named "%s" in INDEX.md' % title)
else:
    print("  note: INDEX.md has no `# … — Index` line — say what to change it to by hand")
PY
}

git_init() {
  if [ -d "$KB/.git" ]; then printf '  already a git repository: %s\n' "$KB"
  else
    run git -C "$KB" init -q     # -q: git's 'master is the default branch' hint is noise here
    printf '  commit the skeleton:  git -C "%s" add -A && git -C "%s" commit -m "KB skeleton"\n' "$KB" "$KB"
  fi
}

copy_root() {  # the template's root becomes a KB's root: no history, no human README, no tool, no skeleton
  local dest="$1"
  run mkdir -p "$dest"
  find "$HERE" -mindepth 1 -maxdepth 1 ! -name .git ! -name README.md ! -name create.sh \
       ! -name project-context-template ! -name AGENTS.kb.md -print0 | xargs -0 -r cp -a -t "$dest/"
  cp -a "$HERE/AGENTS.kb.md" "$dest/AGENTS.md"      # the template describes itself, the KB describes a KB
  printf '  copied the root; create.sh stays in %s and acts on this folder through --kb or the cwd\n' "$HERE"
}

sub_one() {  # one file, one pass: the placeholders whose values create.sh knows
  local f="$1" tmp tmpc tmpo
  tmp="$(mktemp)"; tmpc="$(mktemp)"; tmpo="$(mktemp)"
  { printf 's|<project>|%s|g\n' "$(esc "$TITLE")"
    printf 's|<up>|%s|g\n'      "$(esc "$UP")"
    printf 's|<toolbin>|%s|g\n' "$(esc "$TOOL")"
    if [ -n "$REPO" ]; then printf 's|<repo>|%s|g\n' "$(esc "$REPO")"; fi; } > "$tmpc"
  sed -f "$tmpc" "$f" > "$tmpo" && cat "$tmpo" > "$f"
  rm -f "$tmp" "$tmpc" "$tmpo"
}

sub_dir() {  # substitutes in a tree; UP/CTX carry the shape: UP="" and CTX=. when the KB is one project
  local dir="$1" f
  while IFS= read -r -d '' f; do sub_one "$f"; done < <(find "$dir" -name '*.md' -print0)
}

one_project_note() {  # a one-project KB has no context list: one sentence says where everything is
  KB_PATH="$KB" PROJ="$1" REPO_="${2:--}" ABOUT_="${3:-}" TOOL_="$TOOL" python3 - <<'PY'
import os, re
p, proj, repo, about, tool = (os.environ["KB_PATH"] + "/INDEX.md", os.environ["PROJ"],
                              os.environ["REPO_"], os.environ["ABOUT_"], os.environ["TOOL_"])
lines = open(p, encoding="utf-8").read().split("\n")
try:
    start = next(i for i, l in enumerate(lines) if re.match(r"^#{1,6}\s+Contexts in this KB", l))
except StopIteration:
    raise SystemExit("error: no 'Contexts in this KB' section in " + p)
end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("#")), len(lines))
note = [
    f"This KB is one project: **{proj}**{f' — {about}' if about else ''} (checkout `{repo}`). "
    "Its context files are this folder itself:",
    "`INDEX.md` is both the working discipline and the project's entry point, `map/file-map.md` picks the one",
    "file to read, and `rules/` `tools/` hold the shared half and the project's half side by side.",
    "",
    f"To add a second, related project: `{tool} grow [<Complex name>] --kb {os.environ['KB_PATH']}` — it moves",
    "this project into `<project>-context/` and leaves the portable half of the rules above it.",
]
lines[start + 1:end] = note + [""]
open(p, "w", encoding="utf-8").write("\n".join(lines))
print("  the index says this KB is one project")
PY
}

inject_project_sections() {  # the project's own sections join the KB's INDEX.md (split at the marker by grow)
  TARGET="$1" SKEL="$2" python3 - <<'PY'
import os, re
t, s = os.environ["TARGET"], os.environ["SKEL"]
skel = open(s, encoding="utf-8").read()
i = skel.find("\n## ")
body = skel[i:].strip("\n") if i != -1 else ""
if not body:
    raise SystemExit("error: the skeleton index carries no sections")
txt = open(t, encoding="utf-8").read().rstrip("\n")
if re.search(r"^<!-- project sections -->$", txt, re.M):
    print("  the project's sections are already in INDEX.md"); raise SystemExit
open(t, "w", encoding="utf-8").write(txt + "\n\n---\n\n<!-- project sections -->\n\n" + body + "\n")
print("  the project's sections went into INDEX.md, marked for the day the KB grows")
PY
}

register_in_index() {  # CTX ABOUT REPO -> one row in the complex's context list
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
    lines[end:end] = ["", "| Context | Project | Repo |", "|---|---|---|", "| `<name>-context/` | one line: what this project is and who calls it | `<path to the checkout>` |"]
    rows = [i for i in range(start, end + 5) if lines[i].startswith("|")]
last = rows[-1]
if "one line: what this project is" in lines[last]:
    lines[last] = row
else:
    lines.insert(last + 1, row)
open(p, "w", encoding="utf-8").write("\n".join(lines))
print(f"  registered `{ctx}/` (repo {repo})")
PY
}

# ------------------------------------------------------------------ the directive in <repo>/AGENTS.md
write_agents() {
  local repo_dir="$1" f block marker end_marker tmp
  [ -d "$repo_dir" ] || die "--repo points to no directory: $repo_dir"
  f="$repo_dir/AGENTS.md"
  marker="<!-- context: ${CTX_LABEL} -->"; end_marker="<!-- /context: ${CTX_LABEL} -->"
  block="$HERE/snippets/agents-block.md"
  [ -f "$block" ] || die "no $block — the text create.sh writes is missing"
  if [ -f "$f" ] && grep -qF "$marker" "$f" && [ "$FORCE" != 1 ]; then
    printf '  %s already has the %s directive (--force rewrites it between its markers)\n' "$f" "$CTX_LABEL"; return
  fi
  tmp="$(mktemp)"
  sed -n '/^```markdown$/,/^```$/p' "$block" | sed '1d;$d' \
    | sed -e "s|@KB@|$(esc "$KB")|g" -e "s|@CTX@|$(esc "$CTX_LABEL")|g" -e "s|@ENTRY@|$(esc "$ENTRY")|g" \
          -e "s|@CTXDIR@|$(esc "$CTXDIR")|g" -e "s|@MAP@|$(esc "$MAPFILE")|g" -e "s|@SRULES@|$(esc "$KB/rules")|g" \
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

parse_new_args() {  # fills REPO TITLE ABOUT AGENTS from "$@" — all answers, then all checks, then we write
  AGENTS=0; NOREPO=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --repo)   REPO="${2:-}"; shift 2 ;;
      --no-repo) NOREPO=1; REPO=""; shift ;;
      --title)  TITLE="${2:-}"; shift 2 ;;
      --complex|--kb-name) COMPLEX="${2:-}"; shift 2 ;;
      --about)  ABOUT="${2:-}"; shift 2 ;;
      --agents) AGENTS=1; shift ;;
      --force)  FORCE=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  if [ -n "$REPO" ]; then
    REPO="$(abs "$REPO")"
    [ -d "$REPO" ] || die "checkout path does not exist: $REPO"
  fi
  TITLE="${TITLE:-$NAME}"
  if [ "$AGENTS" = 1 ] && [ -z "$REPO" ]; then die "--agents needs --repo"; fi
  if [ -z "$ABOUT" ]; then
    ABOUT="$(ask "Description" "")"
    ABOUT="${ABOUT:-TODO: describe $NAME}"
  fi
  if [ -z "$REPO" ] && [ "$NOREPO" != 1 ]; then
    REPO="$(ask "Repo path" "")"
    if [ -n "$REPO" ]; then
      REPO="$(abs "$REPO")"
      [ -d "$REPO" ] || die "checkout path does not exist: $REPO"
    fi
  fi
  if [ "$AGENTS" = 1 ] && [ -z "$REPO" ]; then die "--agents needs the checkout path of $NAME"; fi
  return 0
}

kb_validate() {
  if python3 "$KB/scripts/kb_check.py" "$KB"; then printf '  kb_check: clean\n'
  else printf '  kb_check reported the problems above — fix them before committing\n'; fi
}

next_steps() {  # what to do with a finished context, in either shape
  local where="$1" files="$2"
  printf '\n\033[1m%s. Next:\033[0m\n' "$where"
  printf '  1. %s/_INIT.md lists the remaining steps — work through it, then delete it.\n' "$files"
  printf '  2. Fill every "TODO: fill" marker; prove each fact from the code or leave it out.\n'
  printf '  3. Re-check:  %s check%s --kb "%s"\n' "$TOOL" "$CHECK_ARG" "$KB"
  printf '  4. Commit:    git -C "%s" add -A && git -C "%s" commit -m "%s"\n' "$KB" "$KB" "${COMMIT:-add $NAME context}"
  printf '\n  Start every task in the project with:\n      Read %s and follow it. Task: ...\n' "$ENTRY"
}

# ------------------------------------------------------------------ shape 1: one project, no wrapper
build_flat_kb() {  # NAME REPO TITLE ABOUT AGENTS set; $1 = the folder that becomes both KB and context
  local dest="$1" skel
  KB="$dest"; CTX="."; CTX_LABEL="$NAME"; UP=""; ENTRY="$KB/INDEX.md"; COMMIT="KB for $NAME"; CHECK_ARG=""
  CTXDIR="$KB"; MAPFILE="$KB/map/file-map.md"
  step "1/6" "copying the KB root into $dest"
  copy_root "$dest"
  name_kb "$dest/INDEX.md" "$TITLE"

  step "2/6" "laying the project's context into the same folder"
  skel="$(mktemp -d)/skeleton"; cp -a "$TPL" "$skel"
  sub_dir "$skel"
  find "$skel" -mindepth 1 -maxdepth 1 ! -name INDEX.md -print0 | xargs -0 -r cp -a -t "$dest/"
  one_project_note "$NAME" "${REPO:-}" "${ABOUT:-}"
  inject_project_sections "$dest/INDEX.md" "$skel/INDEX.md"
  rm -rf "${skel%/*}"
  printf '  %s files\n' "$(find "$dest" -name '*.md' -not -path "$dest/scripts/*" -not -path "$dest/snippets/*" | wc -l | tr -d ' ')"

  step "3/6" "shared vs project-specific"
  printf '  one project, so rules/ and tools/ hold both halves; when a second project joins, ./create.sh grow\n'
  printf '  moves this project down into %s-context/ and leaves the portable half above it\n' "$NAME"

  step "4/6" "project repo wiring"
  if [ "$AGENTS" = 1 ] && [ -n "$REPO" ]; then write_agents "$REPO"
  elif [ -n "$REPO" ]; then printf '  %s/AGENTS.md not touched (--agents writes it)\n' "$REPO"
  else printf '  no checkout given: the context still says <repo> — re-run with --repo <path> --force\n'; fi

  step "5/6" "git"; git_init
  step "6/6" "validating"; kb_validate
  next_steps "$NAME-context created in $dest" "$dest"
}

# ------------------------------------------------------------------ shape 2: a context inside a complex
create_context() {  # NAME + parsed options -> $KB/<name>-context, registered, wired
  CTX="$NAME-context"; CTX_LABEL="$CTX"; UP="../"; ENTRY="$KB/$CTX/INDEX.md"; COMMIT="add $NAME context"
  CHECK_ARG=" $NAME"; CTXDIR="$KB/$CTX"; MAPFILE="$KB/$CTX/map/file-map.md"
  local src="$KB/$CTX"
  if [ -d "$src" ] && [ "$FORCE" != 1 ]; then
    die "$CTX/ already exists — --force re-substitutes its placeholders and re-registers it"
  fi
  step "1/6" "copy the skeleton -> $CTX/"
  if [ -d "$src" ]; then printf '  exists: files kept, placeholders re-substituted\n'
  else run cp -a "$TPL" "$src"; fi

  step "2/6" "substituting placeholders (project=$TITLE, repo=${REPO:-<repo>})"
  sub_dir "$src"
  printf '  %s files updated\n' "$(find "$src" -name '*.md' | wc -l | tr -d ' ')"

  step "3/6" "registering the context in INDEX.md"
  register_in_index

  step "4/6" "shared vs project-specific tooling"
  if find "$KB/tools" -name '*.md' ! -name 'README.md' 2>/dev/null | grep -q .; then
    printf '  shared tool docs exist in tools/ — %s/tools/ keeps only what differs here\n' "$CTX"
  else
    printf '  no shared tool documented; when a second project uses the same tooling, move that half up to tools/\n'
  fi

  step "5/6" "project repo wiring"
  if [ "$AGENTS" = 1 ] && [ -n "$REPO" ]; then write_agents "$REPO"
  elif [ -n "$REPO" ]; then printf '  %s/AGENTS.md not touched (add --agents to write it)\n' "$REPO"
  else printf '  no repo given: the context still says <repo> — re-run with --repo <path> --force\n'; fi

  step "6/6" "validating"; kb_validate
  next_steps "$CTX created in $KB" "$src"
}

# ------------------------------------------------------------------ starting a KB
do_create() {
  local dest="${1:-}"; shift || true
  local -a projects=() p_repo=() p_about=() p_agents=() names=()
  local want_many=-1 norepo_all=0 no_name=0 scope="" p r a i j idx=0
  is_template_here || die "create.sh builds a KB only from the template folder ($HERE)"
  AGENTS_KEEP="$AGENTS"
  while [ $# -gt 0 ]; do
    case "$1" in
      --project|--name) local -a _ps; IFS=',' read -ra _ps <<< "${2:-}"
                        for _p in "${_ps[@]}"; do [ -n "$_p" ] && projects+=("$_p"); done; shift 2 ;;
      --one)      want_many=0; shift ;;
      --many)     want_many=1; shift ;;
      --no-repo)  norepo_all=1; shift ;;
      --repo)     REPO="${2:-}"; shift 2 ;;
      --title)    TITLE="${2:-}"; shift 2 ;;
      --complex|--kb-name) COMPLEX="${2:-}"; shift 2 ;;
      --about)    ABOUT="${2:-}"; shift 2 ;;
      --agents)   AGENTS=1; shift ;;
      --force)    FORCE=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done

  # ---------------- 1. every answer ----------------
  if [ "${#projects[@]}" = 0 ] && [ "$want_many" = -1 ]; then
    scope="$(ask "One project [1] or several [2]" "1")"
    case "$scope" in 2|many|several|s|y) want_many=1 ;; *) want_many=0 ;; esac
  fi
  if [ "$want_many" = -1 ]; then
    if [ "${#projects[@]}" -gt 1 ]; then want_many=1; else want_many=0; fi
  fi
  if [ "$want_many" = 1 ]; then
    [ -n "$COMPLEX" ] || COMPLEX="$(ask "Complex name" "")"
    [ -n "$COMPLEX" ] || die "a complex is named by the group, not by one project: --complex <name>"
    case "$COMPLEX" in */*) die "the complex name is a name, not a path: $COMPLEX" ;; esac
  fi

  # where the folder lives — asked right after the name the default comes from, before the per-project detail
  if [ -n "$dest" ]; then dest="$(abs "$dest")"
  elif [ "$want_many" = 1 ]; then dest="$(ask "Path" "${HERE%/*}/${COMPLEX}")"
  elif [ "${#projects[@]}" = 1 ]; then dest="$(ask "Path" "${HERE%/*}/${projects[0]}-context")"
  elif [ "${#projects[@]}" -gt 1 ]; then dest="$(ask "Path" "${HERE%/*}")"
  else
    p="$(ask "Project name" "")"
    if [ -n "$p" ]; then projects+=("$p"); dest="$(ask "Path" "${HERE%/*}/$p-context")"
    else no_name=1; dest="$(ask "Path" "")"     # an empty complex, finished with `new`
    fi
  fi
  [ -n "$dest" ] || die "give the folder to create: $TOOL <folder> [--project <name> --repo <path>]"
  dest="$(abs "$dest")"

  names=("${projects[@]}"); projects=()
  if [ "${#names[@]}" -gt 0 ]; then p="${names[0]}"
  elif [ "$no_name" = 1 ]; then p=""            # the Enter the user already pressed at 'Project name'
  else p="$(ask "Project name" "")"; fi
  while [ -n "$p" ]; do
    lc "$p"
    for j in "${!projects[@]}"; do [ "${projects[$j]}" = "$p" ] && die "project '$p' given twice"; done
    if [ "${#names[@]}" -le 1 ] && [ -n "$REPO" ]; then r="$REPO"
    elif [ "$norepo_all" = 1 ]; then r=""
    else r="$(ask "Repo path" "")"
    fi
    if [ "${#names[@]}" -le 1 ] && [ -n "$ABOUT" ]; then a="$ABOUT"
    else a="$(ask "Description" "")"; a="${a:-TODO: describe $p}"
    fi
    if [ -n "$r" ]; then
      r="$(abs "$r")"
      [ -d "$r" ] || die "checkout path for $p does not exist: $r"
      ask_agents "$r"
    fi
    if [ "$AGENTS" = 1 ] && [ -z "$r" ]; then die "--agents needs the checkout path of $p"; fi
    projects+=("$p"); p_repo+=("$r"); p_about+=("$a"); p_agents+=("$AGENTS")
    AGENTS="$AGENTS_KEEP"
    idx=$((idx + 1))
    if [ "$idx" -lt "${#names[@]}" ]; then p="${names[$idx]}"
    elif [ "$want_many" = 1 ]; then p="$(ask "Next project" "")"
    else p=""; fi
  done

  # ---------------- 2. validate before writing anything ----------------
  [ "$dest" != "$HERE" ] || die "$dest is the template itself — it stays untouched so it can build more KBs"
  case "$dest" in "$HERE"/*) die "the destination cannot be inside the template folder" ;; esac
  if [ -e "$dest/INDEX.md" ]; then
    die "$dest already is a KB — grow it: $TOOL new <name> --repo <path> --agents --kb $dest"
  fi
  if [ -n "$(ls -A "$dest" 2>/dev/null || true)" ] && [ "$FORCE" != 1 ]; then
    die "$dest is not empty — --force to copy into it anyway"
  fi

  # ---------------- 3. act ----------------
  if [ "$want_many" != 1 ] && [ "${#projects[@]}" = 1 ]; then
    NAME="${projects[0]}"; REPO="${p_repo[0]}"; ABOUT="${p_about[0]}"; AGENTS="${p_agents[0]}"
    TITLE="${TITLE:-$NAME}"
    build_flat_kb "$dest"
    return
  fi

  COMPLEX="${COMPLEX:-${TITLE:-${dest##*/}}}"
  step "1/2" "copying a complex into $dest"
  copy_root "$dest"
  name_kb "$dest/INDEX.md" "$COMPLEX"
  KB="$dest"; git_init
  if [ "${#projects[@]}" = 0 ]; then
    printf '\n  no project yet — add the first one from anywhere:\n'
    printf '      %s new <name> --repo <path> --agents --kb "%s"\n' "$TOOL" "$dest"
    return
  fi
  for i in "${!projects[@]}"; do
    step "2/2" "creating ${projects[$i]}-context in $dest"
    NAME="${projects[$i]}"; REPO="${p_repo[$i]}"; ABOUT="${p_about[$i]}"; AGENTS="${p_agents[$i]}"
    TITLE="${TITLE:-$NAME}"
    create_context
  done
  printf '\n  Several projects: whatever is true for all of them gets one doc in tools/ at the root, each\n'
  printf '  context keeps only its own half in <ctx>/tools/.  %s new <name> --kb "%s" adds more.\n' "$TOOL" "$dest"
}
# ------------------------------------------------------------------ add a project to a complex
resubstitute_flat() {  # one-project KB: refresh the placeholders of the context (= the KB folder)
  CTX="."; CTX_LABEL="$NAME"; UP=""; ENTRY="$KB/INDEX.md"; CHECK_ARG=""; CTXDIR="$KB"; MAPFILE="$KB/map/file-map.md"
  step "1/2" "re-substituting the context of this KB (project=$TITLE, repo=${REPO:-<unchanged>})"
  local -a dirs=() d f
  for d in map project domain api protocols testing data rules tools; do [ -d "$KB/$d" ] && dirs+=("$KB/$d"); done
  local n=0
  while IFS= read -r -d '' f; do
    sub_one "$f"; n=$((n + 1))
  done < <( { find "${dirs[@]}" -name '*.md' -print0 2>/dev/null                  | grep -zvE '/(knowledge|conventions)\.md$|/README\.md$'; printf '%s\0' "$KB/INDEX.md"; } )
  printf '  %s files updated\n' "$n"
  step "2/2" "project repo wiring"
  if [ "$AGENTS" = 1 ] && [ -n "$REPO" ]; then write_agents "$REPO"; else kb_validate; fi
}

do_new() {
  NAME="${1:-}"; shift || true
  [ -n "$NAME" ] || die "usage: $TOOL new <name> [--repo <path>] [--agents] --kb <kb>"
  lc "$NAME"
  parse_new_args "$@"
  if is_flat; then
    local info pn; info="$(kb_project)"; pn="${info%%$'\t'*}"
    if [ "$pn" != "$NAME" ]; then
      die "$KB is a one-project KB ($pn): its context is the folder itself, so a second project needs a complex first — $TOOL grow [<Complex name>] --kb $KB"
    fi
    [ "$FORCE" = 1 ] || die "this KB's context is the folder itself; --force re-substitutes its placeholders (e.g. a moved checkout: --repo <path> --force)"
    resubstitute_flat
    return
  fi
  [ -n "$REPO" ] && ask_agents "$REPO"
  create_context
}

# ------------------------------------------------------------------ the two moves grow and import share
split_flat_index() {  # <src INDEX.md> <dst INDEX.md> [keep] — the project's sections become a context index
  local src="$1" dst="$2" keep="${3:-}" dir
  dir="$(mktemp -d)"; cp -a "$TPL" "$dir/skel"; sub_dir "$dir/skel"
  SRC_INDEX="$src" DST_INDEX="$dst" HEAD_SKEL="$dir/skel/INDEX.md" KEEP_SRC="$keep" python3 - <<'PY'
import os, re
src, dst, head_skel, keep = (os.environ[k] for k in ("SRC_INDEX", "DST_INDEX", "HEAD_SKEL", "KEEP_SRC"))
txt = open(src, encoding="utf-8").read()
m = re.search(r"\n---\n\n^<!-- project sections -->$", txt, re.M)
if not m:
    raise SystemExit("error: " + src + " has no project-sections marker, so it was not built as a one-project "
                     "KB by create.sh — move the project's own sections out of it by hand")
head = open(head_skel, encoding="utf-8").read()
cut = re.search(r"^## ", head, re.M)
body = txt[m.end():].strip("\n")
open(dst, "w", encoding="utf-8").write((head[:cut.start()] if cut else head).rstrip("\n") + "\n\n" + body + "\n")
if keep:
    open(src, "w", encoding="utf-8").write(txt[:m.start()].rstrip("\n") + "\n")
print("  the project's own sections are now in " + dst)
PY
  rm -rf "$dir"
}

repoint_refs() {  # <root references used to resolve from> <context dir to rewrite> — refs that now leave it gain ../
  SRC_ROOT="$1" CTX_DIR="$2" python3 - <<'PY'
import os, re
kb, ctxdir = (os.environ[k] for k in ("SRC_ROOT", "CTX_DIR"))
# where every moved file used to live: <root>/<its path relative to the context dir>
old_home = set()
for root, dirs, files in os.walk(ctxdir):
    dirs[:] = [d for d in dirs if d != ".git"]
    for f in files:
        old_home.add(os.path.normpath(os.path.join(kb, os.path.relpath(os.path.join(root, f), ctxdir))))
old_home.discard(os.path.join(kb, "INDEX.md"))    # the root index stays put; the context got its own copy
REF = re.compile(r"(\.\./|)([A-Za-z0-9_][A-Za-z0-9_./ -]*?\.md)")
fixed = 0
for root, dirs, files in os.walk(ctxdir):
    dirs[:] = [d for d in dirs if d != ".git"]
    for f in files:
        if not f.endswith(".md"):
            continue
        path = os.path.join(root, f)
        inner = os.path.relpath(path, ctxdir)
        at_ctx_root = os.sep not in inner
        if inner == os.path.join("map", "file-map.md"):
            old_dir = kb            # its rows are relative to the context root, not to the map/ folder
        else:
            old_dir = kb if at_ctx_root else os.path.dirname(os.path.join(kb, inner))
        text = open(path, encoding="utf-8").read()
        def fix(m):
            global fixed
            ref = m.group(0)
            if "<" in ref or ">" in ref:
                return ref
            target = os.path.normpath(os.path.join(old_dir, ref))
            if target in old_home:
                return ref                        # it travelled with the context: same relative path
            if at_ctx_root and target == os.path.join(kb, "INDEX.md"):
                return ref                        # "INDEX.md" from the context root means its own index
            if not target.startswith(kb + os.sep):
                return ref                        # outside the KB: a checkout path, not ours to rewrite
            fixed += 1
            return "../" + ref
        open(path, "w", encoding="utf-8").write(REF.sub(fix, text))
print(f"  {fixed} references re-pointed")
PY
}

# ------------------------------------------------------------------ one project -> a complex
do_grow() {
  local arg="${1:-}"; shift || true
  is_flat || die "$KB is not a one-project KB (no map/file-map.md) — nothing to grow here"
  is_complex && die "$KB already holds contexts — $TOOL new <name> --kb $KB adds another"
  local info pn pr
  info="$(kb_project)"; IFS=$'\t' read -r pn pr pabout <<< "$info"
  NOREPO=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --project) pn="${2:-}"; shift 2 ;;
      --repo)    pr="${2:-}"; shift 2 ;;
      --title)   TITLE="${2:-}"; shift 2 ;;
      --about)   ABOUT="${2:-}"; shift 2 ;;
      --force)   FORCE=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [ -n "$pn" ] || die "cannot read the project out of $KB/INDEX.md — say which: $TOOL grow <Complex name> --project <name>"
  ABOUT="${ABOUT:-$pabout}"
  lc "$pn"
  NAME="$pn"; REPO="$pr"; TITLE="${TITLE:-$NAME}"; CTX="$NAME-context"; CTX_LABEL="$CTX"; UP="../"
  ENTRY="$KB/$CTX/INDEX.md"; CTXDIR="$KB/$CTX"; MAPFILE="$KB/$CTX/map/file-map.md"; COMMIT="grow $KB into a complex: $CTX"
  COMPLEX="$arg"
  [ -n "$COMPLEX" ] || COMPLEX="$(ask "Complex name" "")"
  [ -n "$COMPLEX" ] || die "the complex needs a name — the group, not one project: $TOOL grow <Complex name> --kb $KB"
  case "$COMPLEX" in */*) die "the complex name is a name, not a path: $COMPLEX" ;; esac
  [ -d "$KB/$CTX" ] && [ "$FORCE" != 1 ] && die "$CTX/ already exists in $KB"

  step "1/6" "moving the project into $CTX/"
  run mkdir -p "$KB/$CTX"
  local d
  for d in map project domain api protocols testing data; do
    [ -d "$KB/$d" ] && run mv "$KB/$d" "$KB/$CTX/"
  done
  [ -f "$KB/_INIT.md" ] && run mv "$KB/_INIT.md" "$KB/$CTX/"
  if [ -d "$KB/rules" ]; then
    run mkdir -p "$KB/$CTX/rules"
    find "$KB/rules" -maxdepth 1 -name '*.md' ! -name knowledge.md ! -name conventions.md -print0 \
      | xargs -0 -r -I{} sh -c 'printf "  + mv %s\n" "{}"; mv "{}" "$1"' _ "$KB/$CTX/rules/"
  fi
  if [ -d "$KB/tools" ]; then
    run mkdir -p "$KB/$CTX/tools"
    find "$KB/tools" -maxdepth 1 -name '*.md' ! -name README.md -print0 \
      | xargs -0 -r -I{} sh -c 'printf "  + mv %s\n" "{}"; mv "{}" "$1"' _ "$KB/$CTX/tools/"
  fi

  step "2/6" "splitting INDEX.md: the project's own sections move with it"
  split_flat_index "$KB/INDEX.md" "$KB/$CTX/INDEX.md" keep

  step "3/6" "re-pointing references that now leave the context"
  repoint_refs "$KB" "$KB/$CTX"

  step "4/6" "naming the complex"
  name_kb "$KB/INDEX.md" "$COMPLEX"
  step "5/6" "registering the context"
  NOTE_FILE="$KB/INDEX.md" python3 - <<'PY'
import os, re
p = os.environ["NOTE_FILE"]
lines = open(p, encoding="utf-8").read().split("\n")
try:
    start = next(i for i, l in enumerate(lines) if re.match(r"^#{1,6}\s+Contexts in this KB", l))
except StopIteration:
    raise SystemExit("error: no context list in " + p)
end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("#")), len(lines))
lines[start + 1:end] = [""]
open(p, "w", encoding="utf-8").write("\n".join(lines))
print("  the one-project note is replaced by the context list")
PY
  if [ -z "$ABOUT" ]; then ABOUT="$(ask "One line about $NAME" "")"; fi
  ABOUT="${ABOUT:-TODO: describe $NAME}"
  register_in_index

  step "6/6" "validating"
  kb_validate
  printf '\n\033[1m%s is a complex now. Three steps left:\033[0m\n' "${KB##*/}"
  printf '  1. %s rules and tool docs: the portable half stays in this root, %s keeps only what differs\n' \
         "Shared" "$CTX"
  printf '  2. Re-point the project repo at the new path: %s new %s --repo %s --agents --force --kb "%s"\n' \
         "$TOOL" "$NAME" "${REPO:-<path>}" "$KB"
  printf '  3. Commit: git -C "%s" add -A && git -C "%s" commit -m "%s"\n' "$KB" "$KB" "$COMMIT"
}

# ------------------------------------------------------------------ import a context into a complex
do_import() {
  local src="${1:-}"; shift || true
  [ -n "$src" ] || die "usage: $TOOL import <context-or-kb> [--into <kb>] [--name <name>] [--force]"
  src="$(abs "$src")"
  [ -d "$src" ] || die "no such directory: $src"
  local DEST="$KB" NEWNAME=""
  FORCE=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --into)  DEST="$(abs "${2:-}")"; shift 2 ;;
      --name)  NEWNAME="${2:-}"; shift 2 ;;
      --force) FORCE=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [ -f "$DEST/INDEX.md" ] || die "no INDEX.md in $DEST — not a KB root"
  if [ -f "$DEST/map/file-map.md" ] && ! find "$DEST" -maxdepth 1 -type d -name '*-context' | grep -q .; then
    die "$DEST is a one-project KB; grow it first: $TOOL grow [<Complex name>] --kb $DEST"
  fi
  [ "$DEST" = "$KB" ] || printf '  destination KB: %s\n' "$DEST"

  local -a import_ctx=()
  local root_tools=""
  if find "$src" -mindepth 1 -maxdepth 1 -type d -name '*-context' | grep -q .; then
    step "1/5" "source is a complex — importing every context inside it"
    while IFS= read -r d; do import_ctx+=("$d"); done < <(find "$src" -mindepth 1 -maxdepth 1 -type d -name '*-context' | sort)
    root_tools="$src/tools"
    printf '  %s\n' "${import_ctx[@]##*/}"
  elif [ -f "$src/INDEX.md" ]; then
    step "1/5" "source is one context — importing it"
    import_ctx=("$src")
    printf '  %s\n' "${src##*/}"
  else
    die "$src is neither a complex (no *-context inside) nor a context (no INDEX.md)"
  fi

  # nothing is copied until every destination is free, so a collision cannot leave a half-imported KB
  local d name dest grafted=0
  for d in "${import_ctx[@]}"; do
    name="${d##*/}"
    [ -z "$NEWNAME" ] || name="$NEWNAME-context"
    case "$name" in *-context) : ;; *) name="$name-context" ;; esac
    if [ -e "$DEST/$name" ] && [ "$FORCE" != 1 ]; then
      if [ "${#import_ctx[@]}" -gt 1 ]; then
        die "$name already exists in $DEST and the source holds ${#import_ctx[@]} contexts — $TOOL import … --force replaces each of them"
      fi
      die "$name already exists in $DEST — --name <other> or --force to replace it"
    fi
    [ -f "$d/map/file-map.md" ] && [ -f "$d/rules/knowledge.md" ] && grafted=1
  done

  step "2/5" "copying into $DEST"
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
    if [ -f "$d/map/file-map.md" ] && [ -f "$d/rules/knowledge.md" ]; then
      # a one-project KB: only its context joins the complex, the shared half stays in $d
      printf '  %s is a one-project KB — taking its context, leaving the shared root behind\n' "${d##*/}"
      run mkdir -p "$dest"
      local sub
      for sub in map project domain api protocols testing data; do
        [ -d "$d/$sub" ] && run cp -a "$d/$sub" "$dest/"
      done
      [ -f "$d/_INIT.md" ] && run cp -a "$d/_INIT.md" "$dest/"
      if [ -d "$d/rules" ]; then
        run mkdir -p "$dest/rules"
        find "$d/rules" -maxdepth 1 -name '*.md' ! -name knowledge.md ! -name conventions.md \
          -exec cp -a {} "$dest/rules/" \;
      fi
      if [ -d "$d/tools" ]; then
        run mkdir -p "$dest/tools"
        find "$d/tools" -maxdepth 1 -name '*.md' ! -name README.md -exec cp -a {} "$dest/tools/" \;
      fi
      split_flat_index "$d/INDEX.md" "$dest/INDEX.md"
      repoint_refs "$d" "$dest"
      printf '  the shared half (%s/rules/knowledge.md, its index) stays in %s\n' "${d##*/}" "$d"
    else
      run cp -a "$d" "$dest"
    fi
    if [ -n "$NEWNAME" ]; then find "$dest" -name '*.md' -print0 | xargs -0 -r sed -i "s|${d##*/}|$name|g"; fi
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
names = {ctx, src_ctx}
own = open(os.environ["SRC_INDEX"], encoding="utf-8").read() if os.path.isfile(os.environ["SRC_INDEX"]) else ""
for p in (os.environ["SRC_PARENT"], os.environ["SRC_INDEX"]):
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
if not repo or not about:
    r = re.search(r"This KB is one project: \*\*[^*]+\*\*(?: — ([^(]*?))? \(checkout `([^`]*)`", own)
    if r:
        about = about or " ".join((r.group(1) or "").split())
        repo = repo or (r.group(2) or "")
print(about + "\t" + repo)
PY
)" || true
    ABOUT="${info%%$'\t'*}"
    REPO="${info##*$'\t'}"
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
  KB="$DEST"; kb_validate
  printf '\n\033[1mImported into %s. Three things to check by hand:\033[0m\n' "$DEST"
  printf '  1. rules/conventions.md § Decide once per KB — two KBs can disagree (documentation language,\n'
  printf '     tool output, commit policy). One KB answers each question, so pick one answer here.\n'
  printf '  2. Tooling now used by 2+ projects: write it once in tools/<tool>.md and leave only the\n'
  printf '     per-project half in <ctx>/tools/. If the same tool has two docs, merge them.\n'
  printf '  3. Facts that turned out to be portable belong in this root, not in two contexts.\n'
  printf '\n  Re-point each imported project repo at the new path:\n'
  printf '      %s new <name> --repo <path> --agents --force --kb "%s"\n' "$TOOL" "$DEST"
  [ "$grafted" = 1 ] && printf '  A one-project KB was grafted in: its own rules/, tools/ and index stayed behind in\n  %s — that folder is now a second copy of the shared half, so commit the complex and delete or\n  archive the source.\n' "$src"
  printf '  Then:  git -C "%s" add -A && git -C "%s" commit -m "import contexts from %s"\n' "$DEST" "$DEST" "${src##*/}"
}

# ------------------------------------------------------------------ check
do_check() {
  local only="${1:-}" scope="$KB"
  if [ -n "$only" ]; then
    is_complex || die "$KB is a one-project KB — check takes no name: $TOOL check --kb $KB"
    [ -d "$KB/$only-context" ] || die "no $only-context in $KB"
    scope="$KB/$only-context"
  fi
  step "1/2" "validator"
  python3 "$KB/scripts/kb_check.py" "$KB" && printf '  clean\n' || die "fix the problems above"
  step "2/2" "unfilled spots in ${scope#"$KB"/}"
  local hits="" root=""
  local -a dirs=()
  if is_flat; then
    dirs=("$KB")
  elif [ "$scope" = "$KB" ]; then
    for d in "$KB"/*-context; do [ -d "$d" ] && dirs+=("$d"); done
  else
    dirs=("$scope")
  fi
  if [ "${#dirs[@]}" != 0 ]; then
    hits="$(grep -rn 'TODO: fill\|<project>\|<repo>\|<kb name>\|<shared tool>\|<tool>' --include='*.md' "${dirs[@]}" \
             2>/dev/null | grep -vE '/(scripts|snippets|project-context-template)/' || true)"
  fi
  root="$(grep -nE '<kb name>|TODO: describe' "$KB/INDEX.md" 2>/dev/null | sed "s|^|$KB/INDEX.md:|" || true)"
  [ -n "$root" ] && hits="${hits:+$hits
}$root"
  if [ -z "$hits" ]; then printf '  none\n'
  else printf '%s\n' "$hits"; printf '\n  %s lines left\n' "$(printf '%s\n' "$hits" | wc -l | tr -d ' ')"; fi
}

# ------------------------------------------------------------------ dispatcher
cmd="${1:-create}"; shift || true
case "$cmd" in help|-h|--help) usage; exit 0 ;; esac
case "$cmd" in
  create|new|grow|import|check|kb) sub="$cmd" ;;
  -*) usage >&2; exit 1 ;;
  *)  sub="create" ;;                      # anything else is a destination: ./create.sh <path> [options]
esac
rest=()
[ "$sub" = create ] && [ "$cmd" != create ] && rest+=("$cmd")
while [ $# -gt 0 ]; do
  case "$1" in
    --kb) KB="$(abs "${2:-}")"; shift 2 ;;
    *)    rest+=("$1"); shift ;;
  esac
done
if [ "$sub" != create ]; then
  [ -n "$KB" ] || KB="$(find_kb || true)"
  [ -n "$KB" ] || die "run this inside a KB, or say which one: $TOOL $sub … --kb <path>"
  [ -f "$KB/INDEX.md" ] || die "no INDEX.md in $KB — not a KB root"
  [ "$KB" != "$HERE" ] || die "$HERE is the template, not a KB — $TOOL creates one"
fi
case "$sub" in
  create) do_create ${rest[@]+"${rest[@]}"} ;;
  new)    do_new ${rest[@]+"${rest[@]}"} ;;
  grow)   do_grow ${rest[@]+"${rest[@]}"} ;;
  import) do_import ${rest[@]+"${rest[@]}"} ;;
  check)  do_check ${rest[@]+"${rest[@]}"} ;;
  kb)     title="${rest[0]:-}"; [ -n "$title" ] || die "usage: $TOOL kb <Title> --kb <path>"
          step "1/2" "naming the KB: $title"; name_kb "$KB/INDEX.md" "$title"; step "2/2" "git"; git_init ;;
esac
