---
phase: 05-release
plan: 01
subsystem: release-packaging
tags: [license, packaging, ci-gate]
requires: []
provides: [LICENSE, Stories/LICENSE, tools/check_package.py]
affects: [05-02]
tech-stack:
  added: []
  patterns: [stdlib python gate, unittest with subprocess]
key-files:
  created: [LICENSE, Stories/LICENSE, tools/check_package.py, tests/test_check_package.py]
  modified: [tools/build.py, tests/test_build.py, .gitignore]
requirements-completed: [REL-02, REL-01]
duration: short
completed: 2026-11-24
---

# Phase 5 Plan 01: Licenses and package parity gate Summary

MIT code license, CC BY-NC 4.0 story license (with fan-work notice), build.py now ships Stories/LICENSE, and a stdlib check_package.py gate that proves packager zip equals build.py zip with no dev content.

## Tasks
1. Licenses + build.py Stories/LICENSE + .gitignore (`.release/`, `*.whl`) - commit "feat(05-01): add MIT + CC BY-NC licenses..." (tests RED then GREEN).
2. tools/check_package.py + 13 unittests - commit "feat(05-01): add check_package.py...".

## Deviations from Plan
- Worktree had no `.venv`; verification used system `python` (3.11). All tests (16) and check_static pass.
- Task 2: test file and script were written together, so the separate RED run was skipped; tests pass against the implementation.
- Worktree base was reset to the specified commit 13aa71f at start (per instructions).
- luatest.py was not run (no Lua changes; needs tooling not present in worktree).

## Known Stubs
None.

## Self-Check: PASSED
