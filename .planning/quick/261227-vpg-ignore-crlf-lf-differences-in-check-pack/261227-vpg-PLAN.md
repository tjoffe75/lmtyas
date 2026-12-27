---
phase: quick-261227-vpg
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - tools/check_package.py
  - tests/test_check_package.py
autonomous: true
---

# Quick 261227-vpg: Ignore CRLF/LF differences in check_package parity gate

<objective>
The first CI run on GitHub (run 52174953212) failed at "Package parity check": 22 files
"content differs". Every one is LF in the repo; the seven Lua files that are already CRLF
matched. The packager ships text files as CRLF while tools/build.py ships the bytes as-is.
The gate must ignore line endings in text files and still catch every other difference.
</objective>

<tasks>

<task type="auto">
  <name>Task 1: Normalize line endings for all text files</name>
  <files>tests/test_check_package.py, tools/check_package.py</files>
  <action>
    Add a failing test where the packager zip has CRLF in .lua, .md, .toc and .xml, plus tests
    that a real content change combined with CRLF, and a CRLF difference in a binary file, still
    fail. Then make norm() convert CRLF to LF for text suffixes and update the module docstring.
  </action>
  <verify>
    <automated>.venv/Scripts/python -m unittest discover -s tests -p "test_*.py"</automated>
  </verify>
  <done>New tests fail before the fix and pass after; CI parity check is green on main.</done>
</task>

<task type="auto">
  <name>Task 2: Recreate .venv (gitignored, not committed)</name>
  <files>.venv</files>
  <action>
    The old .venv points at C:\Program Files\Python311, gone after the Windows reinstall.
    Recreate it with Python 3.11 and install tools/requirements.txt.
  </action>
  <verify>
    <automated>.venv/Scripts/python tools/luatest.py</automated>
  </verify>
  <done>All local gates run from .venv.</done>
</task>

</tasks>
</content>
