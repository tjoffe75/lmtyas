local _, ns = ...

-- Tonight and the Next button.
local GHOST = "u:7" -- saved, but cannot be read this session
LMTYAS_DB = { schema = 1, storySeq = 7, stories = { [GHOST] = "damaged" } }
LMTYAS_CharDB = {
  schema = 1,
  tonight = { 5, { id = "b:hogger", told = 1 }, "x", { id = "b:hogger" }, { id = GHOST, told = true }, { id = "b:gone" }, {}, { id = "b:defias" } },
}
-- The last session ended on the last line, so the button asks for the next story during login.
LMTYAS_CharDB.resume = {
  storyId = "b:naralex", fp = ns.Story.GraphFingerprint(ns.Library["b:naralex"]), index = #ns.Story.Walk(ns.Library["b:naralex"]) + 1,
}
WowStub.now = 100
WowStub.Fire("ADDON_LOADED", "lmtyas")
ns.Shelves.SetBy("title") -- one plain list; tests/shelves_spec.lua has the shelves
T.eq(ns.Player:State().finished, true, "login at the end of a story")
T.eq(#WowStub.errors, 0, "a damaged list is cleaned before it is used")

local P, UI, Lib, Lists, C = ns.Player, ns.UI, ns.LibraryUI, ns.Lists, ns.Copy
local function wait(s) WowStub.now = WowStub.now + s end
local function names()
  local out = {}
  for _, item in ipairs(LMTYAS_CharDB.tonight) do out[#out + 1] = item.id .. (item.told and "*" or "") end
  return table.concat(out, " ")
end
local function told(id)
  local _, item = Lists.PlaceInTonight(id)
  return item ~= nil and item.told == true
end
local function rowOf(id)
  for _, row in ipairs(WowStub.InitRows(Lib.list)) do if row.storyId == id then return row end end
end

-- ===== Saved list =====
T.eq(names(), "b:hogger " .. GHOST .. "* b:defias", "sound items are kept, in order and once")
T.eq(LMTYAS_CharDB.schema, 1, "the data format is the same")
T.eq(LMTYAS_DB.tonight, nil, "Tonight belongs to the character")
T.eq(Lists.NextTonight(nil), "b:hogger", "the first untold")
T.eq(Lists.NextTonight("b:hogger"), "b:defias", "not the loaded one, and not one that cannot be read")
Lists.ClearTonight()
T.eq(names(), "", "cleared")

local _, one = ns.Own.Save("One", "o1\no2")
local _, two = ns.Own.Save("Two", "t1\nt2")
local _, three = ns.Own.Save("Three", "x1")

-- ===== The end of a story =====
local function calls() return #WowStub.calls end
local function press(text)
  WowStub.Click(UI.sendButton)
  if text then WowStub.Echo("say", text) end
end
local function tellOne(echoLast)
  UI:Show()
  P:Load(one)
  wait(5)
  press("o1")
  press(echoLast and "o2" or nil)
  T.eq(P:State().finished, true, "at the end")
end

Lists.AddTonight(one)
Lists.AddTonight(two)
Lists.AddTonight(one)
T.eq(names(), one .. " " .. two, "added last, and only once")
tellOne(true)
T.eq(names(), one .. "* " .. two, "told: ticked")
T.eq(UI.sendButton:GetText(), "Next: Two", "the button names the next story")
T.eq(UI.sendButton.lmtyasEmber, false, "without ember")
T.eq(UI.sendKeyText:IsShown(), false, "and without a key")
WowStub.Enter(UI.sendButton)
T.eq(GameTooltip.lines[1], "Next: Two", "tooltip title")
T.eq(GameTooltip.lines[2], C.tipNextTonightBody, "tooltip body")

-- the key
local before = calls()
LMTYAS_SendNext()
UI:Hide()
LMTYAS_SendNext()
UI:Show()
T.eq(P:State().storyId, one, "the key loads nothing")
T.eq(calls(), before, "and sends nothing")

-- double click: the first loads, the second must not speak
wait(0.7)
WowStub.Click(UI.sendButton)
T.eq(P:State().storyId, two, "Next loads the story")
T.eq(UI.sendButton:GetText(), C.sendLabel, "the button is Send again")
WowStub.Click(UI.sendButton)
T.eq(calls(), before, "a double click sends nothing")
wait(0.5)
WowStub.Click(UI.sendButton)
T.eq(calls(), before, "nor a click half a second later")
wait(0.2)
WowStub.Click(UI.sendButton)
T.eq(calls(), before + 1, "a later click sends one line")
WowStub.Echo("say", "t1")
press("t2")
T.eq(names(), one .. "* " .. two .. "*", "both told")
T.eq(UI.sendButton:GetText(), C.nextStoryLabel, "nothing left: the Library")
wait(1)
WowStub.Click(UI.sendButton)
T.eq(Lib.frame:IsShown(), true, "which opens")

-- the list changes while the button waits
Lists.AddTonight(three)
T.eq(UI.sendButton:GetText(), "Next: Three", "added while finished")
ns.Own.Save("Three |cffff0000renamed", "x1", three)
T.eq(UI.sendButton:GetText(), "Next: Three cffff0000renamed", "a new title shows, as plain text")
Lists.RemoveTonight(three)
T.eq(UI.sendButton:GetText(), C.nextStoryLabel, "removed again")
Lib.frame:Hide()

-- at the saved place
P:Load(three)
P:Load(two)
P:Next()
WowStub.Echo("say", "t1")
Lists.ClearTonight()
Lists.AddTonight(two)
P:Load(one)
P:JumpTo(2)
P:Skip()
T.eq(UI.sendButton:GetText(), "Next: Two", "offered after Skip too")
wait(1)
WowStub.Click(UI.sendButton)
T.eq(P:State().index, 2, "goes on where the story was left")

-- ===== What counts as told =====
Lists.ClearTonight()
Lists.AddTonight(one)
Lists.AddTonight(two)
P:Load(one)
P:JumpTo(2)
P:Skip()
T.eq(told(one), false, "skipping the last line is not telling it")
T.eq(UI.sendButton:GetText(), "Next: Two", "and the story just left is not offered")
P:Load(one)
P:StartRehearsal()
P:Next() P:Next()
T.eq(P:State().finished, true, "rehearsed to the end")
T.eq(told(one), false, "a rehearsal ticks nothing")
T.eq(UI.sendButton:GetText(), C.rehearsalDoneLabel, "and offers nothing")
P:StopRehearsal()

-- the last line was not heard
WowStub.pendingTimers = {}
tellOne(false)
T.eq(told(one), true, "ticked at the last line")
WowStub.RunTimers()
T.eq(told(one), false, "dropped: the tick goes")
T.eq(UI.sendButton:GetText(), C.sendLabel, "and the button is Send")
WowStub.Echo("say", "o2")
T.eq(told(one), true, "a late echo brings it back")
T.eq(UI.sendButton:GetText(), "Next: Two", "with the offer")

-- told earlier tonight, and the second telling is dropped
WowStub.pendingTimers = {}
tellOne(false)
WowStub.RunTimers()
T.eq(told(one), true, "an earlier telling still counts")

-- dropped while a rehearsal is running
Lists.RemoveTonight(one)
Lists.AddTonight(one)
WowStub.pendingTimers = {}
tellOne(false)
P:StartRehearsal()
local label = UI.sendButton:GetText()
WowStub.RunTimers()
T.eq(told(one), false, "the tick goes during a rehearsal too")
T.eq(P:IsRehearsing(), true, "the rehearsal goes on")
T.eq(UI.sendButton:GetText(), label, "with its own button")
WowStub.Echo("say", "o2")
T.eq(told(one), true, "late echo during the rehearsal")
P:StopRehearsal()

-- an animation as the last line has no echo
local _, bow = ns.Own.Save("Bow", "/bow")
Lists.AddTonight(bow)
P:Load(bow)
P:Next()
T.eq(told(bow), true, "ends with an animation: told")

-- ===== Long title =====
do
  local _, long = ns.Own.Save(("Long title "):rep(5), "l1")
  Lists.ClearTonight()
  Lists.AddTonight(long)
  UI.sendButton:SetWidth(156)
  P:Load(one)
  P:JumpTo(2)
  P:Skip()
  local fs = UI.sendButton:GetFontString()
  T.eq(fs:GetWidth(), 140, "a long title is cut off inside the button")
  WowStub.Enter(UI.sendButton)
  T.ok(GameTooltip.lines[1]:find("Long title Long title Long title Long title Long title", 1, true), "all of it in the tooltip")
  P:Load(one)
  T.eq(fs:GetWidth(), 0, "other labels are not limited")
  ns.Own.Delete(long)
  T.eq(names(), "", "a deleted story leaves the list")
end

-- ===== In the Library =====
Lists.ClearTonight()
for _, id in ipairs({ two, "b:hogger", one }) do Lists.AddTonight(id) end
ns.DB.charDb.tonight[2].told = true
Lib:Open()
WowStub.Click(Lib.tabs.tonight)
T.eq(#Lib.elements, 3, "the tab has the list and nothing else")
T.eq(Lib.elements[1].id .. Lib.elements[2].id .. Lib.elements[3].id, two .. "b:hogger" .. one, "in the teller's order")
T.eq(Lib.clearListButton:IsShown(), true, "Clear list shows")
do
  Lib.selectedId = "b:hogger"
  local rows = WowStub.InitRows(Lib.list)
  T.eq(rows[1].Number:GetText(), "1.", "number")
  T.eq(rows[1].Tick:IsShown(), false, "no tick")
  T.eq(rows[2].Number:GetText(), "", "told: no number")
  T.eq(rows[2].Tick:IsShown(), true, "but a tick")
  T.eq(rows[2].Text._alpha, 0.5, "dimmed")
  T.eq(rows[3].Number:GetText(), "3.", "the number is the place in the list")
  T.eq(rows[3].Text._alpha, 1, "not dimmed")
  T.eq(rows[2].Up:IsShown(), true, "the chosen row keeps its buttons here")
  T.eq(rows[1].Up:IsShown(), false, "others at rest have none")
  -- controls
  WowStub.Enter(rows[1])
  T.ok(rows[1].Up:IsShown() and rows[1].Down:IsShown() and rows[1].Remove:IsShown() and not rows[1].Add:IsShown(), "controls on Tonight")
  T.eq(rows[1].Up:IsEnabled(), false, "first: up is grey")
  T.eq(rows[1].Down:IsEnabled(), true, "first: down works")
  T.eq(rows[3].Down:IsEnabled(), false, "last: down is grey")
  -- a reused row
  Lib.view._init(rows[2], { hint = "x" })
  T.ok(not rows[2].Tick:IsShown() and rows[2].Text._alpha == 1, "a reused row is clean")

  Lib.selectedId = one
  WowStub.Click(rows[1].Down)
  T.eq(names(), "b:hogger* " .. two .. " " .. one, "moved down")
  T.eq(Lib.selectedId, one, "the selection stays")
  T.eq(Lib.list._retained, true, "and the scroll place")
  WowStub.Click(rowOf(one).Up)
  T.eq(names(), "b:hogger* " .. one .. " " .. two, "moved up")
  Lists.MoveTonight("b:hogger", -1)
  T.eq(names(), "b:hogger* " .. one .. " " .. two, "nothing above the first")

  -- on the other tabs
  Lib:SetTab("all")
  T.eq(Lib.clearListButton:IsShown(), false, "Clear list only on Tonight")
  T.eq(rowOf(two).Number:GetText(), "", "no numbers")
  T.eq(rowOf("b:hogger").Text._alpha, 1, "nothing dimmed")
  local other, listedRow = rowOf("b:defias"), rowOf(two)
  WowStub.Enter(other)
  WowStub.Enter(listedRow)
  T.ok(other.Add:IsShown() and not other.Up:IsShown() and not other.Remove:IsShown(), "a story can be added")
  T.ok(listedRow.Remove:IsShown() and not listedRow.Up:IsShown() and not listedRow.Add:IsShown(), "or removed")
  WowStub.Click(other.Add)
  T.eq(names(), "b:hogger* " .. one .. " " .. two .. " b:defias", "added from the row")
  T.eq(Lib.selectedId, one, "without selecting it")
  WowStub.Click(rowOf(one).Remove)
  T.eq(names(), "b:hogger* " .. two .. " b:defias", "removed from the row")
  T.ok(ns.Library[one] ~= nil, "the story is still there")

  Lib:SetTab("tonight")
  -- filters keep the numbers
  Lib.state.q = "Two"
  Lib:Refresh(true)
  T.eq(rowOf(two).Number:GetText(), "2.", "numbers from the whole list")
  Lib:ClearFilters()

  -- shelves are for All
  ns.Shelves.SetBy("region")
  Lib:Refresh(true)
  T.eq(Lib.elements[1].id, "b:hogger", "no shelves on Tonight")
  T.eq(Lib.views:IsShown(), false, "nor a way to sort them")
  ns.Shelves.SetBy("title")

  -- More
  Lib:SetTab("all")
  local function item(text)
    for _, i in ipairs(WowStub.OpenMenu(Lib.moreButton)) do if i.text == text then return i end end
  end
  Lib.selectedId = nil
  T.eq(item(C.addTonight).enabled, false, "nothing selected: grey")
  Lib.selectedId = one
  Lib:Refresh()
  item(C.addTonight).pick()
  T.ok(Lists.PlaceInTonight(one), "added from More")
  item(C.removeTonight).pick()
  T.eq(Lists.PlaceInTonight(one), nil, "removed from More")

  Lib:SetTab("tonight")
  WowStub.Click(Lib.clearListButton)
  T.eq(names(), "", "Clear list")
  T.eq(Lib.elements[1].hint, C.noTonight, "and the tab says so")
end

-- full
WowStub.printed = {}
for i = 1, 51 do
  LMTYAS_DB.stories["u:" .. 1000 + i] = "x"
  Lists.AddTonight("u:" .. 1000 + i)
end
T.eq(#LMTYAS_CharDB.tonight, 50, "at most 50")
T.eq(WowStub.printed[1], "lmtyas: Tonight is full (50 stories). Remove one first.", "and it says so")

T.eq(#WowStub.errors, 0, "no errors")

return T.failures()
