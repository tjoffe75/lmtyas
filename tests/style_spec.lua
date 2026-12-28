local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local S = ns.Style
T.ok(S ~= nil, "ns.Style exists")
if not S then return T.failures() end

local function reload(db)
  ns.UI:Hide()
  LMTYAS_DB = db
  ns.DB:Init()
end

-- Validators
T.eq(S.ValidateOpacity(nil), 0.95, "opacity nil")
T.eq(S.ValidateOpacity("x"), 0.95, "opacity string")
T.eq(S.ValidateOpacity(0 / 0), 0.95, "opacity nan")
T.eq(S.ValidateOpacity(math.huge), 0.95, "opacity inf")
T.eq(S.ValidateOpacity(-math.huge), 0.95, "opacity -inf")
T.eq(S.ValidateOpacity(0.1), 0.7, "opacity low clamp")
T.eq(S.ValidateOpacity(0.5), 0.7, "opacity low clamp 0.5")
T.eq(S.ValidateOpacity(2), 1, "opacity high clamp")
T.eq(S.ValidateOpacity(0.83), 0.85, "opacity rounds")
T.eq(S.ValidateOpacity(0.7), 0.7, "opacity min")
T.eq(S.ValidateOpacity(1), 1, "opacity max")
T.eq(S.ValidateOpacity(0.75), 0.75, "opacity 0.75")
for _, k in ipairs({ "small", "normal", "large" }) do T.eq(S.ValidateTextSize(k), k, "size " .. k) end
T.eq(S.ValidateTextSize(nil), "normal", "size nil")
T.eq(S.ValidateTextSize(5), "normal", "size number")
T.eq(S.ValidateTextSize("huge"), "normal", "size huge")
T.eq(S.ValidateTextSize("LARGE"), "normal", "size LARGE")

T.eq(S.ValidateFlag(true), true, "flag true")
for _, v in ipairs({ false, "yes", 1 }) do T.eq(S.ValidateFlag(v), false, "flag " .. tostring(v)) end
T.eq(S.ValidateFlag(nil), false, "flag nil")

-- DB_READY validation
reload({ schema = 1, ui = { opacity = "x", opacityRev = 2, textSize = 5 } })
T.eq(LMTYAS_DB.ui.opacity, 0.95, "garbage opacity written back")
T.eq(LMTYAS_DB.ui.textSize, "normal", "garbage size written back")
T.eq(S.opacity, 0.95, "style opacity")

-- one-time migration of pre-opacityRev data (the owner's auto-written 0.8)
reload({ schema = 1, ui = { opacity = 0.8 } })
T.eq(LMTYAS_DB.ui.opacity, 0.95, "old opacity moved to new default")
T.eq(LMTYAS_DB.ui.opacityRev, 2, "opacityRev written")
for _, bg in ipairs(S.fills) do T.eq(bg._tex.a, 0.95, "fill alpha after migration") end
reload({ schema = 1, ui = { opacity = 0.75, opacityRev = 2 } })
T.eq(LMTYAS_DB.ui.opacity, 0.75, "migrated data keeps choice")
reload({ schema = 1, ui = { opacity = 0.5, opacityRev = 2 } })
T.eq(LMTYAS_DB.ui.opacity, 0.7, "saved below minimum clamps and is written back")

reload({ schema = 1, ui = { libraryFiltersOpen = "x" } })
T.eq(LMTYAS_DB.ui.libraryFiltersOpen, nil, "a setting that is no longer used goes")

reload({ schema = 1, ui = { opacity = 0.75, opacityRev = 2, textSize = "large" } })
T.eq(ns.UI.BADGE_W, 56, "large badge width")
T.eq(select(2, S.fonts.row:GetFont()), 14, "large row font")
T.eq(select(2, S.fonts.badge:GetFont()), 12, "large badge font")
T.eq(select(2, S.fonts.sheet:GetFont()), 13, "large sheet font")

-- SetOpacity
S.SetOpacity(0.75)
T.ok(#S.fills > 0, "fills registered")
for _, bg in ipairs(S.fills) do T.eq(bg._tex.a, 0.75, "fill alpha") end
T.eq(ns.DB.ui.opacity, 0.75, "opacity persisted")
T.eq(LMTYASMainFrame._alpha, nil, "frame alpha untouched")

-- SetTextSize
local full, reinit = ns.UI.list._full or 0, ns.UI.list._reinit or 0
S.SetTextSize("small")
T.eq(ns.UI.BADGE_W, 44, "small badge width")
T.eq(ns.DB.ui.textSize, "small", "size persisted")
T.ok((ns.UI.list._full or 0) > full, "relayout full")
T.ok((ns.UI.list._reinit or 0) > reinit, "relayout reinit")
S.SetTextSize("normal")

-- Prompter chrome
local f = LMTYASMainFrame
T.eq(f.lmtyasStyled, true, "frame styled")
local inFills = false
for _, bg in ipairs(S.fills) do if bg == f.Bg then inFills = true end end
T.ok(inFills, "Bg in fills")
T.eq(f.TitleText:GetText(), "", "the prompter's bar has the story's title instead")
T.ok(f.CloseButton ~= nil, "close button")
local n = #S.fills
S.Window(f, "x")
T.eq(#S.fills, n, "Window idempotent")

-- Rows
ns.UI:Show()
ns.Player:Load(ns.DEFAULT_STORY_ID)
local rows = WowStub.InitRows(ns.UI.list)
local cur, emote
for _, r in ipairs(rows) do
  if not cur and r.Highlight and r.Highlight:IsShown() then cur = r end
  if not emote and r.Badge:GetText() == "EMOTE" then emote = r end
end
T.ok(cur ~= nil, "current row found")
if cur then
  local t = cur.Highlight._tex
  T.ok(t and t.r == 1 and t.g == 1 and t.b == 1, "glow base white")
  T.eq(cur.Highlight._gradient and cur.Highlight._gradient.orient, "HORIZONTAL", "glow gradient")
  T.eq(cur.Text._fontObject, S.fonts.row, "row font object")
end
T.eq(ns.UI.measure._fontObject, S.fonts.row, "measure font")
T.ok(emote ~= nil, "emote row found")
if emote then
  local c, e = emote.Badge._color, S.BADGE_COLORS.emote
  T.ok(c and c.r == e.r and c.g == e.g and c.b == e.b, "emote badge colour")
end
T.eq(ns.UI.sendButton.lmtyasKind, "primary", "send primary")
T.eq(ns.UI.restartButton.lmtyasKind, "secondary", "restart secondary")


-- Text boxes are left-aligned: the box takes its alignment from the font.
local LEFT = "GameFontHighlightLeft"
for name, box in pairs({ import = ns.Import.box, copy = ns.CopyText.box }) do
  T.eq(box._fontObject, LEFT, name .. " box font")
  T.eq(box:GetEditBox().fontName, LEFT, name .. " box keeps the font when its text is set")
end
for name, eb in pairs({ title = ns.Import.titleBox, search = ns.LibraryUI.searchBox, line = ns.UI.editBox }) do
  T.eq(eb._fontObject, LEFT, name .. " field font")
end
T.eq(ns.Style.fonts.sheet._justifyH, "LEFT", "background sheet font")

return T.failures()
