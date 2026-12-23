#!/usr/bin/env python3
"""Render the HWC Groups shapes to SVG images for SERVICES.md.

Reads each src/groups/*.xml (a draw.io mxGraphModel) and writes a matching
img/groups/<title>.svg with the same geometry, colors, labels and badge
icons, so the Groups section of SERVICES.md can show every group shape.

Usage:
  python3 tools/render-groups.py          # write img/groups/*.svg
  python3 tools/render-groups.py --check  # diff generated vs on-disk, exit nonzero on drift
"""
import html
import sys
import urllib.parse
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "groups"
OUT = ROOT / "img" / "groups"


def parse_style(style: str) -> dict:
    d = {}
    for part in style.split(";"):
        if "=" in part:
            k, v = part.split("=", 1)
            d[k.strip()] = v.strip()
        elif part.strip():
            d[part.strip()] = ""
    return d


def render(xml_text: str) -> str:
    root = ET.fromstring(xml_text)
    cells = []
    maxw = maxh = 0.0
    for cell in root.iter("mxCell"):
        if cell.get("vertex") != "1":
            continue
        geo = cell.find("mxGeometry")
        if geo is None:
            continue
        x = float(geo.get("x", 0))
        y = float(geo.get("y", 0))
        w = float(geo.get("width", 0))
        h = float(geo.get("height", 0))
        cells.append((x, y, w, h, parse_style(cell.get("style", "")), cell.get("value", "")))
        maxw = max(maxw, x + w)
        maxh = max(maxh, y + h)

    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{maxw:g}" '
             f'height="{maxh:g}" viewBox="0 0 {maxw:g} {maxh:g}">']
    for x, y, w, h, st, value in cells:
        if st.get("shape") == "image":
            img = st.get("image", "")
            # normalize draw.io's data:image/svg+xml,<b64> to the ;base64
            # form so browsers decode the badge correctly
            if img.startswith("data:image/svg+xml,"):
                img = "data:image/svg+xml;base64," + img[len("data:image/svg+xml,"):]
            parts.append(f'<image x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" '
                         f'href="{img}"/>')
            if value:
                # image cells carry their label below (or above) the image
                fs = st.get("fontSize", "12")
                fc = st.get("fontColor", "#000000")
                ff = st.get("fontFamily", "Arial")
                if st.get("verticalLabelPosition", "bottom") == "bottom":
                    ty = y + h + float(fs) * 0.9
                else:
                    ty = y - float(fs) * 0.35
                parts.append(f'<text x="{x + w / 2:g}" y="{ty:g}" font-family="{ff}" '
                             f'font-size="{fs}" fill="{fc}" '
                             f'text-anchor="middle">{html.escape(value)}</text>')
            continue
        fill = st.get("fillColor", "none") or "none"
        stroke = st.get("strokeColor", "none")
        rx = st.get("arcSize", "0") if st.get("absoluteArcSize") == "1" else "0"
        dash = ' stroke-dasharray="3 3"' if st.get("dashed") == "1" else ""
        parts.append(f'<rect x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" rx="{rx}" '
                     f'fill="{fill}" stroke="{stroke}" stroke-width="1"{dash}/>')
        if value:
            fs = st.get("fontSize", "12")
            fc = st.get("fontColor", "#000000")
            ff = st.get("fontFamily", "Arial")
            align = st.get("align", "center")
            valign = st.get("verticalAlign", "middle")
            sl = float(st.get("spacingLeft", 0))
            stp = float(st.get("spacingTop", 0))
            if align == "left":
                tx, anchor = x + sl + 2, "start"
            elif align == "right":
                tx, anchor = x + w - 4, "end"
            else:
                tx, anchor = x + w / 2, "middle"
            if valign == "top":
                ty = y + stp + float(fs) * 0.9
            else:
                ty = y + h / 2 + float(fs) * 0.35
            parts.append(f'<text x="{tx:g}" y="{ty:g}" font-family="{ff}" font-size="{fs}" '
                         f'fill="{fc}" text-anchor="{anchor}">{html.escape(value)}</text>')
    parts.append("</svg>")
    return "".join(parts)


def main() -> None:
    check = "--check" in sys.argv
    files = sorted(SRC.glob("*.xml"))
    drift = []
    for f in files:
        svg = render(f.read_text(encoding="utf-8"))
        out = OUT / (f.stem + ".svg")
        if check:
            if not out.exists() or out.read_text(encoding="utf-8") != svg:
                drift.append(out.name)
        else:
            OUT.mkdir(parents=True, exist_ok=True)
            out.write_text(svg, encoding="utf-8")
            print(f"wrote {out.relative_to(ROOT)}")
    if check:
        expected = {f.stem + ".svg" for f in files}
        on_disk = {p.name for p in OUT.glob("*.svg")}
        for extra in sorted(on_disk - expected):
            drift.append(f"{extra} (orphan — no matching src/groups/*.xml)")
        if drift:
            print(f"DRIFT detected in: {', '.join(drift)}. "
                  "Run: python3 tools/render-groups.py")
            sys.exit(1)
        print(f"OK: {len(files)} group renderings match on-disk bytes.")


if __name__ == "__main__":
    main()
