---
phase: 05-release
plan: 02
subsystem: ci
tags: [luacheck, github-actions, packager]
requires: []
provides: [clean luacheck, ci.yml check+release jobs, pinned lupa]
affects: [05-04]
key-files:
  created: [.github/workflows/ci.yml, tools/requirements.txt]
  modified: [.luacheckrc, tests/voice_spec.lua]
decisions:
  - "No addon Lua changed; only test-local rename (D-18)"
metrics:
  completed: 2026-11-24
---

# Phase 5 Plan 02: CI and lint gate Summary

luacheck is clean (0 warnings / 0 errors in 62 files) and `.github/workflows/ci.yml` gates every push/PR with a `check` job and publishes `v*` tags through a least-privilege `release` job using BigWigsMods/packager@v2.

## Tasks
1. Task 1 (commit: chore(05-02) luacheck clean, lupa pinned): `.release/**` excluded, read_globals and test globals added, `mk(text,...)` parameter renamed to `body` in tests/voice_spec.lua, `tools/requirements.txt` = `lupa==2.8`. luatest normal and `--release`: 32 specs, 0 failures.
2. Task 2 (commit: ci(05-02) workflow): check job (luacheck, unittest, luatest x2, check_static, cached check_verbatim, packager `-d`, build.py, check_package.py) and release job (`needs: check`, tag-only, `contents: write`, CF_API_TOKEN + GITHUB_TOKEN, no Wago).

## Deviations from Plan
None. The worktree was reset to the expected base 13aa71f at start (per the branch check). Verification used the main checkout's `.venv` and `tools/bin/luacheck.exe` (gitignored, absent from the worktree). The workflow's structural checks were verified with grep rather than the single python one-liner (shell guard refused the compound command); results matched the acceptance criteria.

## Known Stubs
None.

## Notes
tools/check_package.py is created by plan 05-01; the workflow references it by path. The live CI run is in plan 05-04; the check_verbatim online-vs-self-test fallback is documented in a YAML comment.

## Self-Check: PASSED
