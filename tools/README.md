# tools/

The `libraries/*.xml` draw.io libraries are generated from the `src/` source tree.

1. **Extract** existing libraries into `src/` (SVGs + manifests):

   ```sh
   python3 tools/extract.py
   ```

2. **Edit** icons/groups by changing files under `src/icons/` or `src/groups/`
   and updating `src/manifest.json` / `src/groups/manifest.json` as needed
   (plus `src/descriptions.json` and `src/sources.json` for the catalog
   text and official source links).

3. **Rebuild** every `libraries/*.xml` library from `src/`:

   ```sh
   python3 tools/build.py
   ```

4. **Check** for drift between `src/` and `libraries/` without writing:

   ```sh
   python3 tools/build.py --check
   ```

5. **Render** the group shapes to `img/groups/` for SERVICES.md (use
   `--check` to validate without writing):

   ```sh
   python3 tools/render-groups.py
   ```

6. **Regenerate** the per-service catalog and the README install links
   (both are checked for drift in CI — `services.py --check` also
   validates the README library-contents tables and that every
   service has a description and a source):

   ```sh
   python3 tools/services.py
   python3 tools/links.py --repo wallacelw/drawio-libraries
   ```

   When cutting a release: the README add-all links are pinned to the
   release tag, and the release workflow re-runs `links.py --check` on
   the tagged commit — bump the links in the same commit you tag, or
   the release fails its drift check.

7. **Ship** — the one-liners users run. Each exists as a bash/PowerShell
   twin pair with identical contracts (same steps, same `.version` /
   `.sha256` handling, same exit codes); the twins generate
   byte-identical packages, so an install started with one language
   can be updated by the other:

   - `tools/setup-vscode.sh` / `tools/setup-vscode.ps1` — the EDITOR
     side, run on the machine where you edit: offers to install VS Code
     (winget/snap/distro package) and the Draw.io Integration extension
     when missing, installs the shapes to a user-chosen path (default
     `~/.drawio-shapes`) and wires them into the VS Code **user**
     settings with absolute paths (backup first; applies to every
     window, including Remote-SSH workspaces). Windows 11, Linux
     and macOS are auto-detected; under WSL it points at the
     PowerShell one-liner (VS Code reads Windows-side settings).
     All 16 libraries share the `hwc-shapes` entryId (the extension
     groups custom libraries by entryId), so the one-time enable in
     the editor is a single checkbox: More Shapes → Custom Libraries →
     hwc-shapes → Apply — the extension only auto-displays its built-in
     General section; the editor remembers the choice.
   - `tools/install-shapes.sh` / `tools/install-shapes.ps1` — the
     PROJECT side, run from the project root (any machine):
     installs/updates the `drawio-shapes/` package (libraries, icons,
     groups, an agent-facing `README.md`, `.version` + `.sha256`) and
     adds a marked section to the project's `AGENTS.md` with the
     complete agent instructions: always answer architecture/diagram
     requests with a `.drawio` file, keep `docs/architecture.drawio`
     in sync with git (same commit as the change), and the icon/group
     recipes. One prompt; version-aware, idempotent.
   - `agents/` — the two agent-doc texts the installers copy verbatim
     (review them here before installing): `agents-section.md` (the
     marked `AGENTS.md` section, `{{DIR}}` placeholder) and
     `README.md` (the package README). Byte-identical output from the
     bash and PowerShell twins by construction; CI lints them
     (ASCII/LF/no BOM, marker pair, real icon bytes in the worked
     example, catalog inventories).

   Invocations: bash — `curl -fsSL .../setup-vscode.sh | bash`;
   PowerShell — `irm .../setup-vscode.ps1 | iex` (same for
   install-shapes). The PowerShell twins target Windows PowerShell 5.1
   (ships with Windows 11) and pwsh 7+, are ASCII-only so no codepage
   can mojibake them, and have no degraded mode (PowerShell parses the
   JSONC settings natively). Unknown options: the bash twins print
   usage and exit 2; the PowerShell twins fail parameter binding with
   exit 1 — pass only the documented parameters.

8. **Test** the PowerShell twins (CI runs this on every push and
   before every release, pinned to the pushed commit; it parse-checks
   both scripts, runs them end-to-end with a mocked `code` CLI,
   asserts the installed agent docs are byte-identical to the
   repository's `agents/` templates, and runs the bash twin for
   cross-twin byte parity):

   ```sh
   pwsh -NoProfile -File tools/test-installer.ps1 -Ref <sha>
   ```
