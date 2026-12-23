# Huawei Cloud services icons libraries for draw.io

[![CI](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml/badge.svg)](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/wallacelw/drawio-libraries)](https://github.com/wallacelw/drawio-libraries/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

🌐 **Language**: **English** | [Português](./README.pt.md)

[draw.io](https://www.drawio.com/) is a free, open source, cross-platform
diagramming tool that runs in the browser or on the desktop. With the
libraries in this repo you can draw [Huawei Cloud](https://www.huaweicloud.com/intl/en-us/)
system architectures.

The 16 libraries mirror the official
[product catalog](https://www.huaweicloud.com/intl/en-us/product/): 14
service categories plus a **General** category of vendor-agnostic icons
(Internet, on-premises DC, users, devices, generic infrastructure) and a
**Groups** library with architecture container shapes. Catalog icons are
the official color artwork from the Console and product pages — see
[SERVICES.md](./SERVICES.md) for every service.

Pick the workflow that fits how you draw:

| Workflow | Best for | Setup |
|---|---|---|
| **1 — draw.io on the web** | Quick diagrams, nothing to install | One click |
| **2 — draw.io Desktop** | Offline / air-gapped machines | Download + import once |
| **3 — VS Code + AI agent** | Diagrams as code, AI-generated | Editor + agent + one-liner |

## 🚀 Workflow 1 — draw.io on the web (one click)

Open [app.diagrams.net](https://app.diagrams.net) with **all 16 libraries
loaded at once** — each category appears as its own group in the left
**Shapes** panel. Nothing to download or unzip:

[**Add all libraries to draw.io**](https://app.diagrams.net/?splash=0&libs=0&clibs=Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20AI.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Analytics.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Business%20Applications.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Compute.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Containers%20%26%20Middleware.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Content%20Delivery%20%26%20Edge%20Computing.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Databases.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Developer%20Services.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20General.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Groups.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Huawei%20Cloud%20Stack.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Media%20Services.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Migration%20%26%20O%26M%20Management.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Networking.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Security.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv4.0.0%2Flibraries%2FHWC%20Storage.xml)

The link loads the libraries straight from [GitHub](https://github.com/wallacelw/drawio-libraries),
pinned to the `v4.0.0` release tag so it always serves a published version.

## 💿 Workflow 2 — draw.io Desktop on Windows 11 (online or offline)

1. Install [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases)
   (`winget install JGraph.Draw`) if you don't have it yet.
2. Download the latest release zip (`drawio-libraries-<tag>.zip`) from the
   [Releases](../../releases) page and extract it.
3. In draw.io, click **File > Open Library from > Device…** and open each XML
   from the extracted zip — the 16 XMLs sit at its top level. It's a
   one-time setup (draw.io takes one file at a time); every category then
   appears as its own group in the Shapes panel.

   <img src="img/drawio-install-library.gif" width="480" alt="Adding libraries to draw.io" />

4. To remove a library later, click the **X** beside its name in the
   Shapes panel.

   <img src="img/drawio-remove-library.gif" width="480" alt="Removing a library from draw.io" />

## 🧩 Workflow 3 — VS Code + your AI coding agent

Draw Huawei Cloud architectures by chatting with your coding agent. The
editor and the agent are separate tools that meet on the `.drawio` file:
VS Code renders it, the agent writes and edits it.

> **The documented combo is VS Code + [opencode](https://opencode.ai)** —
> the steps below use it. Other combinations work just as well: Claude
> Code, Cursor or any skill/MCP-capable agent in place of opencode, and
> any editor that opens `.drawio` files in place of VS Code.

### Setup (one-time)

1. **Editor** — one line on the machine where you edit (your laptop or
   desktop, not the server) sets up VS Code, the
   [Draw.io Integration](https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio)
   extension (`hediet.vscode-drawio`) and the libraries in your VS Code
   **user settings**:

   **Windows 11** (PowerShell):

   ```powershell
   irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex
   ```

   **Linux / macOS** (bash):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.sh | bash
   ```

   The two commands are the same script in twin languages; either asks
   for up to three steps and skips whatever is already in place: install
   VS Code if missing (winget on Windows 11, snap or the distro package
   on Linux), install the extension if missing
   (`code --install-extension`), then install the shapes to a path you
   choose (default `~/.drawio-shapes`) and wire them into your user
   settings — absolute paths, so they appear in **every** window,
   including Remote-SSH workspaces on other machines. Your
   `settings.json` is backed up before it is modified, and re-runs
   leave it alone (the paths never change). Under WSL, run the
   PowerShell line on the Windows side — VS Code reads its settings
   there.

   One step remains in the editor (once, ever): the extension only
   auto-displays its built-in *General* section, so open a `.drawio`
   file, click **More Shapes** (the **+** at the top of the left
   panel), check **hwc-shapes** under *Custom Libraries*, and
   **Apply** — the 16 sections then appear in every diagram you open;
   the editor remembers the choice. Open `.drawio` files with the
   default **Draw.io** editor, not the experimental *Draw.io Inline
   Editor* (it appears in "Reopen Editor With…" but is limited).

   `.drawio` files open as visual tabs while staying plain-text XML
   underneath, so diffs and merges work like any code file.

2. **Agent** — install [opencode](https://opencode.ai/terminal), or use
   the agent you already have (Claude Code, Cursor and other
   skill-capable agents work too).

3. **Skill** — give the agent draw.io know-how: follow the official
   [draw.io MCP server and plugins documentation](https://www.drawio.com/docs/manual/generate/drawio-mcp-server/)
   for your assistant — the draw.io plugin/skill for opencode and
   Claude Code, the hosted MCP App Server, or the `npx @drawio/mcp`
   tool server.

4. **Shapes** — one line from your project root (your machine or the
   SSH server — wherever the project lives) installs the shapes for
   the agent:

   **Windows 11** (PowerShell):

   ```powershell
   irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.ps1 | iex
   ```

   **Linux / macOS** (bash):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
   ```

   Both show the full `drawio-shapes/` tree and ask once before
   writing anything (`-Yes` / `--yes` skips the prompt):

   - `libraries/` — the 16 draw.io libraries
   - `icons/<Category>/<Service>.svg` — the 238 plain SVGs your
     agent can embed anywhere
   - `groups/` — the 11 container templates your agent can copy
     into diagrams
   - `README.md` — the agent-facing reference (worked example, group
     inventory, validation, readability)
   - `.version` + `.sha256` — markers used for update and
     integrity checks

   It also adds a marked section to the project's `AGENTS.md` with
   the complete agent instructions: **any architecture or diagram
   request is answered with a `.drawio` file** (never ASCII art or
   Mermaid), **`docs/architecture.drawio` is the single source of
   truth, updated in the same commit as the code change that affects
   it**, and the exact icon/group recipes (marker-less data-URI
   styles, sibling-badge group placement, edge and validation rules).
   Both texts are reviewable in the repository's [`agents/`](agents/)
   folder and copied verbatim by the installers.
   No sudo; writes only inside your project.

   Both one-liners are version-aware and idempotent: re-running
   upgrades when a newer release exists, verifies every file against
   `.sha256` and restores modified or missing ones (extra files are
   left alone), and skips what is already done — up-to-date runs end
   with "nothing to do". `--ref <tag>` pins a version, `--dir` changes
   the target directory, `--yes` skips prompts (`-Ref`/`-Dir`/`-Yes`
   in PowerShell).

### Using it

Ask for a diagram in plain language — *"create a .drawio of a Huawei
Cloud architecture: an ELB in front of two ECS servers, RDS behind them,
and an MRS cluster"*. Your agent follows the `AGENTS.md` section (the
rules) and `drawio-shapes/README.md` (the reference), writes the file
using the shapes, the extension renders it, and iterating in chat
refreshes the diagram as the XML changes. Reload the VS Code window
once after the first setup so the new settings take effect.

## 🌟 Architecture example

<img src="img/architecture.png" width="480" alt="Example Huawei Cloud architecture diagram" />

## 📚 Library contents

**238 icons (225 Huawei Cloud service icons across 14 categories + 13
vendor-agnostic General icons), plus 11 architecture groups.**
The full list — every service with its icon and a one-line description —
is in [SERVICES.md](./SERVICES.md).

| Library | Shapes |
|---|---|
| [AI](./SERVICES.md#ai-39) | 39 |
| [Analytics](./SERVICES.md#analytics-15) | 15 |
| [Business Applications](./SERVICES.md#business-applications-21) | 21 |
| [Compute](./SERVICES.md#compute-17) | 17 |
| [Containers & Middleware](./SERVICES.md#containers--middleware-17) | 17 |
| [Content Delivery & Edge Computing](./SERVICES.md#content-delivery--edge-computing-4) | 4 |
| [Databases](./SERVICES.md#databases-19) | 19 |
| [Developer Services](./SERVICES.md#developer-services-25) | 25 |
| [General](./SERVICES.md#general-13) | 13 |
| [Huawei Cloud Stack](./SERVICES.md#huawei-cloud-stack-1) | 1 |
| [Media Services](./SERVICES.md#media-services-6) | 6 |
| [Migration & O&M Management](./SERVICES.md#migration--om-management-22) | 22 |
| [Networking](./SERVICES.md#networking-12) | 12 |
| [Security](./SERVICES.md#security-17) | 17 |
| [Storage](./SERVICES.md#storage-10) | 10 |
| [Groups](./SERVICES.md#groups-container-shapes) | 11 |

## 🗂 Groups (container shapes)

The **HWC Groups** library provides 11 architecture container shapes —
the network hierarchy (**Huawei Cloud**, **Region**, **AZ**, **VPC**,
**Subnet**, **Security Group**), hybrid boundaries (**Enterprise DC**,
**HCS**), and cluster boundaries (**CCE**, **AS**, **MRS**) — all
uniform 160x120 containers. Groups behave as containers in the editor:
nodes dropped inside become children and travel with the group when you
move it (where present, the badge is a separate shape — select both
to move them together). See [SERVICES.md](./SERVICES.md#groups-container-shapes) for
every group rendered as it appears in draw.io.

## 🛠 Repository structure and contributing

```
.
├── libraries/                          # generated draw.io libraries — one XML per
│                                       # category, plus HWC Groups.xml (the build output)
├── src/                                # source of truth for everything in libraries/
│   ├── icons/<Category>/<Service>.svg  # one SVG per service, grouped by category
│   ├── groups/<Group>.xml              # group shape templates (mxGraphModel XML)
│   ├── groups/manifest.json            # group order and metadata
│   ├── manifest.json                   # icon order and metadata per library
│   ├── libraries.json                  # which libraries exist and their category
│   ├── descriptions.json               # one-line description per service and group
│   └── sources.json                    # official source page per service
├── tools/                              # the generators (build, extract, links, services,
│                                       # render-groups) + the 4 installer twins + the CI
│                                       # harness — see tools/README.md for the workflow
├── agents/                             # the agent-doc texts the installers copy verbatim:
│                                       # agents-section.md (the AGENTS.md section) + README.md
│                                       # (the package README) - review before installing
├── .github/workflows/                  # CI (validation + drift checks) and release (XMLs + zip)
├── .vscode/                            # contributor convenience when editing THIS repo in
│                                       # VS Code (Workflow 3 uses your user settings)
├── img/                                # README media + group renderings (groups/)
├── SERVICES.md                         # generated per-service catalog (icons + blurbs)
├── README.md / README.pt.md            # this documentation (English / Português)
├── CHANGELOG.md                        # release history
├── LICENSE / NOTICE                    # MIT license + Huawei trademark notices
└── .gitignore
```

To add or update an icon: drop the SVG in `src/icons/<Category>/`, add it to
`src/manifest.json` (and `src/descriptions.json`, plus `src/sources.json`
with the official page it comes from), run `python3 tools/build.py`
and `python3 tools/services.py`, refresh the README contents tables with
`python3 tools/services.py --format readme` (and the counts in the README
prose), and open a pull request. Please keep SVGs
square — any square viewBox works (the set mixes 40×40 and 72×72; the
build renders every icon at a fixed aspect) — and use the official
service name as the title.

## 📄 License and notices

The code and documentation in this repository are licensed under the MIT
License — see [LICENSE](./LICENSE).

Icon artwork and service names are © Huawei Technologies Co., Ltd. They are
collected from Huawei Cloud public product pages and redistributed here for
architecture-diagram interoperability, with no claim of ownership or official
endorsement — except the 13 vendor-agnostic **General** icons, which are
original artwork licensed under the MIT License. **Huawei Cloud** and the
service names are trademarks of Huawei — see [NOTICE](./NOTICE).

## 📝 Changelog

See [CHANGELOG.md](./CHANGELOG.md).
