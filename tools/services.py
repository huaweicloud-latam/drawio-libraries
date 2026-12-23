#!/usr/bin/env python3
"""Generate SERVICES.md — the per-service catalog with icons and descriptions.

Reads src/manifest.json (icon order), src/libraries.json (library order),
src/descriptions.json (one-line blurbs) and src/sources.json (official page
per service) and writes SERVICES.md at the repo root: one section per
category with a table of icon, service name and description, the Groups
section, and the Sources section mapping every service to its official
page.

Usage:
  python3 tools/services.py          # write SERVICES.md
  python3 tools/services.py --check  # diff generated vs on-disk, exit nonzero on drift
"""
import json
import re
import sys
import urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
OUT = ROOT / "SERVICES.md"


def github_slug(text: str) -> str:
    """Anchor slug matching GitHub's heading algorithm."""
    slug = text.strip().lower()
    slug = re.sub(r"[^\w\- ]", "", slug)
    return slug.replace(" ", "-")


def icon_img(category: str, filename: str, title: str) -> str:
    path = urllib.parse.quote(f"src/icons/{category}/{filename}", safe="/-_.")
    alt = title.replace("&", "&amp;").replace('"', "'")
    return f'<img src="{path}" width="24" height="24" alt="{alt}" />'


def source_link(url: str) -> str:
    """Markdown link to a service's official source, labelled by kind."""
    if url == "./LICENSE":
        return "Original artwork ([MIT License](./LICENSE))"
    if "huaweicloud.com/intl/en-us/product/" in url:
        label = "Product page"
    elif "support.huaweicloud.com/intl/en-us/" in url:
        label = "Documentation"
    elif "huaweicloud.com/product/" in url:
        label = "Product page (China)"
    elif "support.huaweicloud.com/" in url:
        label = "Documentation (China)"
    elif "developer.huawei.com" in url:
        label = "Developer portal"
    else:
        label = "Official page"
    return f"[{label}]({url})"


def check_data(manifest: dict, descs: dict, sources: dict) -> None:
    """Fail loudly on missing or orphan descriptions/sources — a blank
    cell in SERVICES.md is never acceptable."""
    problems = []
    icon_titles = {e["title"] for entries in manifest["categories"].values()
                   for e in entries}
    for label, data in (("descriptions.json [icons]", descs["icons"]),
                       ("sources.json", sources)):
        missing = sorted(icon_titles - set(data))
        orphans = sorted(set(data) - icon_titles)
        if missing:
            problems.append(f"{label}: no entry for {missing}")
        if orphans:
            problems.append(f"{label}: orphan entries {orphans}")
    groups = json.loads((SRC / "groups" / "manifest.json").read_text(encoding="utf-8"))
    group_titles = {g["title"] for g in groups}
    missing = sorted(group_titles - set(descs["groups"]))
    orphans = sorted(set(descs["groups"]) - group_titles)
    if missing:
        problems.append(f"descriptions.json [groups]: no entry for {missing}")
    if orphans:
        problems.append(f"descriptions.json [groups]: orphan entries {orphans}")
    if problems:
        sys.exit("DATA MISMATCH:\n  " + "\n  ".join(problems))


def generate() -> str:
    libs = json.loads((SRC / "libraries.json").read_text(encoding="utf-8"))
    manifest = json.loads((SRC / "manifest.json").read_text(encoding="utf-8"))
    descs = json.loads((SRC / "descriptions.json").read_text(encoding="utf-8"))
    sources = json.loads((SRC / "sources.json").read_text(encoding="utf-8"))
    check_data(manifest, descs, sources)

    lines = [
        "# Service catalog",
        "",
        "Every shape shipped in the [Huawei Cloud draw.io libraries](./README.md),",
        "with its icon and a one-line description. Catalog icons are the official",
        "color artwork from the Huawei Cloud console and product pages; the",
        "vendor-agnostic General icons are original artwork under the MIT",
        "License. Descriptions for catalog services come from the official",
        "product pages.",
        "",
        "Jump to a category:",
        "",
    ]
    cats = [spec["category"] for spec in libs.values() if spec["type"] == "icons"]
    cats.sort()
    jump = []
    for c in cats:
        n = len(manifest["categories"][c])
        jump.append(f"[{c}](#{github_slug(f'{c} ({n})')})")
    jump.append(f"[Groups (container shapes)]"
                f"(#{github_slug('Groups (container shapes)')})")
    jump.append("[Sources](#sources)")
    lines.append(" | ".join(jump))
    lines += ["", "---", ""]

    for cat in cats:
        entries = manifest["categories"][cat]
        lines.append(f"## {cat} ({len(entries)})")
        lines.append("")
        lines.append(f"{len(entries)} shapes — library file "
                      f"`libraries/HWC {cat}.xml`.")
        lines.append("")
        lines.append("| Icon | Service | Description |")
        lines.append("|---|---|---|")
        for e in entries:
            d = descs["icons"].get(e["title"], "")
            d = d.replace("|", "\\|")
            lines.append(f"| {icon_img(cat, e['file'], e['title'])} "
                         f"| **{e['title']}** | {d} |")
        lines.append("")

    groups = json.loads((SRC / "groups" / "manifest.json").read_text(encoding="utf-8"))
    groups = sorted(groups, key=lambda g: g["order"])
    lines += [
        "## Groups (container shapes)",
        "",
        "Architecture container shapes from the `HWC Groups` library — rendered",
        "below as they appear in draw.io. Groups behave as containers in the",
        "editor: nodes dropped inside become children and travel with the",
        "group when you move it.",
        "",
    ]
    for g in groups:
        d = descs["groups"].get(g["title"], "")
        path = urllib.parse.quote(f"img/groups/{g['title']}.svg", safe="/-_.")
        width = 480 if g["w"] > 200 else 320
        alt = g["title"].replace('"', "'")
        lines += [
            f"### {g['title']}",
            "",
            f'<img src="{path}" width="{width}" alt="{alt} group shape" />',
            "",
            d,
            "",
        ]

    sources = json.loads((SRC / "sources.json").read_text(encoding="utf-8"))
    lines += [
        "## Sources",
        "",
        "Where every service comes from: the official page its title,",
        "description and icon are taken from. General icons are original",
        "artwork under the [MIT License](./LICENSE).",
        "",
        "| Service | Official source |",
        "|---|---|",
    ]
    for cat in cats:
        for e in manifest["categories"][cat]:
            url = sources[e["title"]]
            lines.append(f"| **{e['title']}** | {source_link(url)} |")
    lines.append("")

    total = sum(len(v) for v in manifest["categories"].values())
    lines += [
        "---",
        "",
        f"*{total} icons in {len(cats)} categories plus "
        f"{len(groups)} groups. Regenerate with `python3 tools/services.py`.*",
        "",
    ]
    return "\n".join(lines)


def readme_summary() -> str:
    """Markdown table rows for the README contents section: one row per
    library (link + shape count), language-neutral. The header row is
    supplied by each README in its own language."""
    libs = json.loads((SRC / "libraries.json").read_text(encoding="utf-8"))
    manifest = json.loads((SRC / "manifest.json").read_text(encoding="utf-8"))
    cats = sorted(spec["category"] for spec in libs.values() if spec["type"] == "icons")
    lines = []
    for cat in cats:
        n = len(manifest["categories"][cat])
        lines.append(f"| [{cat}](./SERVICES.md#{github_slug(f'{cat} ({n})')}) | {n} |")
    n_groups = len(json.loads((SRC / "groups" / "manifest.json").read_text(encoding="utf-8")))
    lines.append(f"| [Groups](./SERVICES.md#{github_slug('Groups (container shapes)')}) | {n_groups} |")
    return "\n".join(lines)


def readme_rows(path: Path) -> list:
    """The library-contents table rows in a README (language-neutral)."""
    pat = re.compile(r"^\| \[[^\]]+\]\(\./SERVICES\.md#[^)]+\) \| \d+ \|$")
    return [l for l in path.read_text(encoding="utf-8").splitlines() if pat.match(l)]


def main() -> None:
    if "--format" in sys.argv[1:]:
        if "readme" in sys.argv[1:]:
            print(readme_summary())
        else:
            sys.exit("unknown --format (use 'readme')")
        return
    content = generate()
    if "--check" in sys.argv[1:]:
        problems = []
        existing = OUT.read_text(encoding="utf-8") if OUT.exists() else ""
        if existing != content:
            problems.append("SERVICES.md is out of date")
        expected = readme_summary().splitlines()
        for name in ("README.md", "README.pt.md"):
            if readme_rows(ROOT / name) != expected:
                problems.append(f"{name} library-contents table is out of date")
        if problems:
            print("DRIFT detected: " + "; ".join(problems) + ". "
                  "Run `python3 tools/services.py` and refresh the README "
                  "tables with `python3 tools/services.py --format readme`.")
            sys.exit(1)
        print("OK: SERVICES.md matches generated output.")
        print("OK: README.md / README.pt.md contents tables match generated output.")
    else:
        OUT.write_text(content, encoding="utf-8")
        print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()
