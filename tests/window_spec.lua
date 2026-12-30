local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
local frame = ns.UI.frame

local function reload(db)
  ns.UI:Hide()
  LMTYAS_DB = db
  ns.DB:Init()
end

-- DB defaults
T.eq(type(LMTYAS_DB.ui), "table", "ui table created")
T.eq(type(LMTYAS_DB.minimap), "table", "minimap table created")
reload({ schema = 1, ui = "garbage", minimap = 5 })
T.eq(type(LMTYAS_DB.ui), "table", "garbage ui replaced")
T.eq(type(LMTYAS_DB.minimap), "table", "garbage minimap replaced")
reload({ schema = 2 })
T.eq(LMTYAS_DB.ui, nil, "newer schema: ui not attached")
T.eq(LMTYAS_DB.minimap, nil, "newer schema: minimap not attached")
T.eq(type(ns.DB.ui), "table", "newer schema: session ui table")

-- Resize setup
T.eq(frame._bounds[1], ns.UI.MIN_W, "resize bounds min w")
T.eq(frame._bounds[2], ns.UI.MIN_H, "resize bounds min h")

-- Valid restore
reload({ schema = 1, ui = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 100, y = -50, w = 500, h = 400, shown = true } })
T.eq(frame:GetWidth(), 500, "restored w")
T.eq(frame:GetHeight(), 400, "restored h")
local p, rel, rp, x, y = frame:GetPoint(1)
T.eq(p, "TOP", "a place from before beta13 is told from the middle of the upper edge")
T.eq(rel, UIParent, "restored relative frame")
T.eq(rp, "TOPLEFT", "restored relPoint")
T.eq(x, 350, "the same place: half the width further in")
T.eq(y, -50, "restored y")
T.ok(ns.UI:IsShown(), "restored shown")

for _, c in ipairs({ { "CENTER", 0, 200 }, { "BOTTOMRIGHT", -250, 400 }, { "RIGHT", -250, 200 }, { "TOP", 0, 0 }, { "BOTTOM", 0, 400 } }) do
  reload({ schema = 1, ui = { point = c[1], relPoint = "CENTER", x = 0, y = 0, w = 500, h = 400 } })
  p, _, rp, x, y = frame:GetPoint(1)
  T.eq(table.concat({ p, rp, x, y }, " "), table.concat({ "TOP", "CENTER", c[2], c[3] }, " "), "from " .. c[1])
end

-- Invalid fallbacks
local bad = {
  { point = "NOWHERE", relPoint = "CENTER", x = 1, y = 1, w = 500, h = 400 },
  { point = "CENTER", relPoint = "CENTER", x = 0 / 0, y = 0 / 0, w = 500, h = 400 },
  { point = "CENTER", relPoint = "CENTER", x = 1 / 0, y = 1 / 0, w = 500, h = 400 },
}
for i, ui in ipairs(bad) do
  reload({ schema = 1, ui = ui })
  p, _, rp, x, y = frame:GetPoint(1)
  T.eq(p, "TOP", "bad pos point " .. i)
  T.eq(rp, "CENTER", "bad pos relPoint " .. i)
  T.eq(x, 0, "bad pos x " .. i)
  T.eq(y, 335, "bad pos y " .. i)
  T.eq(frame:GetWidth(), 500, "good size kept " .. i)
end
reload({ schema = 1, ui = { w = "big", h = "tall" } })
T.eq(frame:GetWidth(), ns.UI.DEFAULT_W, "bad w default")
T.eq(frame:GetHeight(), ns.UI.DEFAULT_H, "bad h default")
T.ok(not ns.UI:IsShown(), "not shown by default")
reload({ schema = 1, ui = { w = 100, h = 99999 } })
T.eq(frame:GetWidth(), ns.UI.MIN_W, "w clamps to min")
T.eq(frame:GetHeight(), 1080, "h clamps to UIParent")
reload({ schema = 1, ui = { shown = "yes" } })
T.ok(not ns.UI:IsShown(), "shown only when exactly true")

-- Grip
reload({ schema = 1 })
local relayouts, orig = 0, ns.UI.Relayout
ns.UI.Relayout = function(...) relayouts = relayouts + 1 return orig(...) end
local function resize()
  for _, hook in ipairs(frame._hooks.OnSizeChanged) do hook(frame) end
end
frame.grip._scripts.OnMouseDown(frame.grip)
T.eq(frame._sizing, "BOTTOMRIGHT", "grip starts sizing")
frame._w, frame._h = 480, 300
resize()
T.eq(relayouts, 0, "a hidden window waits until it is shown")
ns.UI:Show()
relayouts = 0
resize()
T.eq(relayouts, 1, "the lines are laid out again while the window is dragged")
frame.grip._scripts.OnMouseUp(frame.grip)
ns.UI.Relayout = orig
T.eq(ns.DB.ui.w, 480, "grip saves w")
T.eq(ns.DB.ui.h, 300, "grip saves h")
ns.UI:Hide()

-- Drag save
frame:ClearAllPoints()
frame:SetPoint("TOP", UIParent, "TOP", 12, -34)
frame._scripts.OnDragStop(frame)
T.eq(ns.DB.ui.point, "TOP", "drag saves point")
T.eq(ns.DB.ui.relPoint, "TOP", "drag saves relPoint")
T.eq(ns.DB.ui.x, 12, "drag saves x")
T.eq(ns.DB.ui.y, -34, "drag saves y")

-- Shown state and logout guard
ns.UI:Show()
T.eq(ns.DB.ui.shown, true, "show saved")
ns.UI:Hide()
T.eq(ns.DB.ui.shown, false, "hide saved")
ns.UI:Show()
WowStub.Fire("PLAYER_LOGOUT")
ns.UI:Hide()
T.eq(ns.DB.ui.shown, true, "logout hide does not overwrite")

T.eq(#WowStub.calls, 0, "no chat calls (window)")

-- Minimap button
local mb = ns.MinimapButton
T.eq(_G.LMTYASMinimapButton, mb.button, "global button")
local function near(a, b, label)
  T.ok(math.abs(a - b) < 1e-6, label .. " (" .. tostring(a) .. " vs " .. tostring(b) .. ")")
end

reload({ schema = 1 })
local bp, brel, brp, bx, by = mb.button:GetPoint(1)
local r = Minimap:GetWidth() / 2 + 5
T.eq(bp, "CENTER", "button point")
T.eq(brel, Minimap, "button relative to Minimap")
T.eq(brp, "CENTER", "button relPoint")
near(bx, math.cos(math.rad(225)) * r, "default x")
near(by, math.sin(math.rad(225)) * r, "default y")

near(mb.AngleFor(1, 0), 0, "angle 0")
near(mb.AngleFor(0, 1), 90, "angle 90")
near(mb.AngleFor(-1, 0), 180, "angle 180")
near(mb.AngleFor(0, -1), 270, "angle 270")

reload({ schema = 1, minimap = { angle = "x" } })
bx = select(4, mb.button:GetPoint(1))
near(bx, math.cos(math.rad(225)) * r, "string angle falls back")
reload({ schema = 1, minimap = { angle = 1 / 0 } })
bx = select(4, mb.button:GetPoint(1))
near(bx, math.cos(math.rad(225)) * r, "inf angle falls back")
mb.button:Show()
reload({ schema = 1, minimap = { hide = true } })
T.ok(not mb.button:IsShown(), "saved hide hides button")
reload({ schema = 1, minimap = { hide = "yes" } })
T.ok(mb.button:IsShown(), "hide only when exactly true")

-- Drag
reload({ schema = 1 })
mb.button._scripts.OnDragStart(mb.button)
T.ok(mb.button._scripts.OnUpdate ~= nil, "drag sets OnUpdate")
WowStub.cursor.x, WowStub.cursor.y = 100, 150
mb.button._scripts.OnUpdate(mb.button)
mb.button._scripts.OnDragStop(mb.button)
T.eq(mb.button._scripts.OnUpdate, nil, "drag clears OnUpdate")
near(ns.DB.minimap.angle, 90, "angle saved")

-- Click and tooltip
ns.LibraryUI.frame:Hide()
WowStub.Click(mb.button)
T.ok(ns.LibraryUI.frame:IsShown(), "click opens")
WowStub.Click(mb.button)
T.ok(not ns.LibraryUI.frame:IsShown(), "click closes")
mb.button._scripts.OnEnter(mb.button)
T.eq(GameTooltip.lines[1], "Let Me Tell You A Story", "tooltip title")
T.eq(GameTooltip.lines[2], ns.Copy.tipMinimapClick, "tooltip left hint")
T.eq(GameTooltip.lines[3], "Right-click to open the settings. Drag to move.", "tooltip right hint")
local clicks = table.concat(mb.button._clicks or {}, ",")
T.ok(clicks:find("LeftButtonUp", 1, true) ~= nil, "registers left click")
T.ok(clicks:find("RightButtonUp", 1, true) ~= nil, "registers right click")

-- Slash
WowStub.printed = {}
SlashCmdList["LMTYAS"]("minimap")
T.ok(not mb.button:IsShown(), "slash hides")
T.eq(ns.DB.minimap.hide, true, "hide saved")
T.eq(WowStub.printed[1], "lmtyas: minimap button hidden. Type /lmtyas minimap to show it again.", "hide message")
SlashCmdList["LMTYAS"]("minimap")
T.ok(mb.button:IsShown(), "slash shows")
T.eq(ns.DB.minimap.hide, false, "show saved")
T.eq(WowStub.printed[2], "lmtyas: minimap button shown.", "show message")

T.eq(#WowStub.calls, 0, "no chat calls (minimap)")

-- lmtyas saves these positions itself; the client's own copy per character is switched off
for _, name in ipairs({ "UI", "LibraryUI", "Import" }) do
  T.eq(ns[name].frame._dontSavePosition, true, name .. " opts out of the client's position saving")
end

return T.failures()
