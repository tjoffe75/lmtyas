# Phase 5: Release - Discussion Log

> **Audit trail only.** Do not use this file as input to planning, research or execution agents.
> The decisions are in CONTEXT.md. This log keeps the alternatives that were considered.

**Date:** 2026-11-23
**Phase:** 05-release
**Areas discussed:** Licenses, CurseForge listing & version, CI pipeline & gates, Release checklist & first run

---

## Todo cross-reference

| Option | Selected |
|--------|----------|
| Close phase01-review-hardening as done (covered by PLAY-06/07) | ✓ |
| Fold into Phase 5 | |

## Licenses

| Question | Options | Selected |
|----------|---------|----------|
| Code license | MIT / GPL-3.0 / All rights reserved | MIT |
| Story license | CC BY-NC 4.0 / CC BY 4.0 / CC BY-NC-ND 4.0 / All rights reserved | CC BY-NC 4.0 |
| File layout | LICENSE + Stories/LICENSE / LICENSE + LICENSE-STORIES.md at root / You decide | LICENSE + Stories/LICENSE |
| Extra notice | Short fan-work notice / License only | Short fan-work notice |

## CurseForge listing & version

| Question | Options | Selected |
|----------|---------|----------|
| First version | v1.0.0 Release / v0.9.0-beta then v1.0.0 / v1.0.0-beta | v1.0.0 Release |
| Targets | CF + GitHub Releases / CF only / CF + GitHub + Wago | CF + GitHub Releases |
| Repo visibility | Make public / Keep private / Public but strip .planning | Make public |
| Project page | Claude drafts, owner creates / Owner writes it | Claude drafts, owner creates |

## CI pipeline & gates

| Question | Options | Selected |
|----------|---------|----------|
| Gates | luacheck + specs + static/verbatim / luacheck only / none | All four gates, blocking |
| Triggers | Checks on push/PR + publish on v* tags / tags only | Checks on push/PR + publish on tags |
| Build parity | Packager is source of truth, build.py for dev / build.py in CI | Packager is source of truth + parity check |
| Pre-release | v1.0.0-beta1 first / straight to v1.0.0 | v1.0.0-beta1 first |

## Release checklist & first run

| Question | Options | Selected |
|----------|---------|----------|
| Fresh install | CF beta1 zip + wipe SavedVariables (backup) / new character only | CF zip + wipe SV with backup |
| Send matrix | Full matrix / smoke test | Full matrix |
| Non-ASCII text | Swedish åäö + 3-byte chars / Swedish only | Swedish + 3-byte chars |
| First-run help | No new UI, docs only / one-time chat hint | No new UI |

## Claude's Discretion

- Workflow YAML details, CI tool installation, implementation of the parity check, wording of the policy review, and optional cleanup of the 4.1 IN items.

## Deferred Ideas

- First-run chat hint, Wago publishing, stripping .planning from public history.
