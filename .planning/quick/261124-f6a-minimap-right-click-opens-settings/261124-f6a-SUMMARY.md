# Quick 261124-f6a: Minimap right-click opens settings

Right-click on the minimap button opens the lmtyas Settings category through a shared `ns.SettingsUI:Open()`. Left-click still toggles the prompter, and the tooltip now lists both clicks.

## Commit
- 8c18a81 feat(quick-261124-f6a): minimap right-click opens settings

## Changes
- UI_Settings.lua: new `S:Open()` (combat refusal, pcall, same message). Returns true or false. The slash handler calls it. `OpenToCategory` still appears once.
- Minimap.lua: registers "LeftButtonUp" and "RightButtonUp". OnClick dispatches on the mouse button. The tooltip has two lines (left-click, right-click and drag).
- tests/wowstub.lua: `RegisterForClicks` records the clicks; `WowStub.Click(f, mouseButton)`.
- tests/window_spec.lua and tests/settings_spec.lua: tooltip, click registration, right-click open, left-click toggle, combat refusal, `Open()` return values, and no chat calls.

## Gates
luatest 32 specs, 0 failures. luacheck 0 errors. check_static OK.

## Deviation
- tests/wowstub.lua is CRLF, not LF as the plan said. Its CRLF was preserved. The other four files are LF. The `git diff --stat` and `-w --ignore-cr-at-eol` outputs matched.
- The right-click open assertions are in settings_spec, not window_spec. The plan allowed this fallback.

## Zip
E:\Egna_appar\lmtyas\dist\lmtyas-8c18a81-dirty-dev.zip (contains the updated Minimap.lua and UI_Settings.lua)

## In-game check
- Right-click the minimap button: Esc > Options > AddOns > Let Me Tell You A Story opens.
- Left-click toggles the prompter.
- The hover tooltip shows the two lines.
- In combat, right-click prints "lmtyas: options are not available yet."
