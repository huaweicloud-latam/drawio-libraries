#!/bin/sh
# setup-vscode.sh — set up the editor side of the Huawei Cloud draw.io
# workflow ON THIS MACHINE (user level): VS Code, the Draw.io Integration
# extension, and the draw.io libraries in your user settings.
#
# Run this on the machine where you edit diagrams (your laptop/desktop —
# NOT the SSH server). It asks for up to three steps and skips whatever
# is already in place:
#   1. VS Code            — detected via its CLI or extensions dir; if
#                            missing you are OFFERED an install (winget on
#                            Windows 11, snap/.deb/.rpm on Linux)
#   2. Draw.io Integration — detected via every VS Code-family CLI and the
#                            extensions dirs; if missing you are OFFERED
#                            `code --install-extension hediet.vscode-drawio`
#   3. shapes + config     — the libraries installed to a path you choose
#                            (default ~/.drawio-shapes) and wired into your
#                            VS Code USER settings (absolute paths), so
#                            they appear in every window — including
#                            Remote-SSH workspaces on other machines
#
# Everything is per-user: no project files are touched, and re-running is
# version-aware and idempotent — it updates the shapes when a newer
# release exists and leaves the settings alone (the paths never change).
#
# Usage (any directory — nothing is written to the current one):
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.sh | bash
#
# Windows 11 (PowerShell): use the twin script instead —
#   irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex
#
#   bash setup-vscode.sh                  # latest release -> ~/.drawio-shapes
#   bash setup-vscode.sh --dir ~/my-shapes
#   bash setup-vscode.sh --ref v4.0.0     # pin a tag, branch or commit
#   bash setup-vscode.sh --yes            # skip prompts (defaults everywhere)
#
# Your settings.json is backed up to settings.json.hwc-backup-<timestamp>
# before it is modified. VS Code user settings are JSONC; the rewrite
# normalizes formatting, so keep the backup if yours had comments.
set -eu

LC_ALL=C
export LC_ALL

REPO="wallacelw/drawio-libraries"
EXT_ID="hediet.vscode-drawio"
MARKET="https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio"
VSCODE_DL="https://code.visualstudio.com/download"
REF=""
SHAPES=""
YES=""

# sha256sum (Linux) or shasum -a 256 (macOS) — whichever is available
SHA_BIN=""
if command -v sha256sum >/dev/null 2>&1; then SHA_BIN="sha256sum"
elif command -v shasum >/dev/null 2>&1; then SHA_BIN="shasum -a 256"; fi
sha_check() {
    if [ "$SHA_BIN" = "sha256sum" ]; then sha256sum --quiet -c "$1";
    else shasum -a 256 -c "$1"; fi
}

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    BOLD="\033[1m"; DIM="\033[2m"; GREEN="\033[32m"; RST="\033[0m"
else
    BOLD=""; DIM=""; GREEN=""; RST=""
fi
LINE=42

usage() {
    cat <<'EOF'
setup-vscode.sh — set up VS Code + the Draw.io Integration extension +
the Huawei Cloud draw.io libraries, on THIS machine (user level).

Run it where you edit diagrams (your laptop/desktop). It asks for up to
three steps and skips whatever is already in place:
  1. VS Code (offered via winget / snap / package if missing)
  2. the Draw.io Integration extension (offered via the VS Code CLI)
  3. the shapes package (path of your choice, default ~/.drawio-shapes)
     wired into your VS Code user settings (absolute paths)

User settings apply to every window, including Remote-SSH workspaces.
Your settings.json is backed up before it is modified. Re-running is
version-aware and idempotent.

Usage:
  bash setup-vscode.sh                  # latest release -> ~/.drawio-shapes
  bash setup-vscode.sh --dir ~/my-shapes # custom shapes directory
  bash setup-vscode.sh --ref v4.0.0     # pin a tag, branch or commit
  bash setup-vscode.sh --yes            # skip prompts (defaults everywhere)

Windows 11 (PowerShell): use the twin script instead —
  irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex
EOF
}

die() { echo "setup-vscode.sh: $*" >&2; exit 2; }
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

# Ask a yes/no question (reads /dev/tty so it works via curl | bash).
# Accepts by default: Enter = yes; an explicit n declines.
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

# Ask for a value with a default (prompt to stderr so callers can capture
# the answer; reads /dev/tty; --yes takes the default).
ask() {
    printf '%s [%s] ' "$1" "$2" >&2
    if [ -n "$YES" ]; then
        printf '%s\n' "$2" >&2
        printf '%s\n' "$2"
        return 0
    fi
    if ! read -r ans 2>/dev/null </dev/tty; then
        printf '%s\n' "$2" >&2
        printf '%s\n' "$2"
        return 0
    fi
    if [ -n "$ans" ]; then
        printf '%s\n' "$ans" >&2
        printf '%s\n' "$ans"
    else
        printf '%s\n' "$2" >&2
        printf '%s\n' "$2"
    fi
}

count() { if [ -n "$1" ]; then printf '%s\n' "$1" | wc -l | tr -d ' '; else echo 0; fi }

pkg_counts() {
    _libs=$(find "$1/libraries" -name '*.xml' | wc -l | tr -d ' ')
    _icons=$(find "$1/icons" -type f | wc -l | tr -d ' ')
    _groups=$(find "$1/groups" -name '*.xml' | wc -l | tr -d ' ')
    echo "$_libs libraries · $_icons icons · $_groups groups"
}

# --- agent-doc template (package README) ---------------------------------------
# The package README is a reviewable file in the repository
# (agents/README.md); the installer copies it verbatim: from the release
# tarball when one is fetched, else from raw.githubusercontent.com at
# the pinned ref, else from main (with a warning that the docs may be
# newer than the package).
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

# get_readme_tpl -> sets TPL_PATH and returns 0, or returns 1. Not a
# command substitution: the main-fallback warning flag must persist here.
get_readme_tpl() {
    TPL_PATH=""
    # 1. the release tarball (extracted during staging)
    if [ -n "$ROOT_DIR" ] && [ -f "$TMP/$ROOT_DIR/agents/README.md" ]; then
        TPL_PATH="$TMP/$ROOT_DIR/agents/README.md"
        return 0
    fi
    # 2. raw.githubusercontent at the pinned ref, 3. at main (warned once)
    _ref_enc="$(printf '%s' "$REF" | sed 's|/|%2F|g')"
    for _src in "$_ref_enc" main; do
        if [ "$_src" = main ] && [ "$TPL_FROM_MAIN" = 0 ]; then
            TPL_FROM_MAIN=1
            sub "  note: agent docs fetched from main - they may be newer than package @ $REF"
        fi
        if tpl_fetch "https://raw.githubusercontent.com/$REPO/$_src/agents/README.md" "$TMP/tpl-README.md" \
                && [ -s "$TMP/tpl-README.md" ] \
                && head -c 1 "$TMP/tpl-README.md" | grep -qF '#'; then
            TPL_PATH="$TMP/tpl-README.md"
            return 0
        fi
    done
    return 1
}

while [ $# -gt 0 ]; do
    case "$1" in
        --ref) [ $# -ge 2 ] || die "--ref needs a value"; REF=$2; shift 2 ;;
        --dir) [ $# -ge 2 ] || die "--dir needs a value"; SHAPES=$2; shift 2 ;;
        -y|--yes) YES=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "setup-vscode.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done
case "$REF" in
    *[!A-Za-z0-9._/-]*|*..*) die "--ref must be a tag or branch name (got: $REF)" ;;
esac

# --- platform ---------------------------------------------------------------------
OS="linux"
case "$(uname -s)" in
    Linux*)
        if grep -qi microsoft /proc/version 2>/dev/null; then OS="wsl"; fi ;;
    MINGW*|MSYS*|CYGWIN*)
        OS="windows" ;;
    Darwin*)
        OS="macos" ;;
    *) die "unsupported platform: $(uname -s)" ;;
esac

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

# --- user settings path per editor variant ----------------------------------------
# $1 = code | code-insiders | codium | cursor
editor_settings() {
    case "$OS" in
        linux|wsl) base="$HOME/.config" ;;
        macos)     base="$HOME/Library/Application Support" ;;
        windows)   base="${APPDATA:-$HOME/AppData/Roaming}" ;;
    esac
    case "$1" in
        code)          printf '%s/Code/User/settings.json' "$base" ;;
        code-insiders) printf '%s/Code - Insiders/User/settings.json' "$base" ;;
        codium)        printf '%s/VSCodium/User/settings.json' "$base" ;;
        cursor)        printf '%s/Cursor/User/settings.json' "$base" ;;
    esac
}

# extensions dir per editor variant (detection without a CLI)
editor_extdir() {
    case "$1" in
        code)          printf '%s/.vscode/extensions' "$HOME" ;;
        code-insiders) printf '%s/.vscode-insiders/extensions' "$HOME" ;;
        codium)        printf '%s/.vscode-oss/extensions' "$HOME" ;;
        cursor)        printf '%s/.cursor/extensions' "$HOME" ;;
    esac
}

# Native path for settings entries (Windows wants C:/...; MSYS cygpath -m
# converts; elsewhere the POSIX path is already right).
native_path() {
    if [ "$OS" = "windows" ] && command -v cygpath >/dev/null 2>&1; then
        cygpath -m "$1"
    else
        printf '%s' "$1"
    fi
}

hdr "Huawei Cloud draw.io — VS Code setup"
sub "  machine: $(uname -s) ($OS) · user: $HOME"
echo

# Under WSL, VS Code lives on the Windows side and reads Windows-side
# user settings — wiring the Linux side has no effect. Point at the
# PowerShell one-liner instead of doing useless work.
if [ "$OS" = "wsl" ]; then
    sub "  running under WSL — VS Code lives on the Windows side and reads"
    sub "  Windows-side user settings, so wiring the Linux side has no effect."
    sub "  Run the PowerShell one-liner on Windows instead:"
    sub "    irm https://raw.githubusercontent.com/$REPO/main/tools/setup-vscode.ps1 | iex"
    exit 0
fi

# --- resolve the release -----------------------------------------------------------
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

# --- step 1: VS Code ---------------------------------------------------------------
CLIS=""
CODE_CLI=""
for cli in code code-insiders codium cursor; do
    command -v "$cli" >/dev/null 2>&1 || continue
    CLIS="${CLIS:+$CLIS, }$cli"
    [ -z "$CODE_CLI" ] && CODE_CLI="$cli"
done

VSCODE_SEEN=0
[ -n "$CLIS" ] && VSCODE_SEEN=1
if [ "$VSCODE_SEEN" = 0 ]; then
    for v in code code-insiders codium cursor; do
        if [ -d "$(editor_extdir "$v")" ]; then VSCODE_SEEN=1; fi
    done
fi

echo
hdr "  1) VS Code"
if [ "$VSCODE_SEEN" = 1 ]; then
    if [ -n "$CLIS" ]; then
        ok "  already installed — CLI on PATH: $CLIS"
    else
        sub "  installed (extensions dir found) but no CLI on PATH"
        sub "  → add it: open VS Code, run the command"
        sub "    \"Shell Command: Install 'code' command in PATH\", then re-run"
    fi
else
    sub "  not detected"
    INST_CMD=""
    case "$OS" in
        windows)
            if command -v winget >/dev/null 2>&1; then
                # --scope user = the User Installer the download page offers
                # by default — no elevation needed
                INST_CMD="winget install --id Microsoft.VisualStudioCode -e --scope user --accept-package-agreements --accept-source-agreements"
            fi ;;
        linux)
            if command -v snap >/dev/null 2>&1; then
                INST_CMD="sudo snap install code --classic"
            elif command -v apt >/dev/null 2>&1; then
                INST_CMD="curl -fsSL 'https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64' -o /tmp/vscode.deb && sudo apt install /tmp/vscode.deb"
            elif command -v dnf >/dev/null 2>&1; then
                INST_CMD="curl -fsSL 'https://code.visualstudio.com/sha/download?build=stable&os=linux-rpm-x64' -o /tmp/vscode.rpm && sudo dnf install /tmp/vscode.rpm"
            fi ;;
    esac
    if [ -n "$INST_CMD" ]; then
        sub "  → this will run (it may ask for your password):"
        sub "      $INST_CMD"
        if [ -n "$YES" ] || confirm "Install VS Code now?"; then
            begin "  Installing VS Code"
            if sh -c "$INST_CMD" </dev/null; then
                end "done — restart your terminal, then re-run this script"
                exit 0
            fi
            end "FAILED (see output above)"
            sub "  install it yourself: $VSCODE_DL — then re-run this script"
            exit 1
        fi
        sub "  skipped — install it yourself: $VSCODE_DL — then re-run this script"
        exit 1
    else
        sub "  no automatic installer for this platform — install it from:"
        sub "      $VSCODE_DL"
        sub "  then re-run this script"
        exit 1
    fi
fi

# --- step 2: the Draw.io Integration extension --------------------------------------
EXT="missing"
EXT_VIA=""
EXT_EDITOR=""
EXT_PAT="$(printf '%s' "$EXT_ID" | sed 's/[.]/\\./g')"
for cli in code code-insiders codium cursor; do
    command -v "$cli" >/dev/null 2>&1 || continue
    if [ -z "$EXT_VIA" ]; then
        if "$cli" --list-extensions 2>/dev/null | grep -Eqi "^$EXT_PAT(@|$)"; then
            EXT_VIA="$cli --list-extensions"
            EXT_EDITOR="$cli"
        fi
    fi
done
if [ -z "$EXT_VIA" ]; then
    for v in code code-insiders codium cursor; do
        d="$(editor_extdir "$v")"
        [ -d "$d" ] || continue
        if [ -z "$EXT_VIA" ]; then
            for p in "$d"/hediet.vscode-drawio-*; do
                if [ -e "$p" ]; then EXT_VIA="$d"; EXT_EDITOR="$v"; break; fi
            done
        fi
    done
fi
[ -n "$EXT_VIA" ] && EXT="installed"

# the editor whose settings we wire: where the extension lives, else the
# first CLI on PATH, else the first one with a settings file
WIRE_EDITOR="${EXT_EDITOR:-$CODE_CLI}"
if [ -z "$WIRE_EDITOR" ]; then
    for v in code code-insiders codium cursor; do
        [ -f "$(editor_settings "$v")" ] && WIRE_EDITOR="$v" && break
    done
fi

echo
hdr "  2) Draw.io Integration extension"
if [ "$EXT" = "installed" ]; then
    ok "  already installed (detected via $EXT_VIA)"
else
    sub "  not installed"
    if [ -n "$CODE_CLI" ]; then
        sub "  → this will run: $CODE_CLI --install-extension $EXT_ID"
        if [ -n "$YES" ] || confirm "Install the extension now?"; then
            begin "  Installing extension"
            if "$CODE_CLI" --install-extension "$EXT_ID"; then
                end "done"
                EXT="installed"
                EXT_EDITOR="$CODE_CLI"
                WIRE_EDITOR="${WIRE_EDITOR:-$CODE_CLI}"
            else
                end "FAILED (see output above)"
                sub "  install it yourself: $MARKET — then re-run this script"
                exit 1
            fi
        else
            sub "  skipped — install it yourself: $MARKET — then re-run this script"
            exit 1
        fi
    else
        sub "  no VS Code CLI on PATH — install it yourself:"
        sub "      $MARKET"
        sub "  then re-run this script"
        exit 1
    fi
fi

# --- step 3: shapes + config ---------------------------------------------------------
# default shapes path: the one already in your settings, else ~/.drawio-shapes
DEF_SHAPES="$HOME/.drawio-shapes"
SETTINGS_FILE=""
[ -n "$WIRE_EDITOR" ] && SETTINGS_FILE="$(editor_settings "$WIRE_EDITOR")"

PY_OK=0
command -v python3 >/dev/null 2>&1 && PY_OK=1

cat > "$TMP/wire-user.py" <<'PYEOF'
import json, sys
from pathlib import Path

# argv: <mode> <shapes-dir> <settings.json> [native-shapes-dir]
mode, shapes, settings = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
native = sys.argv[4] if len(sys.argv) > 4 else str(shapes)
KEY = "hediet.vscode-drawio.customLibraries"
OURS = "hwc-"  # entryId prefix every entry of ours carries

def load_jsonc(path):
    if not path.exists():
        return None
    text = path.read_text(encoding="utf-8-sig")
    out, i, n = [], 0, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1]); i += 2; continue
            if c == '"':
                in_str = False
            i += 1
        elif c == '"':
            in_str = True; out.append(c); i += 1
        elif text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j == -1 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j == -1 else j + 2
        else:
            out.append(c); i += 1
    try:
        return json.loads(strip_trailing_commas("".join(out)))
    except json.JSONDecodeError:
        return None

def strip_trailing_commas(text):
    # VS Code tolerates trailing commas in settings.json; json.loads does
    # not. Drop commas followed only by whitespace up to a closing brace
    # or bracket (never inside a string literal).
    out, i, n = [], 0, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1]); i += 2; continue
            if c == '"':
                in_str = False
            i += 1
        elif c == '"':
            in_str = True; out.append(c); i += 1
        elif c == ",":
            j = i + 1
            while j < n and text[j] in " \t\r\n":
                j += 1
            if j < n and text[j] in "}]":
                i += 1
            else:
                out.append(c); i += 1
        else:
            out.append(c); i += 1
    return "".join(out)

def write_json(path, data):
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    tmp.replace(path)

def our_entries():
    # All libraries share ONE entryId: the extension groups custom
    # libraries by entryId, so More Shapes shows a single checkbox
    # ("hwc-shapes") that enables every library at once. The prefix
    # keeps our entries recognizable for refreshes.
    entries = []
    for lib in sorted((shapes / "libraries").glob("*.xml")):
        entries.append({
            "entryId": "hwc-shapes",
            "libName": lib.stem,
            "file": native.rstrip("/") + "/" +
                    lib.relative_to(shapes).as_posix(),
        })
    assert entries, "no libraries found"
    return entries

def is_ours(e):
    # ours: entryId carries our prefix (any path — the user may have moved
    # the shapes), or the file points into this install's libraries/
    if not isinstance(e, dict):
        return False
    eid = e.get("entryId")
    if isinstance(eid, str) and eid.startswith(OURS):
        return True
    f = e.get("file")
    return isinstance(f, str) and f.startswith(native.rstrip("/") + "/libraries/")

if mode == "default-path":
    # print the shapes dir already referenced in settings, if any
    sdata = load_jsonc(settings)
    if isinstance(sdata, dict):
        libs = sdata.get(KEY)
        if isinstance(libs, list):
            for e in libs:
                if isinstance(e, dict) and isinstance(e.get("entryId"), str) \
                        and e["entryId"].startswith(OURS) \
                        and isinstance(e.get("file"), str):
                    print(e["file"][: e["file"].rfind("/libraries/")])
                    sys.exit(0)
    sys.exit(1)

entries = our_entries()
ids = {e["entryId"] for e in entries}

if mode == "status":
    if not settings.exists():
        print(f"settings=absent expected={len(entries)} missing={len(entries)} stale=0 user=0")
        sys.exit(0)
    sdata = load_jsonc(settings)
    if sdata is None:
        print(f"settings=unparsable expected={len(entries)} missing={len(entries)} stale=0 user=0")
        sys.exit(0)
    libs = sdata.get(KEY)
    libs = libs if isinstance(libs, list) else []
    ours = [e for e in libs if is_ours(e)]
    good = [e for e in ours if e.get("entryId") in ids]
    good_ids = {e.get("entryId") for e in good}
    missing = sum(1 for e in entries if e["entryId"] not in good_ids)
    stale = len(ours) - len(good)
    user = len(libs) - len(ours)
    state = "ok" if (missing == 0 and stale == 0) else "refresh"
    print(f"settings={state} expected={len(entries)} missing={missing} stale={stale} user={user}")
    sys.exit(0)

# apply
sdata = load_jsonc(settings)
if sdata is None and settings.exists():
    print("WARNING: settings.json exists but could not be parsed — it was"
          " left untouched; paste this array under the key"
          f" \"{KEY}\" manually:", file=sys.stderr)
    print(json.dumps(entries, indent=2), file=sys.stderr)
    print("status=manual", end="")
    sys.exit(0)

if settings.exists():
    bak = settings.with_name(
        settings.name + ".hwc-backup-" +
        __import__("datetime").datetime.now().strftime("%Y%m%d-%H%M%S"))
    bak.write_bytes(settings.read_bytes())

data = sdata if sdata is not None else {}
libs = data.get(KEY)
if not isinstance(libs, list):
    libs = []
    data[KEY] = libs
kept = len([e for e in libs if not is_ours(e)])
libs[:] = [e for e in libs if not is_ours(e)]
libs.extend(entries)
settings.parent.mkdir(parents=True, exist_ok=True)
write_json(settings, data)
print(f"status=wired kept={kept} total={len(entries)}", end="")
PYEOF

if [ "$PY_OK" = 1 ] && [ -n "$SETTINGS_FILE" ] && [ -z "$SHAPES" ]; then
    prev="$(python3 "$TMP/wire-user.py" default-path "$DEF_SHAPES" "$SETTINGS_FILE" 2>/dev/null || true)"
    [ -n "$prev" ] && DEF_SHAPES="$prev"
fi

echo
hdr "  3) shapes + config"
if [ -z "$SHAPES" ]; then
    SHAPES="$(ask "Install the shapes where?" "$DEF_SHAPES")"
    echo "  → $SHAPES"
fi
case "$SHAPES" in
    '~'|'~/'*) SHAPES="$HOME${SHAPES#"~"}" ;;   # expand ~ the prompt cannot
    '~'*)      die "cannot expand '~other-user' paths — use the absolute path" ;;
esac
case "$SHAPES" in
    /*) ;;
    *)  die "the shapes path must be absolute (got: $SHAPES)" ;;
esac

# existing installation at that path?
INSTALLED=""
[ -f "$SHAPES/.version" ] && INSTALLED="$(tr -d '\r' < "$SHAPES/.version")"
PKG="new"
if [ -n "$INSTALLED" ] || [ -e "$SHAPES/libraries" ]; then
    if [ "$INSTALLED" = "$REF" ]; then PKG="uptodate"; else PKG="update"; fi
fi
# at the right version: check integrity — modified/missing files -> repair
MOD_LIST=""; MISS_LIST=""; MOD_N=0; MISS_N=0
if [ "$PKG" = "uptodate" ] && [ -f "$SHAPES/.sha256" ] && [ -n "$SHA_BIN" ]; then
    ( cd "$SHAPES" && sha_check .sha256 ) > "$TMP/verify.out" 2>&1 || true
    MOD_LIST="$(sed -n 's/: FAILED$//p' "$TMP/verify.out" || true)"
    MISS_LIST="$(sed -n 's/: FAILED open or read$//p' "$TMP/verify.out" || true)"
    MOD_N=$(count "$MOD_LIST")
    MISS_N=$(count "$MISS_LIST")
    if [ "$MOD_N" -gt 0 ] || [ "$MISS_N" -gt 0 ]; then PKG="repair"; fi
fi
README_RESTORED=0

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
    ROOT_DIR="$(tar -tzf "$TMP/shapes.tar.gz" | head -n 1 | cut -d/ -f1)"
    tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" \
        "$ROOT_DIR/libraries" "$ROOT_DIR/src/icons" "$ROOT_DIR/src/groups"
    # agent-doc templates ride in the tarball too; pre-v6.5 refs lack
    # agents/, so this extract is tolerated to fail (get_readme_tpl then
    # falls back to raw.githubusercontent.com)
    tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" "$ROOT_DIR/agents" 2>/dev/null || true
    STAGE="$TMP/stage"
    mkdir -p "$STAGE"
    mv "$TMP/$ROOT_DIR/libraries" "$STAGE/libraries"
    mv "$TMP/$ROOT_DIR/src/icons"  "$STAGE/icons"
    mv "$TMP/$ROOT_DIR/src/groups" "$STAGE/groups"
    rm -f "$STAGE/groups/manifest.json"   # build metadata, not package content
    get_readme_tpl || die "could not fetch the package README template"
    cp "$TPL_PATH" "$STAGE/README.md"
    if [ -n "$SHA_BIN" ]; then
        ( cd "$STAGE" && find libraries icons groups -type f -exec $SHA_BIN {} + \
            && $SHA_BIN README.md ) \
            | awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print h "  " $0 }' \
            | LC_ALL=C sort -k2 > "$TMP/stage.sha256"
    fi
    end "$(du -h "$TMP/shapes.tar.gz" | cut -f1) — nothing is written before you confirm"
fi

# settings status
SETTINGS_STATE="nopython"; WEXP=0; WMISS=0; WSTALE=0; WUSER=0
NATIVE_SHAPES="$(native_path "$SHAPES")"
if [ "$PY_OK" = 1 ] && [ -n "$SETTINGS_FILE" ]; then
    SRC="$SHAPES"; [ -n "$STAGE" ] && SRC="$STAGE"
    STAT="$(python3 "$TMP/wire-user.py" status "$SRC" "$SETTINGS_FILE" "$NATIVE_SHAPES")"
    for kv in $STAT; do
        case "$kv" in
            settings=*) SETTINGS_STATE="${kv#settings=}" ;;
            expected=*) WEXP="${kv#expected=}" ;;
            missing=*)  WMISS="${kv#missing=}" ;;
            stale=*)    WSTALE="${kv#stale=}" ;;
            user=*)     WUSER="${kv#user=}" ;;
        esac
    done
elif [ "$PY_OK" != 1 ] && [ -n "$SETTINGS_FILE" ] && [ -f "$SETTINGS_FILE" ]; then
    # no python3: rough check — enough of our entryIds already in the file?
    _src="$SHAPES"; [ -n "$STAGE" ] && _src="$STAGE"
    _want=$(find "$_src/libraries" -name '*.xml' 2>/dev/null | wc -l | tr -d ' ')
    _have=$(grep -c '"entryId": "hwc-' "$SETTINGS_FILE" 2>/dev/null) || _have=0
    if [ "$_want" -gt 0 ] && [ "$_have" -ge "$_want" ]; then
        SETTINGS_STATE="ok"; WEXP="$_want"
    fi
fi

PKG_PENDING=0
[ "$PKG" != "uptodate" ] && PKG_PENDING=1
WIRE_PENDING=0
if [ -n "$SETTINGS_FILE" ]; then
    [ "$SETTINGS_STATE" = "ok" ] || WIRE_PENDING=1
fi

# --- nothing to do? --------------------------------------------------------------------
if [ "$PKG_PENDING" = 0 ] && [ "$WIRE_PENDING" = 0 ]; then
    if [ -d "$SHAPES/libraries" ] && [ ! -f "$SHAPES/README.md" ]; then
        if get_readme_tpl; then
            cp "$TPL_PATH" "$SHAPES/README.md"
            sub "  README.md — restored (was missing)"
        else
            echo
            echo "WARNING: $SHAPES/README.md is missing and could not be restored"
            echo "without network - the package is incomplete. Re-run with"
            echo "network access, or without --ref to upgrade."
            exit 1
        fi
    fi
    echo
    ok "Everything is up to date — nothing to do."
    sub "  shapes @ $SHAPES ($REF)"
    sub "  settings — $SETTINGS_FILE already wired ($WEXP libraries)"
    sub "  re-run after a new release to update the shapes"
    exit 0
fi

# --- plan ------------------------------------------------------------------------------
echo
hdr "  Plan:"
sub "    shapes   — $SHAPES"
case "$PKG" in
    new)     sub "               new install @ $REF ($(pkg_counts "$STAGE"))" ;;
    update)  sub "               update ${INSTALLED:-existing} → $REF" ;;
    repair)  sub "               restore $((MOD_N + MISS_N)) modified/missing file(s) @ $REF" ;;
    uptodate) sub "               up to date @ $REF (nothing to do)" ;;
esac
if [ "$PKG" = "uptodate" ] && [ -d "$SHAPES/libraries" ] && [ ! -f "$SHAPES/README.md" ]; then
    sub "               README.md missing — will be restored"
fi
if [ -n "$SETTINGS_FILE" ]; then
    sub "    settings — $SETTINGS_FILE"
    case "$SETTINGS_STATE" in
        ok)        sub "               already wired ($WEXP libraries) — nothing to do" ;;
        absent)    sub "               will add $WEXP library entries (backup first)" ;;
        refresh)   sub "               will refresh: add $WMISS missing, remove $WSTALE stale → $WEXP correct" ;;
        unparsable) sub "               could not parse — will print a manual snippet" ;;
        nopython)  sub "               python3 not found — will print a manual snippet" ;;
    esac
    [ "$WUSER" -gt 0 ] && sub "               (your $WUSER custom entries are kept)"
else
    sub "    settings — no editor detected to wire (should not happen — report this)"
fi

# --- prompts ----------------------------------------------------------------------------
DO_PKG=0
if [ "$PKG_PENDING" = 1 ]; then
    echo
    case "$PKG" in
        new)    Q="Install the shapes @ $REF into $SHAPES?" ;;
        update) Q="Update the shapes in $SHAPES to $REF?" ;;
        repair) Q="Restore the modified/missing shapes files in $SHAPES?" ;;
    esac
    if [ -n "$YES" ] || confirm "$Q"; then
        DO_PKG=1
    else
        sub "  Skipped — $SHAPES left unchanged."
    fi
fi
DO_WIRE=0
if [ "$WIRE_PENDING" = 1 ]; then
    echo
    if [ -n "$YES" ] || confirm "Wire the libraries into your VS Code user settings? ($SETTINGS_FILE — backup first)"; then
        DO_WIRE=1
    else
        sub "  Skipped — $SETTINGS_FILE left unchanged."
    fi
fi

# self-heal the agent README on an existing install — only after consent
# (new/update installs ship it in the package anyway)
if { [ "$DO_PKG" = 1 ] || [ "$DO_WIRE" = 1 ]; } \
        && [ -d "$SHAPES/libraries" ] && [ ! -f "$SHAPES/README.md" ]; then
    if get_readme_tpl; then
        cp "$TPL_PATH" "$SHAPES/README.md"
        README_RESTORED=1
    else
        sub "  WARNING: $SHAPES/README.md missing and could not be restored (offline)"
    fi
fi

# --- apply --------------------------------------------------------------------------------
if [ "$DO_PKG" = 1 ]; then
    case "$PKG" in
        new)
            begin "  Installing"
            mkdir -p "$SHAPES"
            mv "$STAGE/libraries" "$STAGE/icons" "$STAGE/groups" "$STAGE/README.md" "$SHAPES/"
            end "$(pkg_counts "$SHAPES")"
            ;;
        update)
            begin "  Updating"
            cp -R "$STAGE/libraries" "$STAGE/icons" "$STAGE/groups" "$SHAPES/"
            cp "$STAGE/README.md" "$SHAPES/README.md"
            if [ -f "$TMP/stage.sha256" ] && [ -f "$SHAPES/.sha256" ]; then
                # remove only files the OLD package shipped (its .sha256)
                # that the new one does not — user extras are untouched
                awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print }' "$TMP/stage.sha256" \
                    | LC_ALL=C sort > "$TMP/paths.new"
                awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print }' "$SHAPES/.sha256" \
                    | LC_ALL=C sort > "$TMP/paths.old"
                comm -23 "$TMP/paths.old" "$TMP/paths.new" | while IFS= read -r f; do
                    rm -f "$SHAPES/$f"
                done
                find "$SHAPES/libraries" "$SHAPES/icons" "$SHAPES/groups" \
                    -type d -empty -delete 2>/dev/null || true
            fi
            end "$(pkg_counts "$SHAPES")"
            ;;
        repair)
            begin "  Restoring"
            { printf '%s\n' "$MOD_LIST"; printf '%s\n' "$MISS_LIST"; } \
                | while IFS= read -r f; do
                    [ -n "$f" ] || continue
                    mkdir -p "$SHAPES/$(dirname "$f")"
                    cp "$STAGE/$f" "$SHAPES/$f"
                done
            end "$((MOD_N + MISS_N)) file(s) restored"
            ;;
    esac
    begin "  Stamping"
    printf '%s\n' "$REF" > "$SHAPES/.version"
    if [ -f "$TMP/stage.sha256" ]; then
        cp "$TMP/stage.sha256" "$SHAPES/.sha256"
        end ".version = $REF · .sha256"
    else
        end ".version = $REF"
    fi
    if [ -f "$SHAPES/.sha256" ] && [ -n "$SHA_BIN" ]; then
        begin "  Verifying"
        if ( cd "$SHAPES" && sha_check .sha256 ) >/dev/null 2>&1; then
            end "$(wc -l < "$SHAPES/.sha256" | tr -d ' ') files OK"
        else
            end "FAILED"
            die "integrity check failed — .sha256 does not match the installed files"
        fi
    fi
fi
if [ "$DO_WIRE" = 1 ]; then
    begin "  Wiring settings"
    if [ "$PY_OK" = 1 ]; then
        W="$(python3 "$TMP/wire-user.py" apply "$SHAPES" "$SETTINGS_FILE" "$NATIVE_SHAPES")"
        case "$W" in
            status=wired*)
                _kept="${W#status=wired kept=}"; _kept="${_kept%% *}"
                _tot="${W##*total=}"
                if [ "$_kept" = "0" ]; then
                    end "done — $_tot libraries wired"
                else
                    end "done — $_tot libraries wired ($_kept user entries kept)"
                fi
                ;;
            *) end "manual (see snippet above)" ;;
        esac
    else
        echo "python3 not found — paste this into $SETTINGS_FILE:" >&2
        echo "under \"hediet.vscode-drawio.customLibraries\":" >&2
        for lib in "$SHAPES"/libraries/*.xml; do
            base="$(basename "$lib")"
            name="${base%.xml}"
            id="hwc-shapes"
            printf '  {"entryId": "%s", "libName": "%s", "file": "%s/libraries/%s"},\n' \
                "$id" "$name" "$NATIVE_SHAPES" "$base" >&2
        done | sed '$s/,$//' >&2
        end "manual (snippet above)"
    fi
fi

# --- done -----------------------------------------------------------------------------------
APPLIED=0
[ "$DO_PKG" = 1 ] && APPLIED=1
[ "$DO_WIRE" = 1 ] && APPLIED=1
[ "$README_RESTORED" = 1 ] && APPLIED=1
if [ "$APPLIED" != 1 ]; then
    echo
    echo "Aborted — nothing was changed."
    exit 1
fi

echo
ok "Done — $REPO@$REF"
if [ "$DO_PKG" = 1 ]; then
    sub "  shapes @ $SHAPES ($REF)"
elif [ "$README_RESTORED" = 1 ]; then
    sub "  shapes @ $SHAPES (already $REF · README.md restored)"
else
    sub "  shapes @ $SHAPES (already $REF)"
fi
if [ "$DO_WIRE" = 1 ]; then
    sub "  settings — $SETTINGS_FILE (user level; applies to every window,"
    sub "    including Remote-SSH workspaces)"
    sub "  reload the VS Code window, then show the shapes once:"
    sub "    left panel > More Shapes (+) > Custom Libraries > check 'hwc-shapes' > Apply"
    sub "  (the editor remembers the choice for every diagram you open)"
fi
sub "  re-run any time: it updates the shapes when a newer release exists"
