# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [4.0.0] - 2026-12-23

A full modernization of the v3.2 library set: the catalog is realigned with
the official Huawei Cloud intl product catalog, the libraries are generated
from a source tree, and scripted installers plus CI make the whole set
reproducible and verifiable.

### Added

- **2026 service catalog** — 225 Huawei Cloud service icons in 14 categories
  aligned with the official intl product catalog, plus 13 original
  vendor-agnostic **General** icons (238 icons across 15 categories), and
  **11 architecture groups** (cloud, region, AZ, VPC, CCE cluster, …)
  shipped as `container=1` shapes that resize with their children.
- **Source tree and build pipeline** (`src/`, `tools/`): icons, groups and
  catalog data (manifest, one-line descriptions, official product-page
  sources) rebuild the 16 draw.io libraries byte-stably; CI drift-checks all
  generated output.
- **Scripted installers** — bash and PowerShell twins with identical
  contracts: editor-side `setup-vscode` (VS Code extension + shapes) and
  project-side `install-shapes` (package + AI-agent docs), one-liner
  installs (`curl … | bash` / `irm … | iex`), `--ref` version pinning,
  `--yes` non-interactive mode, prompts defaulting to `[Y/n]`.
- **AI-agent documentation** — `agents/` templates spliced into a project's
  `AGENTS.md` between markers, teaching coding agents the icon set and the
  draw.io style rules (marker-less data URIs, container groups).
- **CI** — library XML validation (draw.io's own decompress path), agent-doc
  lint, drift checks for every generated artifact, and a 54-assertion
  installer smoke harness.
- **Release automation** — per-library XML assets plus a versioned zip
  attached to each `v*` tag.
- **SERVICES.md** — generated per-service catalog with descriptions and
  official product-page links.
- **MIT LICENSE and NOTICE** — artwork attribution: Huawei icon artwork is
  redistributed for diagram interoperability; the General icons are original.

### Changed

- **READMEs rewritten (EN/PT)** — lean quick-starts with a single add-all
  install option per workflow (draw.io web, desktop app, VS Code + AI
  agents).
- **Libraries reorganized** — the 15 `color/` and 12 `line/` libraries
  became 16 per-category libraries under `libraries/`.
- **Catalog accuracy pass** — service names, removals and additions match
  the official product catalog.
- Installer prompts default to yes; a declined install writes nothing and
  exits non-zero.

### Removed

- The legacy `line/` black-and-white libraries and the superseded `color/`
  libraries.
- Retired or duplicate services, including AICS (never released) and
  TaurusDB for PostgreSQL (duplicates TaurusDB).

### Fixed

- Groups library format — a single "More Shapes" checkbox per group and
  `container=1` behavior so resizing carries child shapes.
- TMS icon corrected to the docs-portal product icon.
- Draw.io Integration detection covers all VS Code CLIs with an
  extensions-dir fallback.
- Installer hardening — `AGENTS.md` marker-order corruption no longer
  truncates user content; `.version` parsing tolerates CRLF; Windows
  APPDATA fallback when the environment variable is unset.
- Tooling runs on Python ≤ 3.11 (no PEP 701 syntax).

[4.0.0]: https://github.com/wallacelw/drawio-libraries/releases/tag/v4.0.0
