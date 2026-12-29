local _, ns = ...
local S = ns.Story

local function has(list, needle)
  for _, e in ipairs(list) do if e:find(needle, 1, true) then return true end end
  return false
end
local function mk(bg)
  return {
    id = "t:bg", schema = 1, rev = 1, title = "T", start = "main", background = bg,
    nodes = { main = { lines = { { kind = "say", text = "x" } } } },
  }
end
local function bad(bg, label)
  local ok, errs = S.Validate(mk(bg))
  T.eq(ok, false, label .. " rejected")
  T.ok(has(errs, "background"), label .. " error mentions background")
end

-- Validation: accepted shapes
T.ok(S.Validate(mk(nil)), "no background validates")
T.ok(S.Validate(mk({ { heading = "Names", text = "Line one\nLine two" } })), "newline in text allowed")

-- Validation: rejections
bad("text", "background not a table")
bad({}, "empty background")
local many = {}
for i = 1, S.BG_MAX_SECTIONS + 1 do many[i] = { heading = "H" .. i, text = "t" } end
bad(many, "too many sections")
bad({ "str" }, "section not a table")
bad({ { text = "t" } }, "missing heading")
bad({ { heading = "", text = "t" } }, "empty heading")
bad({ { heading = 5, text = "t" } }, "non-string heading")
bad({ { heading = ("h"):rep(65), text = "t" } }, "heading over 64 bytes")
bad({ { heading = "H" } }, "missing text")
bad({ { heading = "H", text = "" } }, "empty text")
bad({ { heading = "H", text = 5 } }, "non-string text")
bad({ { heading = "H", text = "a|cffff0000b" } }, "pipe in text")
bad({ { heading = "H|", text = "t" } }, "pipe in heading")
bad({ { heading = "H", text = "a\1b" } }, "control byte in text")
bad({ { heading = "H", text = ("x"):rep(S.BG_MAX_BYTES + 1) } }, "oversize total")

-- Starter story background
local st = ns.Library["b:starter"]
T.ok(st and st.background, "starter has background")
if st and st.background then
  T.ok(S.Validate(st), "starter validates")
  local want = { "Names", "Places", "Facts", "If asked...", "Sources" }
  T.eq(#st.background, #want, "starter section count")
  local total = 0
  for i, sec in ipairs(st.background) do
    T.eq(sec.heading, want[i], "starter heading " .. i)
    total = total + #sec.heading + #sec.text
    T.ok(not sec.text:find("[\128-\255]"), "ascii only " .. i)
  end
  T.ok(total < 2000, "starter background under 2000 bytes")
end

-- UI: panel, button, Format, render, read-only
LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
local Sh = ns.Sheet
T.ok(Sh ~= nil, "ns.Sheet exists")
T.eq(Sh.button:GetText(), "Background", "button text")
-- Title bar: title | Background | Library | gear | close
do
  local p, rel, rp = Sh.button:GetPoint(1)
  T.eq(p, "RIGHT", "Background anchors by its RIGHT")
  T.eq(rel, ns.UI.libraryButton, "Background sits left of Library")
  T.eq(rp, "LEFT", "Background relPoint LEFT")
end
T.eq(Sh.frame:IsShown(), false, "sheet hidden at load")
T.eq(Sh:IsShown(), false, "IsShown false at load")
WowStub.Click(Sh.button)
T.eq(Sh:IsShown(), true, "click shows sheet")
WowStub.Click(Sh.button)
T.eq(Sh:IsShown(), false, "click hides sheet")

T.eq(Sh.Format(nil), Sh.EMPTY, "Format(nil) is EMPTY")
T.eq(Sh.Format({}), Sh.EMPTY, "Format({}) is EMPTY")
T.eq(Sh.EMPTY, "This story has no background sheet.", "EMPTY text")
local fmt = Sh.Format(st.background)
T.eq(fmt:sub(1, 17), ns.Style.DIM_CODE .. "Names|r", "Format starts with first heading")
for _, sec in ipairs(st.background) do
  T.ok(fmt:find(ns.Style.DIM_CODE .. sec.heading .. "|r\n", 1, true) ~= nil, "Format has " .. sec.heading)
end
T.ok(Sh.Format({ { heading = "H", text = "a|b" } }):find("a||b", 1, true) ~= nil, "pipe escaped")
do
  local function plain(t) return (t:gsub("|cff%x%x%x%x%x%x", ""):gsub("|r", "")) end
  local G = "|cffffd100"
  T.eq(Sh.Format({ { heading = "Names", text = "Hogger, a gnoll.\nNo comma here." } }),
    ns.Style.DIM_CODE .. "Names|r\n" .. G .. "Hogger|r, a gnoll.\nNo comma here.\n", "names stand out")
  T.ok(Sh.Format({ { heading = "If asked...", text = "Who? \"Me.\"" } }):find(G .. "Who?|r \"Me.\"", 1, true), "so do questions")
  T.ok(not Sh.Format({ { heading = "Facts", text = "One, two." } }):find(G, 1, true), "other sections are plain")
  for id, story in pairs(ns.Library) do
    if story.background then
      local want = {}
      for _, sec in ipairs(story.background) do want[#want + 1] = sec.heading .. "\n" .. sec.text .. "\n" end
      T.eq(plain(Sh.Format(story.background)), table.concat(want, "\n"), "nothing is lost or added: " .. id)
    end
  end
end

T.eq(Sh.renderedId, "b:starter", "rendered starter")
T.eq(Sh.editBox:GetText(), fmt, "editBox shows starter sheet")

-- Story without background re-renders to the empty message
ns.Story.Register({
  id = "t:nobg", schema = 1, rev = 1, title = "NoBG", start = "main",
  nodes = { main = { lines = { { kind = "say", text = "hi" } } } },
})
ns.Player:Load("t:nobg")
T.eq(Sh.renderedId, "t:nobg", "renderedId follows story")
T.eq(Sh.editBox:GetText(), Sh.EMPTY, "editBox shows empty message")
ns.Player:Load("b:starter")
T.eq(Sh.editBox:GetText(), fmt, "back to starter sheet")

-- Read-only: user typing is reverted, programmatic SetText is not
local onChange = Sh.editBox:GetScript("OnTextChanged")
Sh.editBox:SetText("typed")
onChange(Sh.editBox, true)
T.eq(Sh.editBox:GetText(), fmt, "user edit reverted")
Sh.editBox:SetText("programmatic")
onChange(Sh.editBox, false)
T.eq(Sh.editBox:GetText(), "programmatic", "non-user change not reverted")
Sh.editBox:SetText(fmt)

-- Toggling never talks to chat
local before = #WowStub.calls
WowStub.Click(Sh.button)
WowStub.Click(Sh.button)
T.eq(#WowStub.calls, before, "toggle makes no chat calls")

-- The Library's sheet changes side when the window is moved to the right edge
do
  local lib = ns.LibraryUI.frame
  rawset(UIParent, "GetRight", function() return 1366 end)
  lib.GetLeft, lib.GetRight = function() return 303 end, function() return 1063 end
  Sh.ShowFor("b:starter", lib)
  T.eq((Sh.viewer:GetPoint(1)), "TOPLEFT", "to the right of the Library")
  T.eq(select(4, Sh.viewer:GetPoint(1)), 3, "whole on the screen where the Library opens at first")
  lib.GetLeft, lib.GetRight = function() return 586 end, function() return 1346 end
  lib._scripts.OnDragStop(lib)
  T.eq((Sh.viewer:GetPoint(1)), "TOPRIGHT", "to the left once there is no room")
  Sh.HideViewer()
  lib.GetLeft, lib.GetRight = nil, nil
  rawset(UIParent, "GetRight", nil)
end

-- An own story that is edited shows its new background at once, in the prompter's sheet and beside the Library.
do
  local src = "hello\n@background\n## Names\n%s"
  local ok, id = ns.Own.Save("Edited sheet", src:format("Old text"))
  T.ok(ok, "saved")
  ns.Player:Load(id)
  Sh.ShowFor(id, ns.LibraryUI.frame)
  ns.Own.Save("Edited title", src:format("New text"), id)
  T.ok(Sh.editBox:GetText():find("New text", 1, true) ~= nil, "the prompter's sheet follows the edit")
  T.ok(Sh.viewerEdit:GetText():find("New text", 1, true) ~= nil, "the Library's viewer follows the edit")
  T.eq(Sh.viewer.TitleText:GetText(), "Edited title", "and so does its title")
  T.eq(Sh.viewerId, id, "the viewer stays open")
  Sh.HideViewer()
  ns.Own.Save("Edited title", src:format("Third text"), id)
  T.eq(Sh.viewer:IsShown(), false, "an edit does not open a closed viewer")
end
