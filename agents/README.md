# Huawei Cloud draw.io shapes

This package ships the official Huawei Cloud architecture shapes for
draw.io diagrams. Installed by the setup-vscode / install-shapes
one-liners from https://github.com/wallacelw/drawio-libraries
(release: see `.version`).

The binding rules for agents live in the project's `AGENTS.md`; this
file is the reference.

## Layout

- `icons/<Category>/<Service>.svg` - service icons by category (the
  Huawei Cloud catalog plus vendor-agnostic General icons)
- `libraries/*.xml` - draw.io libraries (one per category plus the
  groups); they feed the shape sidebar in the editor
- `groups/*.xml` - architecture container templates as mxGraphModel
  XML
- `.version` / `.sha256` - release marker + integrity manifest

## Opening diagrams (humans)

- VS Code: open any `.drawio` with the default **Draw.io** editor
  (the Draw.io Integration extension; the repository README has the
  one-liner that wires these libraries into it).
- Browser: <https://app.diagrams.net> - File > Open, then add the
  libraries once via More Shapes.

## Worked example

A complete, uncompressed `.drawio` built from this package: the VPC
group template (container + badge, both placed at 40,40) and the
General `User` icon, connected by an edge. The image styles carry the
base64 marker-less, exactly as draw.io expects inside a style value.

```xml
<mxfile host="app.diagrams.net">
  <diagram id="example" name="Example">
    <mxGraphModel>
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>
        <mxCell id="vpc-1" value="VPC" style="rounded=1;whiteSpace=wrap;html=1;fillColor=none;strokeColor=#f85835;absoluteArcSize=1;imageHeight=24;arcSize=20;fontColor=#f85835;verticalAlign=top;align=left;spacingLeft=34;fontFamily=Arial;spacingTop=2;container=1;" vertex="1" parent="1"><mxGeometry x="40" y="40" width="160" height="120" as="geometry"/></mxCell>
        <mxCell id="vpc-1-badge" value="" style="shape=image;verticalLabelPosition=bottom;labelBackgroundColor=default;verticalAlign=top;aspect=fixed;imageAspect=0;image=data:image/svg+xml,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHhtbDpzcGFjZT0icHJlc2VydmUiIGlkPSJzdmcxNDQwIiB2ZXJzaW9uPSIxLjEiIHZpZXdCb3g9IjAgMCAzMCAzMCIgaGVpZ2h0PSIzMG1tIiB3aWR0aD0iMzBtbSI+PGRlZnMgaWQ9ImRlZnMxNDM3Ii8+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoLTEwMS44MzczOSwtODYuNTA0MDEzKSIgaWQ9ImxheWVyMSI+PHBhdGggZD0ibSAxMTEuODM3MTgsODYuNTAzODk0IGMgLTUuNTM5OTksMCAtOS45OTk5MSw0LjQ1OTkxIC05Ljk5OTkxLDkuOTk5OTEgdiAyLjI4NjE2IDcuNzEzNzM2IDEwLjAwMDQzIGggOS45OTk5MSA0Ljc0MDggNS4yNTkxMSBjIDUuNTM5OTksMCAxMC4wMDA0MiwtNC40NjA0MyAxMC4wMDA0MiwtMTAuMDAwNDMgdiAtNC45OTk2OSAtNS4wMDAyMDYgLTkuOTk5OTEgaCAtMTAuMDAwNDIgLTQuMDM1NDIgeiIgc3R5bGU9ImZpbGw6I2Y4NTgzNTtmaWxsLW9wYWNpdHk6MTtzdHJva2Utd2lkdGg6MS4xNzU0NjtzdHJva2UtbGluZWNhcDpyb3VuZDtzdHJva2UtZGFzaGFycmF5OjIuMzUwOTIsIDIuMzUwOTI7cGFpbnQtb3JkZXI6bWFya2VycyBzdHJva2UgZmlsbCIgaWQ9InJlY3QxLTIiLz48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgtMjYuOTg3NSwtMjEuNjk1ODM3KSIgaWQ9ImcxIj48cGF0aCBzdHlsZT0iZmlsbC1ydWxlOmV2ZW5vZGQ7c3Ryb2tlOm5vbmU7c3Ryb2tlLXdpZHRoOjAuNDE2NjY3IiBmaWxsPSIjZmZmZmZmIiBpZD0i5b2i54q257uT5ZCIIiBkPSJtIDEzOS4zMzk2NSwxMzAuNjgzMDIgYyAtMy4wNDU3MiwwIC01LjUxNDc2LC0yLjQ1NTIxIC01LjUxNDc2LC01LjQ4Mzg4IDAsLTIuODE2MDEgMi4xMzQ1MSwtNS4xMzYyOCA0Ljg4MjQyLC01LjQ0ODIyIDAuNTQxNywtMi4zMTE5MyAyLjYyNzM3LC00LjAzNDI0IDUuMTE3NTgsLTQuMDM0MjQgMi40OTAyMSwwIDQuNTc1ODgsMS43MjIzMSA1LjExODA3LDQuMDM0MzcgMi43NDc0MiwwLjMxMTgxIDQuODgxOTMsMi42MzIwOCA0Ljg4MTkzLDUuNDQ4MDkgMCwzLjAyODY3IC0yLjQ2OTA0LDUuNDgzODggLTUuNTE0NzYsNS40ODM4OCB6Ii8+PHBvbHlnb24gc3R5bGU9ImZpbGw6bm9uZTtmaWxsLXJ1bGU6ZXZlbm9kZCIgdHJhbnNmb3JtPSJtYXRyaXgoMC40MTY2NjY2NywwLDAsMC40MTY2NjY2NywxMjguODI0ODksMTA4LjE5OTg1KSIgcG9pbnRzPSIyMy4zMTgwNTEsMjcuMjA1MjE0IDI2Ljk3NjUyOSw0MS43MDkwNTggMzcuMTQyOTY0LDMwLjk1MjM5MyIgc3Ryb2tlLXdpZHRoPSIxLjUiIHN0cm9rZT0iI2Y4NTgzNSIgaWQ9Iui3r+W+hC0xMyIvPjxjaXJjbGUgc3R5bGU9ImZpbGwtcnVsZTpldmVub2RkO3N0cm9rZTpub25lO3N0cm9rZS13aWR0aDowLjQxNjY2NyIgcj0iMC45MDE2NjExIiBjeT0iMTI1LjU3ODYyIiBjeD0iMTQwLjA3NDg5IiBmaWxsPSIjZjg1ODM1IiBpZD0i5qSt5ZyG5b2iIi8+PGNpcmNsZSBzdHlsZT0iZmlsbC1ydWxlOmV2ZW5vZGQ7c3Ryb2tlOm5vbmU7c3Ryb2tlLXdpZHRoOjAuNDE2NjY3IiByPSIwLjkwMTY2MTEiIGN5PSIxMjEuMDc3MDUiIGN4PSIxNDQuNDM5NjUiIGZpbGw9IiNmODU4MzUiIGlkPSJjaXJjbGUxIi8+PC9nPjwvZz48L3N2Zz4=;resizable=0;" vertex="1" parent="1"><mxGeometry x="40" y="40" width="30" height="30" as="geometry"/></mxCell>
        <mxCell id="user-1" value="User" style="shape=image;image=data:image/svg+xml,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCA0MCA0MCI+PHJlY3Qgd2lkdGg9IjQwIiBoZWlnaHQ9IjQwIiByeD0iOC44IiBmaWxsPSIjNjQ3NDhCIi8+PGNpcmNsZSBjeD0iMjAiIGN5PSIxNCIgcj0iNS41IiBmaWxsPSIjZmZmIi8+PHBhdGggZD0iTTkgMzEgdi0yIGExMSA3IDAgMCAxIDIyIDAgdjIgeiIgZmlsbD0iI2ZmZiIvPjwvc3ZnPg==;aspect=fixed;imageAspect=0;verticalLabelPosition=bottom;verticalAlign=top;" vertex="1" parent="1">
          <mxGeometry x="280" y="80" width="40" height="40" as="geometry"/>
        </mxCell>
        <mxCell id="e1" value="access" style="edgeStyle=orthogonalEdgeStyle;endArrow=block;" edge="1" parent="1" source="user-1" target="vpc-1">
          <mxGeometry relative="1" as="geometry"/>
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

## Group inventory

Every group file holds the container cell and, where noted, a badge
icon cell; both are siblings at `parent="1"` with no x/y (they sit at
the origin, the badge at the container's top-left corner). The
containers carry `container=1`, so nodes dropped inside them in the
editor become children and travel with the group.

| Group | Badge icon |
| --- | --- |
| Huawei Cloud | yes |
| Region | yes |
| Availability Zone (AZ) | none (container only) |
| Virtual Private Cloud (VPC) | yes |
| Subnet | yes |
| Security Group | none (container only) |
| Enterprise DC | yes |
| Huawei Cloud Stack (HCS) | yes |
| Cloud Container Engine (CCE) | yes |
| Auto Scaling Group (AS Group) | yes |
| MRS Cluster | yes |

## Finding icons

Categories: AI, Analytics, Business Applications, Compute,
Containers & Middleware, Content Delivery & Edge Computing,
Databases, Developer Services, General, Huawei Cloud Stack,
Media Services, Migration & O&M Management, Networking, Security,
Storage.

The full catalog with one-line descriptions per service is
`SERVICES.md` in the repository:
<https://github.com/wallacelw/drawio-libraries/blob/main/SERVICES.md>

## Validation

Check the file parses and every reference resolves:

```
python3 -c "import xml.dom.minidom,sys;xml.dom.minidom.parse(sys.argv[1])" docs/architecture.drawio
python3 - <<'EOF'
import sys, xml.etree.ElementTree as ET
t = ET.parse(sys.argv[1])
ids = [c.get("id") for c in t.iter("mxCell")]
bad = [c.get("id") for c in t.iter("mxCell")
       for k in ("source", "target", "parent")
       if c.get(k) is not None and c.get(k) not in ids]
print("dangling refs:", bad or "none")
EOF
```

## Readability

- Keep icons at their native size (40x40) and align them to the grid.
- Lay out the data flow left to right; label edges with the protocol
  or port (`value="HTTPS"`).
- Use orthogonal edges (`edgeStyle=orthogonalEdgeStyle`) with
  `endArrow=block`.
- Size containers to their contents; keep the nodes of a boundary
  inside its group.
- Add a title and, beyond a dozen nodes, a legend.

## More diagrams

Topic-specific diagrams go in `docs/diagrams/<topic>.drawio`;
multiple views of one system are pages within a single file (ids are
unique per page).
