---
phase: 05-release
plan: 03
subsystem: release-docs
tags: [readme, curseforge, policy, toc]
requires: []
provides:
  - public README
  - CurseForge description and shot list
  - Blizzard policy review
  - TOC X-Website / X-License
affects: [05-04]
key-files:
  created:
    - .planning/phases/05-release/05-CF-DESCRIPTION.md
    - .planning/phases/05-release/05-POLICY-REVIEW.md
  modified:
    - README.md
    - lmtyas.toc
decisions:
  - "Policy review leaves two owner checkboxes (ESRB-T skim of stories, re-read policy page)"
metrics:
  tasks: 2
  completed: 2026-11-24
---

# Phase 5 Plan 03: Public face Summary

Player-facing README matching real commands, bindings and settings, a paste-ready CurseForge description with 8-shot list, a documented Blizzard policy review, and X-Website/X-License in the TOC.

## Commits

- 4f8e87f: README and TOC
- Task 2 commit: CF description, policy review, todo moved to completed (see git log)

## Deviations from Plan

- Worktree base was corrected to 13aa71f via the mandated reset (it started on an older commit lacking the plan file).
- `tools/luatest.py --release` could not run: the `lupa` Python module is not installed here. `check_static.py` and `build.py` pass (system Python; no `.venv` in the worktree). The TOC edit only adds two header comment lines.
- LICENSE and Stories/LICENSE are linked by path only; plan 05-01 creates them.

## Known Stubs

None. Owner checkboxes in the policy review are intentional.

## Self-Check: PASSED

README.md, 05-CF-DESCRIPTION.md, 05-POLICY-REVIEW.md exist; todo moved; both task commits present.
