# Phase 2: Full Teleprompter - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-20
**Phase:** 02-full-teleprompter
**Areas discussed:** Prompter list & navigation, Edit-before-send, Background sheet, Blocked sends & resume

---

## Todos folded

| Option | Description | Selected |
|--------|-------------|----------|
| Send-path hardening | WR-01..05 from 01-REVIEW.md | ✓ |
| Keybinding header | Own section in Key Bindings | ✓ |
| Minimap button | Native draggable minimap button | ✓ |

## Prompter list & navigation

| Question | Options | Selected |
|----------|---------|----------|
| List style | Full list with auto-scroll / Big current line plus list / You decide | Full list with auto-scroll |
| Jump | Single click / Double-click / Right-click menu | Single click sets the next line |
| Nav keybinds | Previous / Skip / Restart / Buttons only | Previous, Skip, Restart |
| Resize | Free resize with a minimum / Resize plus font slider / You decide | Free resize with a minimum |
| Notes | Inline and auto-passed / Take a press / Beside lines | Inline and auto-passed |
| Byte counter | Only near the limit / Always / Current line only | Only near the limit |
| Restart confirm | Confirm mid-story / Never | Confirm mid-story |

## Edit-before-send

| Question | Options | Selected |
|----------|---------|----------|
| Edit UI | Inline edit box in the row / Field under the list / Popup | Inline edit box in the row |
| Edit scope | Until sent or restart / One-shot / Persist across reload | Until sent or restart |
| Improvise | No, edit only / Insert a one-off line | No, edit only |
| Edit kind | Text only / Text plus kind toggle | Text only |

## Background sheet

| Question | Options | Selected |
|----------|---------|----------|
| Placement | Docked side panel / Separate window / Tab in the prompter | Docked side panel |
| Data shape | Titled sections / Single text block / Fixed fields | Titled sections |
| Copyable | Read-only selectable / Plain text | Read-only selectable |

## Blocked sends & resume

| Question | Options | Selected |
|----------|---------|----------|
| Blocked | Advance then roll back / Wait for the echo / Mark red with no rollback | Advance then roll back |
| Resume key | Per character / Account-wide | Per character |
| Story changed | Remap by text, else reset / Always reset / Ask | Remap by text, else reset |
| Restore | Position plus window / Position only | Position plus window |

## Claude's Discretion

- Visual details, the confirm-dialog mechanism, the fingerprint algorithm, the echo timeout and pending-send bookkeeping, split markers, a possible schema bump, and the starter story's background sheet text (which the owner reviews).

## Deferred Ideas

- Improvised line insertion, changing a line's kind while editing, a font-size setting, and edit overrides that persist across reload.
