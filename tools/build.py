#!/usr/bin/env python3
"""Rebuild the libraries/*.xml draw.io libraries from the src/ source tree.

Usage:
  python3 tools/build.py          # write all libraries
  python3 tools/build.py --check  # diff generated vs on-disk, exit nonzero on drift
"""
import base64
import json
import sys
import urllib.parse
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTDIR = ROOT / "libraries"
SRC = ROOT / "src"
LIBRARIES = SRC / "libraries.json"
MANIFEST = SRC / "manifest.json"
GROUPS_MANIFEST = SRC / "groups" / "manifest.json"


def escape_html(text: str) -> str:
    """Apply the same one-level HTML escaping draw.io uses (& first)."""
    return (
        text.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
    )


def build_icons(out_name: str, category: str, manifest: dict) -> str:
    entries = manifest["categories"][category]
    lines = []
    for entry in entries:
        b64 = base64.b64encode((SRC / "icons" / category / entry["file"]).read_bytes())
        data = "data:image/svg+xml;base64," + b64.decode("ascii")
        obj = {
            "data": data,
            "w": entry["w"],
            "h": entry["h"],
            "title": escape_html(entry["title"]),
            "aspect": entry["aspect"],
        }
        lines.append(json.dumps(obj, separators=(",", ":"), ensure_ascii=False))
    return "<mxlibrary>[\n" + ",\n".join(lines) + "\n]</mxlibrary>\n"


def drawio_entry_xml(xmltext: str) -> str:
    """Encode an mxGraphModel the way draw.io library entries expect:
    base64(raw-deflate(urlencode(xml))) — the exact inverse of draw.io's
    Graph.decompress (atob -> inflateRaw -> decodeURIComponent). A plain
    XML string here makes draw.io fail to load the entry."""
    encoded = urllib.parse.quote(xmltext, safe="")
    compressor = zlib.compressobj(9, zlib.DEFLATED, -15)
    deflated = compressor.compress(encoded.encode("utf-8")) + compressor.flush()
    return base64.b64encode(deflated).decode("ascii")


def build_groups() -> str:
    manifest = sorted(
        json.loads(GROUPS_MANIFEST.read_text(encoding="utf-8")),
        key=lambda g: g["order"],
    )
    arr = []
    for g in manifest:
        xmltext = (SRC / "groups" / g["filename"]).read_text(encoding="utf-8")
        arr.append(
            {
                "xml": drawio_entry_xml(xmltext),
                "w": g["w"],
                "h": g["h"],
                "aspect": "fixed",
                "title": g["title"],
            }
        )
    return "<mxlibrary>" + json.dumps(arr, indent=2, ensure_ascii=False) + "</mxlibrary>"


def generate(libs: dict, manifest: dict) -> dict:
    outputs = {}
    for out_name, spec in libs.items():
        if spec["type"] == "icons":
            outputs[OUTDIR / out_name] = build_icons(out_name, spec["category"], manifest)
        elif spec["type"] == "groups":
            outputs[OUTDIR / out_name] = build_groups()
        else:
            sys.exit(f"unknown library type: {spec['type']}")
    return outputs


def validate_outputs(outputs: dict) -> None:
    """Regression guard: every library entry must be in a format draw.io can
    load — `xml` entries must decode as base64(raw-deflate(urlencode(model)))
    to valid XML, `data` entries must be image data URIs. A plain XML string
    in `xml` once shipped a groups library draw.io could not load."""
    problems = []
    for path, content in outputs.items():
        inner = content.strip()[len("<mxlibrary>"):-len("</mxlibrary>")]
        for i, entry in enumerate(json.loads(inner)):
            if "xml" in entry:
                try:
                    blob = base64.b64decode(entry["xml"], validate=True)
                    text = urllib.parse.unquote(zlib.decompress(blob, -15).decode("utf-8"))
                    if not text.lstrip().startswith("<"):
                        raise ValueError("decompressed payload is not XML")
                except Exception as e:
                    problems.append(f"{path.name} entry {i} ({entry.get('title')}): "
                                   f"xml is not base64(raw-deflate(urlencode(model))): {e}")
            elif "data" in entry:
                if not str(entry["data"]).startswith("data:"):
                    problems.append(f"{path.name} entry {i}: data is not a data URI")
            else:
                problems.append(f"{path.name} entry {i}: neither xml nor data field")
    if problems:
        sys.exit("INVALID LIBRARY ENTRIES:\n  " + "\n  ".join(problems))


def main():
    check = "--check" in sys.argv[1:]
    libs = json.loads(LIBRARIES.read_text(encoding="utf-8"))
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    outputs = generate(libs, manifest)
    validate_outputs(outputs)

    drift = []
    for path, content in outputs.items():
        if check:
            existing = path.read_bytes() if path.exists() else b""
            if existing != content.encode("utf-8"):
                drift.append(str(path.relative_to(ROOT)))
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(content.encode("utf-8"))

    if check:
        # orphans: extra files on disk that nothing in src/ generates
        on_disk = {p.name for p in OUTDIR.glob("*.xml")}
        expected = {p.name for p in outputs}
        for extra in sorted(on_disk - expected):
            drift.append(f"{extra} (orphan — not built from src/; delete it)")
        manifest_files = {(cat, e["file"]) for cat, entries
                          in manifest["categories"].items() for e in entries}
        disk_files = {(p.parent.name, p.name)
                      for p in (SRC / "icons").glob("*/*.svg")}
        for extra in sorted(disk_files - manifest_files):
            drift.append(f"src/icons/{extra[0]}/{extra[1]} "
                         "(orphan — not in src/manifest.json)")
        if drift:
            print("DRIFT detected in:")
            for name in drift:
                print("  " + name)
            sys.exit(1)
        print(f"OK: {len(outputs)} libraries match on-disk bytes.")
    else:
        print(f"Wrote {len(outputs)} libraries to {OUTDIR}/")


if __name__ == "__main__":
    main()
