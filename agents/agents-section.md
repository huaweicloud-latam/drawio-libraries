<!-- hwc-shapes:begin -->
## Diagrams - Huawei Cloud draw.io shapes

This project ships the official Huawei Cloud shapes for draw.io in
`{{DIR}}/` - service icons, draw.io libraries, and architecture group
templates. This section is managed by the install-shapes script; do
not edit it (it is refreshed on the next run).

### Rules

1. Any request for an architecture, a diagram, or a visual design of
   the system produces or updates a draw.io file (`.drawio`) built
   with these shapes - never ASCII art, Mermaid, PlantUML, or image
   files. If the user explicitly insists on another format, comply and
   suggest the .drawio alternative. Base64 images inside the .drawio
   file are fine.
2. `docs/architecture.drawio` is the single source of truth for this
   system's architecture, versioned in git with the code. Create it on
   the first architecture request; if the repo already has an
   architecture diagram (draw.io, Mermaid, ASCII, or an image), use or
   migrate that one instead of creating a second. Any change that
   adds, removes, or renames a service, or changes a connection or
   data flow, updates the diagram in the same commit as the code
   change. Never leave it stale; never create parallel copies.
3. Use these shapes instead of generic boxes when the system uses
   Huawei Cloud services. If the catalog lacks a service, check the
   General category before falling back to a plain rectangle labeled
   with the service name.

### Skeleton (ids 0 and 1 are mandatory; ids are unique per page)

```xml
<mxfile host="app.diagrams.net">
  <diagram id="arch" name="Architecture">
    <mxGraphModel>
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>
        <mxCell id="ecs" value="ECS" style="shape=image;image=data:image/svg+xml,BASE64;aspect=fixed;imageAspect=0;verticalLabelPosition=bottom;verticalAlign=top;" vertex="1" parent="1">
          <mxGeometry x="80" y="120" width="40" height="40" as="geometry"/>
        </mxCell>
        <mxCell id="e1" value="HTTPS" style="edgeStyle=orthogonalEdgeStyle;endArrow=block;" edge="1" parent="1" source="ecs" target="rds">
          <mxGeometry relative="1" as="geometry"/>
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

Write plain uncompressed XML like this. Never hand-edit a compressed
file (a base64 blob inside `<diagram>`) - re-create it uncompressed.
Escape `&`, `<`, `>` in labels.

### Icons (`{{DIR}}/icons/<Category>/<Service>.svg`)

- Embed as `image=data:image/svg+xml,<BASE64>` - marker-less. NEVER
  put `;base64` inside a style value: draw.io splits styles on `;` and
  the image renders blank (draw.io re-adds the marker itself when it
  parses the style).
- The base64 must be one single line: XML turns newlines into spaces.
  Produce it with `base64 -w 0 file.svg` (Linux/macOS) or
  `[Convert]::ToBase64String([IO.File]::ReadAllBytes("file.svg"))`
  (PowerShell).
- The `data` field in `{{DIR}}/libraries/*.xml` entries uses
  `data:image/svg+xml;base64,...` - remove `;base64` when copying it
  into a style. Take the icon size from the entry (`w`/`h`; all are
  40x40).

### Groups (`{{DIR}}/groups/*.xml`)

Each file holds one group: the container is cell `id=2`; nine groups
add a badge icon `id=3` (Availability Zone and Security Group are
container-only). Container and badge are siblings (`parent="1"`)
without x/y - both sit at the origin, the badge at the container's
top-left corner. To place a group: copy the cells (id 2 and up), give
the container and the badge the same x/y (or make the badge a child
of the container with relative coordinates), renumber the ids and
remap every `parent`/`source`/`target` that referenced them, then
adjust the labels. The containers carry `container=1`: nodes dropped
inside become children and travel with the group in the editor.

### Check your work

```
python3 -c "import xml.dom.minidom,sys;xml.dom.minidom.parse(sys.argv[1])" docs/architecture.drawio
```

Every `source`, `target` and `parent` must reference an existing id.
Topic-specific diagrams go in `docs/diagrams/<topic>.drawio`; multiple
views of one system are pages within a single file. The full
reference - worked example, group inventory, catalog, readability
guidance - is `{{DIR}}/README.md`.
<!-- hwc-shapes:end -->
