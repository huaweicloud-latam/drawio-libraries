#!/usr/bin/env python3
"""Generate one-click install links for the README.

Each link opens app.diagrams.net with a library loaded straight from
GitHub via raw.githubusercontent.com (pinned to a release tag). Multiple
libraries are joined with
`;U` in the `clibs` URL parameter, which draw.io splits and loads in order.

Usage:
  python3 tools/links.py                          # wallacelw @ latest tag
  python3 tools/links.py --repo user/repo --tag v4.0.0
  python3 tools/links.py --format markdown         # README table
  python3 tools/links.py --format json             # machine-readable
"""
import argparse
import json
import re
import sys
import urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIBRARIES = ROOT / "src" / "libraries.json"

APP = "https://app.diagrams.net/?splash=0&libs=0&clibs="


def latest_tag() -> str:
    import subprocess

    try:
        return subprocess.run(
            ["git", "describe", "--tags", "--abbrev=0"],
            capture_output=True,
            text=True,
            check=True,
            cwd=ROOT,
        ).stdout.strip() or "main"
    except subprocess.CalledProcessError:
        return "main"


def version_tuple(tag: str):
    """Numeric parts of a vX.Y[.Z] tag, or None if it does not parse."""
    m = re.fullmatch(r"v(\d+(?:\.\d+)*)", tag.strip())
    if not m:
        return None
    return tuple(int(p) for p in m.group(1).split("."))


def newer(tag_a: str, tag_b: str) -> bool:
    """True when tag_a sorts strictly after tag_b as a vX.Y[.Z] version."""
    va, vb = version_tuple(tag_a), version_tuple(tag_b)
    return va is not None and vb is not None and va > vb


def build(repo: str, tag: str) -> dict:
    libs = json.loads(LIBRARIES.read_text(encoding="utf-8"))
    entries = []
    for out_name in sorted(libs):
        display = out_name.removeprefix("HWC ").removesuffix(".xml").strip()
        cdn = f"https://raw.githubusercontent.com/{repo}/{tag}/libraries/{out_name}"
        entries.append(
            {
                "file": out_name,
                "name": display,
                "cdn": cdn,
                "oneclick": APP + "U" + urllib.parse.quote(cdn, safe=""),
            }
        )
    install_all = APP + ";".join("U" + urllib.parse.quote(e["cdn"], safe="") for e in entries)
    return {"repo": repo, "tag": tag, "libraries": entries, "install_all": install_all}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default="wallacelw/drawio-libraries")
    ap.add_argument("--tag", default=None)
    ap.add_argument("--format", choices=["markdown", "json", "plain"], default="plain")
    ap.add_argument("--check", action="store_true",
                    help="verify the READMEs' add-all links are self-consistent "
                         "and pinned to the latest tag")
    args = ap.parse_args()

    if args.check:
        # The check validates the tag the READMEs actually pin, so it works
        # on any checkout (a PR base may not carry the release tag at all).
        pattern = re.compile(
            r"\[[^]]*\]\((https://app\.diagrams\.net/\?splash=0&libs=0&clibs=[^)]+)\)")
        pin_re = re.compile(
            r"raw\.githubusercontent\.com/([^/]+/[^/]+)/([^/]+)/libraries/")
        drift = []
        pins = {}
        for name in ("README.md", "README.pt.md"):
            text = (ROOT / name).read_text(encoding="utf-8")
            m = pattern.search(text)
            if not m:
                drift.append(f"{name}: no add-all link found")
                continue
            pin = pin_re.search(urllib.parse.unquote(m.group(1)))
            if not pin or pin.group(1) != args.repo:
                drift.append(f"{name}: add-all link is not pinned to {args.repo}")
                continue
            pins[name] = args.tag or pin.group(2)
            if m.group(1) != build(args.repo, pins[name])["install_all"]:
                drift.append(f"{name}: add-all link does not match links.py "
                             f"output for {args.repo}@{pins[name]}")
        if len(set(pins.values())) > 1:
            drift.append("README.md and README.pt.md pin different tags "
                         f"({', '.join(sorted(set(pins.values())))})")
        if drift:
            print("DRIFT detected: " + "; ".join(drift) + ". "
                  "Regenerate with: python tools/links.py --repo "
                  f"{args.repo} --tag <tag> --format markdown")
            sys.exit(1)
        pin = pins["README.md"]
        latest = latest_tag()
        if newer(latest, pin):
            print(f"STALE PIN: the READMEs pin @{pin} but the latest tag is "
                  f"{latest}. Bump the pins in the same commit that cuts the "
                  "release. Regenerate with: python tools/links.py --repo "
                  f"{args.repo} --tag {latest} --format markdown")
            sys.exit(1)
        print(f"OK: README add-all links match {args.repo}@{pin} "
              f"(latest tag: {latest}).")
        return

    tag = args.tag or latest_tag()
    data = build(args.repo, tag)

    if args.format == "json":
        json.dump(data, sys.stdout, indent=2)
        print()
        return

    if args.format == "markdown":
        print(f"[**Add all libraries to draw.io**]({data['install_all']})")
        return

    for e in data["libraries"]:
        print(f"{e['name']}\n  URL:     {e['cdn']}\n  OneClick: {e['oneclick']}")
    print(f"\nInstall all:\n  {data['install_all']}")


if __name__ == "__main__":
    main()
