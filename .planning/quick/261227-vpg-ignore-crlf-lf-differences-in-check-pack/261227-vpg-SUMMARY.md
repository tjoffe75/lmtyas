---
status: complete
---

# Quick 261227-vpg: Ignore CRLF/LF differences in check_package parity gate

The packager ships text files as CRLF while tools/build.py ships the repo bytes, so the first GitHub CI run (52174953212) reported 22 LF files as different. `norm()` now converts CRLF to LF for .lua, .md, .toc, .txt and .xml. Real content changes and binary files are still compared exactly.

## Commit
- 393b5be fix(quick-261227-vpg): ignore CRLF/LF differences in package parity check

## Changes
- tools/check_package.py: `TEXT_SUFFIXES` replaces the TOC/Bindings-only rule; docstring updated.
- tests/test_check_package.py: three new tests. `test_crlf_in_all_text_files` failed before the fix.
- .venv recreated with Python 3.11.9 and lupa 2.8 (gitignored, not committed).

## Gates
unittest 19 OK. luatest 32 specs, 0 failures (normal and --release). luacheck 0/0 in 62 files. check_static OK.

## Deviation
- Planned and executed inline, without gsd-planner and gsd-executor: they need the Bash tool, which this session did not have.
