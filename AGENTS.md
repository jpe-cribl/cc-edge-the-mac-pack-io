---
skill-groups: [core, review]
---
# AGENTS.md

AI-assistant guardrails for this Cribl Edge pack. Generic tooling comes from
the pack template.

## What this repo is

Cribl Edge pack `visicore-edge-the-mac-pack-io` (the ID in `package.json`).

## Scope

| Layer | Source of truth |
| --- | --- |
| Template-managed tooling and workflows | The pack template |
| Pack-specific content | This repository |

## Top-level rules

- Keep template-managed tooling and workflows aligned with the pack
  template. Change generic behavior there first; follow its
  `docs/file-boundary.md`.
- Bump `package.json` version on `main`; shared release automation creates
  the tag and publishes the pack. Never create tags by hand.
- Follow the `cribl` skill from the `cribl@vct-cribl` plugin and, for this
  VisiCore pack, the `visicore-cribl-packs` skill from
  `visicore-cribl@vct-cribl`.
