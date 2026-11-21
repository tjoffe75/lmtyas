---
quick_id: 261121-mye
type: quick
source: .planning/phases/03-own-stories-import-library-branching/03-HUMAN-UAT.md (gap, test 3)
---

# Quick 261121-mye: Fix overlapping prompter header buttons

Background (UI_Sheet.lua) and Library (UI.lua) both anchored RIGHT to UI.counterText LEFT -8, so they overlapped.

## Task 1
- Anchor the Background button RIGHT to UI.libraryButton LEFT -8 (UI_Sheet.lua loads after UI.lua).
- Header reads: title | Background | Library | counter. Title stays anchored to the Background button.
- Add anchor assertions to tests/sheet_spec.lua.
- Verify: luatest (default + --release), check_static, luacheck; build dev zip.
