# Phase 3: Own Stories: Import, Library & Branching - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-20
**Phase:** 03-own-stories-import-library-branching
**Areas discussed:** Import markup syntax, Choosing at a branch, Import window & preview, Library browser

The pending todo `phase01-review-hardening` matched by keyword. It was already folded into and fixed in Phase 2, so it was not re-folded.

---

## Import markup syntax

| Question | Options | Selected |
|----------|---------|----------|
| Line split | One text line = one line / Paragraphs with sentence auto-split | One text line = one line |
| Emote markers | `*...*`, `/e`, `/me` / Only `*...*` and `/e` | `*...*`, `/e`, `/me` |
| Anim syntax | `/bow`-style slash token / `[anim: bow]` tag | Slash token |
| Branch syntax | `@section` + `? prompt` + `-> Label @section` / Indented blocks under options | Sections + option arrows |
| Say marker | Accept `/s` and `say:` / Plain only | Accept `/s` and `say:` |
| Unknown slash line | Preview error / Import as say / Convert to note | Preview error |
| Graph checks | Missing target = error, others = warning / You decide | Missing target = error, others = warning |

## Choosing at a branch

| Question | Options | Selected |
|----------|---------|----------|
| Choice UI | Option rows in the list / Buttons in the button bar | Option rows in the list |
| Choice keys | "Choose option N" keybinds / Send picks option 1 + cycle / Mouse only | Keybinds |
| Pick sends? | Pure navigation / Option can carry a say line | Pure navigation |
| Back over a choice | On the choice, pick cleared / Previous pick highlighted | Pick cleared |
| List view | Walked path only / Path + hover peek | Walked path only |
| Max options | 2–4 / 2–9 | **2–9** (not the recommended option) |
| Resume | Restore path of picks / Back to last choice | Restore path of picks |
| Keybind count (follow-up) | 9 binds / Keep 4 | 9 binds (owner uses numpad 1–9) |

## Import window & preview

| Question | Options | Selected |
|----------|---------|----------|
| Layout | Side-by-side paste \| preview / Two-step | Side-by-side |
| Refresh | Live, debounced / Preview button | Live, debounced |
| Save rules | Errors block, warnings allowed / Always allow | Errors block, warnings allowed |
| Background | Yes via markup / Bundled only | Yes via markup |
| Re-open | Store source + re-import / One-way import | Store source + re-import |
| Same title | Ask replace or keep both / Always save as new | Ask |
| Size limit | You decide / No limit | You decide |

## Library browser

| Question | Options | Selected |
|----------|---------|----------|
| Placement | Own window / Docked panel / Dropdown menu | Own window |
| Row info | Title, lines, branch tag, progress / Title only | Title, lines, branch tag, progress |
| Switching | Confirm then switch (per-story positions) / Silent / Reset old story | Confirm then switch |
| Actions | Tell, Edit text, Delete / Tell and Delete | Tell, Edit text, Delete |
| Storage | Account-wide / Per character | Account-wide |

## Claude's Discretion

- Import size cap, schema bump vs. schema 1, node choice and goto representation, fingerprint over the graph, window sizes and sort order, the confirm mechanism, and parser edge cases.

## Deferred Ideas

- Branch hover preview, say-on-pick options, the line editor (EDIT-01/02), and Phase 4 filters, search, pick-for-me and duplicate.
