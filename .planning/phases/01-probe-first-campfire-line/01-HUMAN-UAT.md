---
status: partial
phase: 01-probe-first-campfire-line
source: [01-VERIFICATION.md]
started: 2026-11-20T10:11:33Z
updated: 2026-11-20T10:24:30Z
---

## Current Test

[awaiting human testing]

## Tests

### 1. Click the lmtyas entry in the AddOn Compartment
expected: Clicking the lmtyas entry opens or closes the teleprompter window, and hovering it shows the tooltip "Click to open or close the teleprompter." The entry is registered (verified in-game), but the compartment button is hidden by OneForAll.
result: [pending]

### 2. Find the Key Bindings header
expected: "Let Me Tell You A Story" is listed in Options → Keybindings, probably under "AddOns", with "Send next line" and "Show / hide window". The numpad bindings already work.
result: issue — owner: "under keybindings finns det ingen tydlig överskrift för vårt addon" (there is no clear header for the addon in Keybindings). The bindings work, but they are not findable under a clear "Let Me Tell You A Story" heading.

### 3. Send a line indoors
expected: Indoors, Numpad 1 sends the next line just as it does outdoors.
result: [pending]

## Summary

total: 3
passed: 0
issues: 1
pending: 2
skipped: 0
blocked: 0

## Gaps

- id: G-01
  test: 2
  status: deferred
  todo: .planning/todos/pending/keybinding-header.md (owner: fix later)
  summary: The addon's bindings have no clear header or category in the Forever Keybindings UI. Bindings.xml only sets header="LMTYAS" on the first binding. A fix is likely an explicit category for the addon's bindings, so that they appear as their own "Let Me Tell You A Story" section; verify this against the Forever client.
