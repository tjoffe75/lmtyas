---
phase: 05-release
plan: 04
subsystem: release
tags: [curseforge, github-actions, beta, publish]
requires: ["05-01", "05-02", "05-03"]
provides:
  - public GitHub repo with clean history
  - CurseForge project id in the TOC
  - published v1.0.0-beta1 on CurseForge and GitHub
affects: [05-05]
key-files:
  created:
    - .planning/phases/05-release/05-HISTORY-SCAN.md
  modified:
    - lmtyas.toc
    - tools/check_package.py
    - tests/test_check_package.py
decisions:
  - "History rewritten to the GitHub noreply address before going public; published from a new repo"
metrics:
  tasks: 3
  completed: 2026-12-27
---

# Phase 5 Plan 04: First publish Summary

`v1.0.0-beta1` is published as a beta on CurseForge and as a GitHub prerelease, from commit 8251210, which passed every CI gate.

## Links

- Green CI on main: https://github.com/tjoffe75/lmtyas/actions/runs/52181022738
- Tag run (check and release): https://github.com/tjoffe75/lmtyas/actions/runs/52181397179
- GitHub release: https://github.com/tjoffe75/lmtyas/releases/tag/v1.0.0-beta1
- Beta zip: https://github.com/tjoffe75/lmtyas/releases/download/v1.0.0-beta1/lmtyas-v1.0.0-beta1-forever.zip
- CurseForge project: https://wow.curseforge.com/projects/1910488

## Commits

- 393b5be (hash before the history rewrite): ignore CRLF/LF differences in the parity check
- 8251210: add CurseForge project id

## Verification

- The packager log reports a successful CurseForge upload for game version 1.60.1, type beta.
- The downloaded zip passes check_package.py against a local release build (33 files). Its TOC has Interface 16001, Version v1.0.0-beta1 and project id 1910488.
- The full history (302 commits) was scanned again for secrets and sensitive paths before going public: no hits.

## Deviations from Plan

- The first CI run failed at the parity check. Fixed in quick task 261227-vpg.
- Author email was changed to the GitHub noreply address in all commits, so commit hashes in documents written before 2026-12-27 no longer resolve in this repo.
- The asset is named `lmtyas-v1.0.0-beta1-forever.zip`; the plan expected no `-forever` suffix.
- The first tag push was rejected with "Your repository is disabled" right after the visibility change. A retry of the same push worked.
- The plan was executed inline, without gsd-executor.

## Open items

- Owner: confirm on CurseForge that the file shows game version WoW: Forever, and that the project and file are approved.
- The generated changelog is the full commit history (about 700 lines). Add a hand-written changelog before v1.0.0.
