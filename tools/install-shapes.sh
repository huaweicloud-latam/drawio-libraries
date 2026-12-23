#!/bin/sh
# install-shapes.sh — install the Huawei Cloud draw.io shapes into the
# current project, for your AI coding agent (opencode, Claude Code,
# Cursor, ...).
#
# This is the PROJECT-side one-liner (Workflow 3, step 4): it puts the
# shapes package into the project and makes it discoverable to the
# agent —
#   - drawio-shapes/ with libraries/, icons/, groups/ and an agent-facing
#     README.md (the full reference: worked example, group inventory,
#     validation, readability)
#   - a marked section in the project's AGENTS.md with the complete agent
#     instructions: always answer architecture/diagram requests with a
#     .drawio file, keep docs/architecture.drawio in sync with git, and
#     the icon/group recipes
#
# Both texts are reviewable in the repository (agents/) and copied
# verbatim by this script and its PowerShell twin.
#
# The EDITOR side (VS Code + the Draw.io Integration extension + the
# libraries in your user settings) is a separate one-liner you run on
# the machine where you edit: tools/setup-vscode.sh.
#
# Version-aware and idempotent — safe to re-run in any project at any
# time; it detects what is already done and only changes what is needed:
#   - the installed version is recorded in drawio-shapes/.version and
#     compared against the latest release; outdated -> safe upgrade
#   - every installed file is verified against drawio-shapes/.sha256;
#     modified or missing files are offered for restore, extra files
#     are left alone
#   - steps that are already done are reported and skipped
#
# Usage (from your project root):
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
#
# Windows 11 (PowerShell): use the twin script instead —
#   irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.ps1 | iex
#
#   bash install-shapes.sh                  # latest release -> ./drawio-shapes
#   bash install-shapes.sh --ref v4.0.0    # pin a tag, branch or commit
#   bash install-shapes.sh --dir my-shapes  # custom install directory
#   bash install-shapes.sh --yes            # skip the confirmation prompt
#
# Shows a plan and asks once — before touching anything; --yes skips
# the prompt. No sudo; writes only under the current directory.
set -eu

# Deterministic ordering everywhere (sort/comm agree, manifests are
# byte-identical across machines).
LC_ALL=C
export LC_ALL

# sha256sum (Linux) or shasum -a 256 (macOS) — whichever is available
SHA_BIN=""
if command -v sha256sum >/dev/null 2>&1; then SHA_BIN="sha256sum"
elif command -v shasum >/dev/null 2>&1; then SHA_BIN="shasum -a 256"; fi
sha_check() {
    if [ "$SHA_BIN" = "sha256sum" ]; then sha256sum --quiet -c "$1";
    else shasum -a 256 -c "$1"; fi
}

REPO="wallacelw/drawio-libraries"
DIR="drawio-shapes"
REF=""
YES=""

# --- terminal output (plain when redirected, or when NO_COLOR is set) ---------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    BOLD="\033[1m"; DIM="\033[2m"; GREEN="\033[32m"; RST="\033[0m"
else
    BOLD=""; DIM=""; GREEN=""; RST=""
fi
LINE=42

usage() {
    cat <<'EOF'
install-shapes.sh — install the Huawei Cloud draw.io shapes into the
current project, for your AI coding agent.

This is the PROJECT-side one-liner (Workflow 3, step 4). It installs
the drawio-shapes/ package into the project (per project):
  libraries/ (16 draw.io libraries), icons/ (238 SVGs by category),
  groups/ (11 container templates), an agent-facing README.md, plus a
  .version marker and a .sha256 integrity manifest — and adds a marked
  section to the project's AGENTS.md with the complete agent
  instructions (always answer diagram requests with a .drawio file,
  keep the architecture diagram in sync with git, icon/group recipes).
Both texts are reviewable in the repository (agents/) and copied
verbatim by the bash and PowerShell twins.

The EDITOR side (VS Code + the Draw.io Integration extension + the
libraries in your user settings) is a separate one-liner you run on
the machine where you edit: tools/setup-vscode.sh.

Version-aware and idempotent — safe to re-run in any project at any
time; it detects what is already done and only changes what is needed:
  - drawio-shapes/ outdated      -> safely upgrades to the latest release
  - files modified or missing     -> offers to restore them (verified
                                    against the .sha256 manifest)
  - steps already done            -> reported and skipped

Usage (from your project root):
  bash install-shapes.sh                  # latest release -> ./drawio-shapes
  bash install-shapes.sh --ref v4.0.0     # pin a tag, branch or commit
  bash install-shapes.sh --dir my-shapes  # custom install directory
  bash install-shapes.sh --yes            # skip the confirmation prompt

Windows 11 (PowerShell): use the twin script instead —
  irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.ps1 | iex

Shows a plan and asks once — before touching anything; --yes skips
the prompt. No sudo; writes only under the current directory.
EOF
}

die() { echo "install-shapes.sh: $*" >&2; exit 2; }

hdr()  { printf '%b%s%b\n' "$BOLD" "$1" "$RST"; }
sub()  { printf '%b%s%b\n' "$DIM" "$1" "$RST"; }
ok()   { printf '%b✓%b %s\n' "$GREEN" "$RST" "$1"; }

begin() {
    _l="  $1 "
    _n=$(printf '%s' "$_l" | wc -c)
    _d=""
    while [ "$_n" -lt "$LINE" ]; do _d="${_d}."; _n=$((_n+1)); done
    printf '%s' "$_l"
    printf '%b%b ' "$DIM$_d" "$RST"
}
end() { printf '%s\n' "$1"; }

# Ask a yes/no question on the terminal (works even when piped via
# curl | bash, because it reads from /dev/tty). Accepts by default:
# Enter = yes; an explicit n declines.
confirm() {
    printf '%s [Y/n] ' "$1"
    if ! read -r ans 2>/dev/null </dev/tty; then
        printf '%s\n' "no (no terminal available — use --yes to skip prompts)"
        return 1
    fi
    case "$ans" in
        n|N|n[oO]|N[oO]) return 1 ;;
        *) return 0 ;;
    esac
}

count() { if [ -n "$1" ]; then printf '%s\n' "$1" | wc -l | tr -d ' '; else echo 0; fi; }

# Print a newline-separated list, indented, capped at 5 entries.
print_list() {
    printf '%s\n' "$1" | awk -v pre="$2" \
        'NR<=5 { print pre $0 } END { if (NR>5) print pre "… and " NR-5 " more" }'
}

# Human-readable package summary.
pkg_counts() {
    _libs=$(find "$1/libraries" -name '*.xml' | wc -l | tr -d ' ')
    _icons=$(find "$1/icons" -type f | wc -l | tr -d ' ')
    _groups=$(find "$1/groups" -name '*.xml' | wc -l | tr -d ' ')
    echo "$_libs libraries · $_icons icons · $_groups groups"
}

# Print the directory tree the package will occupy ($1 = staged/installed root).
show_tree() {
    _r="$1"
    _libs=$(find "$_r/libraries" -name '*.xml' | wc -l | tr -d ' ')
    _icons=$(find "$_r/icons" -type f | wc -l | tr -d ' ')
    _cats=$(find "$_r/icons" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
    _groups=$(find "$_r/groups" -name '*.xml' | wc -l | tr -d ' ')
    sub "     $DIR/"
    sub "     ├── libraries/     $_libs draw.io libraries (.xml)"
    sub "     ├── icons/         $_icons service SVGs in $_cats categories"
    _list="$(find "$_r/icons" -mindepth 1 -maxdepth 1 -type d | LC_ALL=C sort)"
    _n=$(count "$_list")
    if [ -n "$_list" ]; then
        _i=0
        printf '%s\n' "$_list" | while IFS= read -r _d; do
            _i=$((_i+1))
            if [ "$_i" -lt "$_n" ]; then _g="│   ├──"; else _g="│   └──"; fi
            _c=$(find "$_d" -type f | wc -l | tr -d ' ')
            sub "     $_g $(printf '%-36s' "$(basename "$_d")/")$_c"
        done
    fi
    sub "     ├── groups/        $_groups container templates (.xml)"
    sub "     └── .version       $REF marker + .sha256 integrity manifest"
}

# --- agent-doc templates --------------------------------------------------------
# The AGENTS.md section and the package README are reviewable files in the
# repository: agents/agents-section.md (the marked section, with a {{DIR}}
# placeholder) and agents/README.md (the package README). The installer
# copies them verbatim: from the release tarball when one is fetched, else
# from raw.githubusercontent.com at the pinned ref, else from main (with a
# warning that the docs may be newer than the package). {{DIR}} is
# substituted literally; the --dir guard accepts only [A-Za-z0-9._-], so
# the substitution is regex-safe by construction.
TPL_FROM_MAIN=0

tpl_fetch() {   # $1 = url, $2 = dest file
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$1" -o "$2"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$2" "$1"
    else
        return 1
    fi
}

tpl_guard() {   # $1 = file, $2 = agents-section.md|README.md
    [ -s "$1" ] || return 1
    if [ "$2" = agents-section.md ]; then
        [ "$(head -n 1 "$1")" = "$AG_BEGIN" ] || return 1
        [ "$(tail -n 1 "$1")" = "$AG_END" ] || return 1
        [ "$(grep -cF "$AG_BEGIN" "$1")" = 1 ] || return 1
        [ "$(grep -cF "$AG_END" "$1")" = 1 ] || return 1
    else
        head -c 1 "$1" | grep -qF '#' || return 1
    fi
    return 0
}

# get_tpl <agents-section.md|README.md> -> sets TPL_PATH and returns 0
# (tarball copy, raw@REF, or raw@main), or returns 1. Not a command
# substitution: the main-fallback warning flag must persist in this shell.
get_tpl() {
    _name="$1"
    TPL_PATH=""
    # 1. the release tarball (extracted during staging)
    if [ -n "$ROOT_DIR" ] && [ -f "$TMP/$ROOT_DIR/agents/$_name" ]; then
        TPL_PATH="$TMP/$ROOT_DIR/agents/$_name"
        return 0
    fi
    # 2. raw.githubusercontent at the pinned ref, 3. at main (warned once)
    _ref_enc="$(printf '%s' "$REF" | sed 's|/|%2F|g')"
    for _src in "$_ref_enc" main; do
        if [ "$_src" = main ] && [ "$TPL_FROM_MAIN" = 0 ]; then
            TPL_FROM_MAIN=1
            sub "  note: agent docs fetched from main - they may be newer than package @ $REF"
        fi
        if tpl_fetch "https://raw.githubusercontent.com/$REPO/$_src/agents/$_name" "$TMP/tpl-$_name" \
                && tpl_guard "$TMP/tpl-$_name" "$_name"; then
            TPL_PATH="$TMP/tpl-$_name"
            return 0
        fi
    done
    return 1
}

# substitute {{DIR}} in a template ($1 = in, $2 = out); fails loudly if any
# placeholder survives (they never should - see the --dir guard)
tpl_subst() {
    awk -v d="$DIR" '{ gsub(/\{\{DIR\}\}/, d); print }' "$1" > "$2"
    [ "$(grep -cF '{{DIR}}' "$2" || true)" = 0 ] || die "{{DIR}} substitution failed"
}

# --- AGENTS.md pointer section (marked, idempotent) ---------------------------
AG_BEGIN="<!-- hwc-shapes:begin -->"
AG_END="<!-- hwc-shapes:end -->"
AG_FILE="AGENTS.md"

# AGENTS.md state: absent | present | ok (markers with current content).
# $1 = the expected section file (already {{DIR}}-substituted).
# The awk programs strip a trailing \r first, so a CRLF AGENTS.md (Windows
# editors) matches the markers just like an LF one; refreshing normalizes
# the file to LF.
agents_state() {
    [ -f "$AG_FILE" ] || { echo absent; return; }
    # first marker line numbers; markers out of order (hand-edited file)
    # count as absent, exactly like the PowerShell twin
    _b="$(grep -nF "$AG_BEGIN" "$AG_FILE" | head -n1 | cut -d: -f1)"
    _e="$(grep -nF "$AG_END" "$AG_FILE" | head -n1 | cut -d: -f1)"
    if [ -n "$_b" ] && [ -n "$_e" ] && [ "$_e" -ge "$_b" ]; then
        # compare the section CONTENT (without the marker lines)
        awk -v b="$AG_BEGIN" -v e="$AG_END" '
            { sub(/\r$/, "") }
            $0 == b || $0 == e { next }
            { print }
        ' "$1" > "$TMP/section.now"
        awk -v b="$AG_BEGIN" -v e="$AG_END" '
            { sub(/\r$/, "") }
            $0 == b { insec = 1; next }
            $0 == e { insec = 0; next }
            insec { print }
        ' "$AG_FILE" > "$TMP/section.cur"
        if cmp -s "$TMP/section.cur" "$TMP/section.now"; then
            echo ok
        else
            echo present
        fi
    else
        echo absent
    fi
}

# apply the section to AGENTS.md (create / append / refresh)
# $1 = the section file (already {{DIR}}-substituted)
agents_apply() {
    if [ ! -f "$AG_FILE" ]; then
        cp "$1" "$AG_FILE"
        echo "created"
        return
    fi
    # markers missing or out of order (hand-edited file): append, like the PS twin
    _b="$(grep -nF "$AG_BEGIN" "$AG_FILE" | head -n1 | cut -d: -f1)"
    _e="$(grep -nF "$AG_END" "$AG_FILE" | head -n1 | cut -d: -f1)"
    if [ -z "$_b" ] || [ -z "$_e" ] || [ "$_e" -lt "$_b" ]; then
        # append with a separating blank line
        printf '\n' >> "$AG_FILE"
        cat "$1" >> "$AG_FILE"
        echo "appended"
        return
    fi
    awk -v secfile="$1" -v b="$AG_BEGIN" -v e="$AG_END" '
        { sub(/\r$/, "") }
        $0 == b { insec = 1; while ((getline l < secfile) > 0) print l; next }
        $0 == e { insec = 0; next }
        !insec { print }
    ' "$AG_FILE" > "$TMP/agents.new"
    mv "$TMP/agents.new" "$AG_FILE"
    echo "refreshed"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --ref) [ $# -ge 2 ] || die "--ref needs a value"; REF=$2; shift 2 ;;
        --dir) [ $# -ge 2 ] || die "--dir needs a value"; DIR=$2; shift 2 ;;
        -y|--yes) YES=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "install-shapes.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

# --- guards (before any output; die() prints a clean error) -------------------
[ -n "$DIR" ] || die "--dir needs a value"
# The name is substituted into the AGENTS.md section template ({{DIR}});
# this restricted charset keeps the substitution safe in both twins.
case "$DIR" in
    .*|*[!A-Za-z0-9._-]*) die "--dir must be a simple name (letters, digits, . _ -; no leading dot)" ;;
esac
[ -e "$DIR" ] && [ ! -d "$DIR" ] && die "'$DIR' exists and is not a directory"
case "$REF" in
    *[!A-Za-z0-9._/-]*|*..*) die "--ref must be a tag or branch name (got: $REF)" ;;
esac
# Refuse to clobber same-named directories that are not a previous
# install of these shapes (e.g. --dir src on a project with src/icons).
# A previous install is recognized by its markers (.version/.sha256) —
# not by any one content file, so a partial install can still be repaired.
if [ -e "$DIR/libraries" ] || [ -e "$DIR/icons" ] || [ -e "$DIR/groups" ]; then
    [ -f "$DIR/.version" ] || [ -f "$DIR/.sha256" ] || \
        die "refusing to overwrite '$DIR' — it already contains libraries/icons/groups that are not these shapes; pick another --dir"
fi
if [ "$PWD" = "$HOME" ] || [ "$PWD" = "/" ]; then
    die "run this from your project root, not $PWD"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

hdr "Huawei Cloud draw.io shapes"
sub "  project: $PWD"
echo

# --- resolve the release to install -------------------------------------------
if [ -z "$REF" ]; then
    begin "Resolving latest release"
    if ! latest_url="$(curl -fsSIL -o /dev/null -w '%{url_effective}' \
            "https://github.com/$REPO/releases/latest")"; then
        echo
        die "could not reach github.com to resolve the latest release"
    fi
    REF="${latest_url##*/}"
    case "$REF" in
        v*) ;;
        *) echo; die "could not resolve the latest release ($latest_url)" ;;
    esac
    end "$REF"
else
    begin "Release"
    end "$REF (pinned via --ref)"
fi

# --- existing installation: version marker + integrity -------------------------
INSTALLED=""
[ -f "$DIR/.version" ] && INSTALLED="$(tr -d '\r' < "$DIR/.version")"

HAVE_SUM=0
MOD_LIST=""; MISS_LIST=""; EXTRA_LIST=""
if [ -f "$DIR/.sha256" ] && [ -n "$SHA_BIN" ]; then
    HAVE_SUM=1
    ( cd "$DIR" && sha_check .sha256 ) >"$TMP/verify.out" 2>&1 || true
    MOD_LIST="$(sed -n 's/: FAILED$//p' "$TMP/verify.out" || true)"
    MISS_LIST="$(sed -n 's/: FAILED open or read$//p' "$TMP/verify.out" || true)"
    find "$DIR/libraries" "$DIR/icons" "$DIR/groups" -type f 2>/dev/null \
        | sed "s|^$DIR/||" | LC_ALL=C sort > "$TMP/paths.old" || true
    awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print }' "$DIR/.sha256" \
        | LC_ALL=C sort > "$TMP/pkg.paths"
    EXTRA_LIST="$(comm -23 "$TMP/paths.old" "$TMP/pkg.paths" || true)"
fi
MOD_N=$(count "$MOD_LIST")
MISS_N=$(count "$MISS_LIST")
EXTRA_N=$(count "$EXTRA_LIST")

# Package action: new | update | repair | uptodate
PKG="new"
if [ -n "$INSTALLED" ] || [ -e "$DIR/libraries" ] || [ -e "$DIR/icons" ] || [ -e "$DIR/groups" ]; then
    if [ "$INSTALLED" = "$REF" ]; then
        if [ "$MOD_N" -gt 0 ] || [ "$MISS_N" -gt 0 ]; then PKG="repair"; else PKG="uptodate"; fi
    else
        PKG="update"
    fi
fi

# agent README self-heal (v5.x installs predate it): README_RESTORED is set
# after the prompt (nothing is written before you confirm) or in the
# nothing-to-do exit path
README_RESTORED=0

# --- fetch + stage the release (before the plan, so it is exact) ---------------
STAGE=""
ROOT_DIR=""
if [ "$PKG" != "uptodate" ]; then
    begin "Fetching release"
    TARBALL="https://codeload.github.com/$REPO/tar.gz/$REF"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$TARBALL" -o "$TMP/shapes.tar.gz"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$TMP/shapes.tar.gz" "$TARBALL"
    else
        echo; die "need curl or wget"
    fi
    # The tarball root directory varies with the ref (tag v5.9 -> drawio-libraries-5.9).
    ROOT_DIR="$(tar -tzf "$TMP/shapes.tar.gz" | head -n 1 | cut -d/ -f1)"
    tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" \
        "$ROOT_DIR/libraries" "$ROOT_DIR/src/icons" "$ROOT_DIR/src/groups"
    # agent-doc templates ride in the tarball too; pre-v6.5 refs lack
    # agents/, so this extract is tolerated to fail (get_tpl then falls
    # back to raw.githubusercontent.com)
    tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" "$ROOT_DIR/agents" 2>/dev/null || true
    STAGE="$TMP/stage"
    mkdir -p "$STAGE"
    mv "$TMP/$ROOT_DIR/libraries" "$STAGE/libraries"
    mv "$TMP/$ROOT_DIR/src/icons"  "$STAGE/icons"
    mv "$TMP/$ROOT_DIR/src/groups" "$STAGE/groups"
    rm -f "$STAGE/groups/manifest.json"   # build metadata, not package content
    get_tpl README.md || die "could not fetch the package README template"
    cp "$TPL_PATH" "$STAGE/README.md"
    if [ -n "$SHA_BIN" ]; then
        ( cd "$STAGE" && find libraries icons groups -type f -exec $SHA_BIN {} + \
            && $SHA_BIN README.md ) \
            | awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print h "  " $0 }' \
            | LC_ALL=C sort -k2 > "$TMP/stage.sha256"
        awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print }' "$TMP/stage.sha256" \
            | LC_ALL=C sort > "$TMP/paths.new"
    fi
    end "$(du -h "$TMP/shapes.tar.gz" | cut -f1) — nothing is written before you confirm"
fi

# --- update diff: old manifest vs new manifest ---------------------------------
CH_N=0; AD_N=0; RM_N=0
if [ -f "$DIR/.sha256" ] && [ -f "$TMP/stage.sha256" ]; then
    awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print $0 "\t" h }' "$DIR/.sha256" > "$TMP/old.tsv"
    awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print $0 "\t" h }' "$TMP/stage.sha256" > "$TMP/new.tsv"
    DIFF="$(awk -F'\t' '
        NR==FNR { o[$1]=$2; next }
        { if ($1 in o) { if (o[$1] != $2) c++ } else a++; s[$1] }
        END { for (p in o) if (!(p in s)) r++; printf "%d %d %d", c+0, a+0, r+0 }
    ' "$TMP/old.tsv" "$TMP/new.tsv")"
    CH_N=$(printf '%s' "$DIFF" | cut -d' ' -f1)
    AD_N=$(printf '%s' "$DIFF" | cut -d' ' -f2)
    RM_N=$(printf '%s' "$DIFF" | cut -d' ' -f3)
fi
PKG_TOTAL=0
if [ -f "$TMP/stage.sha256" ]; then
    PKG_TOTAL=$(wc -l < "$TMP/stage.sha256" | tr -d ' ')
elif [ -f "$DIR/.sha256" ]; then
    PKG_TOTAL=$(wc -l < "$DIR/.sha256" | tr -d ' ')
fi

# --- agent discovery status --------------------------------------------------------
# The expected section comes from the template (tarball copy, or a raw
# fetch when no tarball was staged). Offline, the check is skipped with a
# note rather than failing an otherwise up-to-date run.
AGENTS_STATE="ok"
AGENTS_SKIP=0
SECTION_FILE=""
if get_tpl agents-section.md; then
    tpl_subst "$TPL_PATH" "$TMP/section.md"
    SECTION_FILE="$TMP/section.md"
    AGENTS_STATE="$(agents_state "$SECTION_FILE")"
else
    AGENTS_SKIP=1
    sub "  AGENTS.md - template unavailable (offline?); section left as-is"
fi
AGENTS_PENDING=0
[ "$AGENTS_STATE" = "ok" ] || AGENTS_PENDING=1
PKG_PENDING=0
[ "$PKG" != "uptodate" ] && PKG_PENDING=1

# --- nothing to do? ---------------------------------------------------------------
if [ "$PKG_PENDING" = 0 ] && [ "$AGENTS_PENDING" = 0 ]; then
    if [ -d "$DIR/libraries" ] && [ ! -f "$DIR/README.md" ]; then
        if get_tpl README.md; then
            cp "$TPL_PATH" "$DIR/README.md"
            sub "  $DIR/README.md — restored (was missing)"
        else
            echo
            echo "WARNING: $DIR/README.md is missing and could not be restored"
            echo "without network - the package is incomplete. Re-run with"
            echo "network access, or without --ref to upgrade."
            exit 1
        fi
    fi
    echo
    ok "Everything is up to date — nothing to do."
    if [ "$HAVE_SUM" = 1 ]; then
        sub "  $DIR/ @ $REF — $PKG_TOTAL files verified against .sha256"
    else
        sub "  $DIR/ @ $REF (integrity manifest not available)"
    fi
    sub "  $DIR/README.md — agent instructions present"
    sub "  AGENTS.md — pointer section present"
    [ "$EXTRA_N" -gt 0 ] && sub "  note: $EXTRA_N extra file(s) in $DIR/ are not from the package (left alone)"
    exit 0
fi

# --- plan -------------------------------------------------------------------------
echo
hdr "  It asks for one thing:"
sub "    make the shapes available to your agent in this project"
echo

sub "  this project:"
case "$PKG" in
    new)
        sub "     $DIR/ — new install @ $REF. It will contain:"
        show_tree "$STAGE"
        ;;
    update)
        sub "     $DIR/ — update ${INSTALLED:-existing install (no version marker)} → $REF:"
        if [ -f "$DIR/.sha256" ]; then
            sub "       $PKG_TOTAL files: $CH_N updated · $AD_N added · $RM_N removed (from the release)"
        else
            sub "       full refresh (no old manifest — files dropped from the release, if any, are left in place)"
        fi
        if [ "$MOD_N" -gt 0 ]; then
            sub "       ⚠ $MOD_N locally modified file(s) will be reset to the released version:"
            print_list "$MOD_LIST" "         "
        fi
        [ "$MISS_N" -gt 0 ] && sub "       $MISS_N missing file(s) will be restored"
        [ "$EXTRA_N" -gt 0 ] && sub "       $EXTRA_N extra file(s) not from the package — left alone"
        show_tree "$STAGE"
        ;;
    repair)
        sub "     $DIR/ @ $REF — up to date, but the integrity check found:"
        if [ "$MOD_N" -gt 0 ]; then
            sub "       ⚠ $MOD_N modified file(s) — will be restored:"
            print_list "$MOD_LIST" "         "
        fi
        if [ "$MISS_N" -gt 0 ]; then
            sub "       $MISS_N missing file(s) — will be restored:"
            print_list "$MISS_LIST" "         "
        fi
        [ "$EXTRA_N" -gt 0 ] && sub "       $EXTRA_N extra file(s) not from the package — left alone"
        ;;
    uptodate)
        if [ "$HAVE_SUM" = 1 ]; then
            sub "     $DIR/ @ $REF — up to date · $PKG_TOTAL files verified (nothing to do)"
        else
            sub "     $DIR/ @ $REF — up to date · integrity manifest not available (nothing to do)"
        fi
        ;;
esac

sub "  agent discovery:"
case "$AGENTS_STATE" in
    ok)
        sub "     AGENTS.md — pointer already present — nothing to do" ;;
    present)
        sub "     AGENTS.md — will refresh the marked pointer section" ;;
    absent)
        if [ -f "$AG_FILE" ]; then
            sub "     AGENTS.md — will append the marked pointer section"
        else
            sub "     AGENTS.md — will create the file with the pointer section"
        fi
        ;;
esac

# --- the prompt (one job: shapes + AGENTS.md pointer) ------------------------------
DO_PROJ=0
DO_AGENTS=0
if [ "$PKG_PENDING" = 1 ] || [ "$AGENTS_PENDING" = 1 ]; then
    echo
    case "$PKG" in
        new)     Q="Install $DIR/ @ $REF into this project (+ AGENTS.md pointer for your agent)?" ;;
        update)  Q="Update $DIR/ to $REF in this project (+ AGENTS.md pointer for your agent)?" ;;
        repair)  Q="Restore the modified/missing $DIR/ files in this project (+ AGENTS.md pointer for your agent)?" ;;
        *)       Q="Add the AGENTS.md pointer for your agent?" ;;
    esac
    if [ -n "$YES" ] || confirm "$Q"; then
        [ "$PKG_PENDING" = 1 ] && DO_PROJ=1
        [ "$AGENTS_PENDING" = 1 ] && DO_AGENTS=1
    else
        sub "  Skipped — $DIR/ and AGENTS.md left unchanged."
    fi
fi

# self-heal the agent README on an existing install — only after consent
# (new/update installs ship it in the package anyway)
if { [ "$DO_PROJ" = 1 ] || [ "$DO_AGENTS" = 1 ]; } \
        && [ -d "$DIR/libraries" ] && [ ! -f "$DIR/README.md" ]; then
    if get_tpl README.md; then
        cp "$TPL_PATH" "$DIR/README.md"
        README_RESTORED=1
    else
        sub "  WARNING: $DIR/README.md missing and could not be restored (offline)"
    fi
fi

# --- apply: package first, then the AGENTS.md pointer -------------------------------
if [ "$DO_PROJ" = 1 ]; then
    case "$PKG" in
        new)
            begin "  Installing"
            mkdir -p "$DIR"
            mv "$STAGE/libraries" "$STAGE/icons" "$STAGE/groups" "$STAGE/README.md" "$DIR/"
            end "$(pkg_counts "$DIR")"
            ;;
        update)
            begin "  Updating"
            cp -R "$STAGE/libraries" "$STAGE/icons" "$STAGE/groups" "$DIR/"
            cp "$STAGE/README.md" "$DIR/README.md"
            if [ -f "$TMP/pkg.paths" ] && [ -f "$TMP/paths.new" ]; then
                # remove files that belonged to the old package but not the new
                # one (pkg.paths = old manifest, so user extras are untouched)
                comm -23 "$TMP/pkg.paths" "$TMP/paths.new" | while IFS= read -r f; do
                    rm -f "$DIR/$f"
                done
                find "$DIR/libraries" "$DIR/icons" "$DIR/groups" -type d -empty -delete 2>/dev/null || true
            fi
            end "$(pkg_counts "$DIR")"
            ;;
        repair)
            begin "  Restoring"
            { printf '%s\n' "$MOD_LIST"; printf '%s\n' "$MISS_LIST"; } | while IFS= read -r f; do
                [ -n "$f" ] || continue
                mkdir -p "$DIR/$(dirname "$f")"
                cp "$STAGE/$f" "$DIR/$f"
            done
            end "$((MOD_N + MISS_N)) file(s) restored"
            ;;
    esac
    begin "  Stamping"
    printf '%s\n' "$REF" > "$DIR/.version"
    if [ -f "$TMP/stage.sha256" ]; then
        cp "$TMP/stage.sha256" "$DIR/.sha256"
        end ".version = $REF · .sha256 ($PKG_TOTAL files)"
    else
        end ".version = $REF (no .sha256 — sha256sum unavailable)"
    fi
    if [ -f "$DIR/.sha256" ] && [ -n "$SHA_BIN" ]; then
        begin "  Verifying"
        if ( cd "$DIR" && sha_check .sha256 ) >/dev/null 2>&1; then
            end "$PKG_TOTAL files OK"
        else
            end "FAILED"
            die "integrity check failed — .sha256 does not match the installed files"
        fi
    fi
fi
if [ "$DO_AGENTS" = 1 ]; then
    begin "  AGENTS.md"
    AG_RES="$(agents_apply "$SECTION_FILE")"
    end "$AG_RES — agents now find the rules + $DIR/README.md"
fi

# --- done ------------------------------------------------------------------------------
APPLIED=0
[ "$DO_PROJ" = 1 ] && APPLIED=1
[ "$DO_AGENTS" = 1 ] && APPLIED=1
[ "$README_RESTORED" = 1 ] && APPLIED=1
if [ "$APPLIED" != 1 ]; then
    echo
    echo "Aborted — nothing was changed."
    exit 1
fi

echo
ok "Done — $REPO@$REF"
if [ "$DO_PROJ" = 1 ]; then
    if [ "$PKG_TOTAL" -gt 0 ]; then
        sub "  $DIR/ @ $REF — $PKG_TOTAL files verified"
    else
        sub "  $DIR/ @ $REF — installed"
    fi
elif [ "$README_RESTORED" = 1 ]; then
    sub "  $DIR/ — up to date · README.md restored"
elif [ "$PKG_PENDING" = 0 ]; then
    sub "  $DIR/ — already up to date"
else
    sub "  $DIR/ — not changed (skipped)"
fi
if [ "$DO_AGENTS" = 1 ]; then
    sub "  AGENTS.md — pointer section written; agents read $DIR/README.md"
elif [ "$AGENTS_STATE" = "ok" ]; then
    sub "  AGENTS.md — pointer already present"
fi
sub "  your agent finds the shapes under $DIR/ (README.md explains the usage)"
sub "  editor setup (VS Code + extension + libraries) is a separate one-liner:"
sub "    Windows 11 (PowerShell):"
sub "      irm https://raw.githubusercontent.com/$REPO/main/tools/setup-vscode.ps1 | iex"
sub "    Linux / macOS (bash):"
sub "      curl -fsSL https://raw.githubusercontent.com/$REPO/main/tools/setup-vscode.sh | bash"
sub "  Re-run this script any time, in any project: it detects the installed"
sub "  version, updates when a newer release exists, restores modified or"
sub "  missing files, and skips what is already done."
