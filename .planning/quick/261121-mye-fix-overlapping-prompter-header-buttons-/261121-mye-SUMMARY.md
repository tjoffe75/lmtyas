---
quick_id: 261121-mye
status: complete
commit: 574bb42
---

# Quick 261121-mye Summary

- UI_Sheet.lua: Background button now anchors left of the Library button instead of the counter.
- tests/sheet_spec.lua: asserts Background -> Library -> counter anchor chain.
- Checks: luatest 21 specs 0 failures (default and --release), check_static clean, luacheck 0 warnings / 0 errors.
- Dev zip: E:\Egna_appar\lmtyas\dist\lmtyas-574bb42-dirty-dev.zip
- Fit at UI.MIN_W = 360: inner 328 px minus counter (~50), Library 64, Background 88 and three 8 px gaps leaves ~100 px for the title, which truncates on long titles. Confirm in-game.
- Pending: owner confirms in-game that the buttons no longer overlap.
