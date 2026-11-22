local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local S = ns.Style

local function inFills(bg)
  for _, f in ipairs(S.fills) do if f == bg then return true end end
  return false
end

-- Docked sheet ---------------------------------------------------------------
T.eq(ns.Sheet.GAP, 10, "sheet gap is 10")
ns.Sheet.Dock()
T.eq(select(4, LMTYASSheetFrame:GetPoint(1)), 10, "dock offset 10")
T.eq(LMTYASSheetFrame.lmtyasStyled, true, "sheet styled")
T.ok(inFills(LMTYASSheetFrame.Bg), "sheet Bg in fills")
T.eq(LMTYASSheetFrame.TitleText:GetText(), "Background", "sheet title")
T.eq(ns.Sheet.button.lmtyasKind, "normal", "sheet button normal")
T.eq(ns.Sheet.editBox._fontObject, S.fonts.sheet, "sheet font bound")
S.SetTextSize("large")
T.eq(select(2, S.fonts.sheet:GetFont()), 13, "sheet font follows preset")
S.SetTextSize("normal")

-- Library viewer ---------------------------------------------------------------
ns.LibraryUI:Toggle()
ns.Sheet.ShowFor(ns.DEFAULT_STORY_ID, ns.LibraryUI.frame)
T.eq(LMTYASLibrarySheetFrame.lmtyasStyled, true, "viewer styled")
T.eq(select(4, LMTYASLibrarySheetFrame:GetPoint(1)), 10, "viewer offset 10")
T.eq(ns.Sheet.viewerEdit._fontObject, S.fonts.sheet, "viewer font bound")

-- Input skin -------------------------------------------------------------------
local eb = CreateFrame("EditBox", nil, UIParent)
eb.Left, eb.Middle, eb.Right = eb:CreateTexture(), eb:CreateTexture(), eb:CreateTexture()
S.Input(eb)
T.eq(eb.Left._shown, false, "input Left hidden")
T.eq(eb.Middle._shown, false, "input Middle hidden")
T.eq(eb.Right._shown, false, "input Right hidden")
T.ok(eb.lmtyasFill ~= nil and eb.lmtyasFill._tex.a == 0.55, "input fill 55%")
for _, h in ipairs(eb._hooks.OnEditFocusGained or {}) do h(eb) end
local t = eb.lmtyasBorder[1]._tex
T.ok(t.r == 1 and t.g == 0.82 and t.b == 0, "focus gold ring")
for _, h in ipairs(eb._hooks.OnEditFocusLost or {}) do h(eb) end
t = eb.lmtyasBorder[1]._tex
T.eq(t.r, S.C.edgeHi[1], "blur restores ring")
S.Input(eb)
local plain = CreateFrame("EditBox", nil, UIParent)
S.Input(plain)
T.ok(plain.lmtyasFill ~= nil, "input without template children")

-- Scroll thumb -----------------------------------------------------------------
local bar = CreateFrame("Frame", nil, UIParent)
bar.Track = CreateFrame("Frame", nil, bar)
bar.Track.Thumb = CreateFrame("Frame", nil, bar.Track)
for _, k in ipairs({ "Begin", "Middle", "End" }) do
  bar.Track.Thumb[k] = bar.Track.Thumb:CreateTexture()
  bar.Track[k] = bar.Track:CreateTexture()
end
S.ScrollThumb(bar)
for _, k in ipairs({ "Begin", "Middle", "End" }) do
  T.eq(bar.Track.Thumb[k]._alpha, 0, "thumb " .. k .. " hidden")
end
S.ScrollThumb(CreateFrame("Frame", nil, UIParent))
T.eq(ns.UI.scrollBar.lmtyasStyled, true, "prompter bar styled flag")
T.ok(ns.UI.editBox.lmtyasFill ~= nil, "inline edit fill")

return T.failures()
