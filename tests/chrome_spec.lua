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
T.eq(ns.Sheet.button.lmtyasKind, "secondary", "sheet button is only text")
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
T.eq(t.r, S.C.edge[1], "blur restores ring")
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
T.eq(bar.lmtyasStyled, true, "bar with track and thumb is flagged styled")
-- Without template children the bar stays stock and unflagged, so a later call can still skin it (WR-02).
local bare = CreateFrame("Frame", nil, UIParent)
S.ScrollThumb(bare)
T.eq(bare.lmtyasStyled, nil, "bare bar not flagged")
bare.Track = CreateFrame("Frame", nil, bare)
bare.Track.Thumb = CreateFrame("Frame", nil, bare.Track)
S.ScrollThumb(bare)
T.eq(bare.lmtyasStyled, true, "bare bar skinned on retry")

-- Window title bound (WR-01) ------------------------------------------------------
local win = CreateFrame("Frame", nil, UIParent)
win:SetSize(300, 200)
S.Window(win, "Short")
T.eq(win.TitleText:GetWidth(), 0, "short title keeps natural width")
win.TitleText:SetText(string.rep("x", 60))
T.eq(win.TitleText:GetWidth(), 300 - S.TITLE_X - S.TITLE_SIDE, "long title clamped inside frame")
win.TitleText:SetText("Short again")
T.eq(win.TitleText:GetWidth(), 0, "clamp released for short title")
T.ok(win.CloseButton ~= nil, "close button")
WowStub.Click(win.CloseButton)
T.eq(win:IsShown(), false, "it closes the window")
-- Keep the shared fill list to the five real windows checked below.
for i = #S.fills, 1, -1 do if S.fills[i] == win.Bg then table.remove(S.fills, i) end end
T.ok(ns.UI.editBox.lmtyasFill ~= nil, "inline edit fill")

-- Library and Import windows ---------------------------------------------------
local Lib, Imp = ns.LibraryUI, ns.Import
for _, f in ipairs({ LMTYASLibraryFrame, LMTYASImportFrame }) do
  T.eq(f.lmtyasStyled, true, "window styled")
  T.ok(f.CloseButton ~= nil, "window close button")
end
T.eq(LMTYASImportFrame.TitleText:GetText(), "New story", "import title")
T.eq(LMTYASLibraryFrame.TitleText:GetText(), ns.Copy.libraryTitle, "library title")

local kinds = { tellButton = "primary", moreButton = "secondary", backgroundButton = "secondary",
  tonightButton = "secondary", favouriteButton = "secondary", importButton = "secondary",
  pickButton = "secondary", clearButton = "secondary", filterButton = "secondary", emptyImport = "normal" }
for name, kind in pairs(kinds) do T.eq(Lib[name].lmtyasKind, kind, name .. " kind") end
T.eq(Imp.saveButton.lmtyasKind, "primary", "save primary")
T.eq(Imp.cancelButton.lmtyasKind, "normal", "cancel normal")

T.eq(Imp.toneDropdown.lmtyasStyled, true, "dropdown styled")
T.ok(Lib.searchBox.lmtyasFill ~= nil, "search fill")
T.ok(Imp.titleBox.lmtyasFill ~= nil, "import title fill")
T.ok(Imp.box.lmtyasFill ~= nil, "import paste fill")

-- One filled button in each window
local filled = { [Lib.tellButton] = true, [Imp.saveButton] = true, [ns.UI.sendButton] = true }
for b in pairs(filled) do T.eq(b.lmtyasEmber, true, "filled") end

local rows = WowStub.InitRows(Lib.list)
local checked = 0
for _, r in ipairs(rows) do
  if r.Highlight then
    checked = checked + 1
    T.eq(r.Highlight._gradient and r.Highlight._gradient.orient, "HORIZONTAL", "library glow gradient")
    T.ok(r.Highlight._tex and r.Highlight._tex.r == 1 and r.Highlight._tex.g == 1, "glow base white")
    r.Highlight:Show()
    T.eq(r.Highlight.Bar:IsShown(), true, "the bar shows with the fade")
    r.Highlight:SetShown(false)
    T.eq(r.Highlight.Bar:IsShown(), false, "and goes with it")
  end
end
T.ok(checked > 0, "library rows checked")

-- Only the prompter and its sheet are seen through. The rest hide what is behind them.
S.SetOpacity(0.75)
T.eq(#S.fills, 2, "two fills follow the opacity")
T.eq(ns.UI.frame.Bg._tex.a, 0.75, "the prompter")
T.eq(ns.Sheet.frame.Bg._tex.a, 0.75, "and its sheet")
for name, f in pairs({
  library = Lib.frame, import = Imp.frame, help = ns.WriteHelp.frame, welcome = ns.Welcome.frame,
  offer = _G.LMTYASOfferFrame, copy = _G.LMTYASCopyTextFrame,
}) do T.eq(f.Bg._tex.a, 1, name .. " is solid") end

-- The window opened or clicked last is in front
for name, f in pairs({ library = Lib.frame, import = Imp.frame, prompter = ns.UI.frame, welcome = ns.Welcome.frame }) do
  T.ok(f:IsToplevel(), name .. " comes forward when clicked")
end
T.eq(ns.WriteHelp.frame:IsToplevel(), false, "a docked panel follows its window")
Lib:Open()
Imp:Open()
T.eq(WowStub.raised, Imp.frame, "opened in front")
Lib:Open()
T.eq(WowStub.raised, Lib.frame, "also when it was open already")

return T.failures()
