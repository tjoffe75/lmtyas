local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local rows = ns.Player:State().rows
local SN = ns.Player:State().sendableTotal

-- Entry point: window hidden, full walk, one chat call per sendable press, notes cost no press
ns.UI:Hide()
WowStub.printed = {}
for i = 1, SN do
  local before = #WowStub.calls
  local r = LMTYAS_SendNext()
  T.ok(r.ok, "hidden press ok " .. i)
  T.eq(#WowStub.calls - before, 1, "one call per press " .. i)
  T.eq(WowStub.printed[#WowStub.printed - (ns.Player:State().finished and 1 or 0)],
    ("lmtyas: sent line %d/%d."):format(i, SN), "hidden print " .. i)
end
WowStub.printed = {}
LMTYAS_SendNext()
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.finishedChat, "hidden finished print")
ns.Player:Restart()

-- Shown window: no print
ns.UI:Show()
WowStub.printed = {}
LMTYAS_SendNext()
T.eq(#WowStub.printed, 0, "no print while shown")
ns.UI:Hide()
ns.Player:Restart()

-- Failure copy while hidden (the cursor always rests on a sendable row)
WowStub.printed = {}
WowStub.state.lockdown = true
LMTYAS_SendNext()
WowStub.state.lockdown = false
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.errorsFull.lockdown, "hidden lockdown print")

-- Bindings.xml: parsed text checks
local bf = io.open("Bindings.xml", "rb")
if bf then
  local x = bf:read("*a"); bf:close()
  T.ok(x:find('name="LMTYAS_SEND_NEXT"', 1, true) ~= nil, "binding present")
  T.ok(x:find("default=", 1, true) == nil, "no default key")
  T.ok(x:find("runOnUp", 1, true) == nil, "no runOnUp")
end

-- Shown window walked through to the finished state never errors
ns.UI:Show()
ns.Player:Restart()
for _ = 1, SN do WowStub.Click("LMTYASSendButton") end
T.eq(ns.Player:State().finished, true, "shown walk reaches finished")
T.eq(#rows > 0, true, "rows exist")

-- ===== Scrolling list prompter =====
local UI, C, P = ns.UI, ns.Copy, ns.Player
local N = #rows
local function colorIs(f, c, label)
  T.ok(f._color ~= nil and f._color.r == c.r and f._color.g == c.g and f._color.b == c.b, label)
end
local function seek(i)
  P:Restart()
  while P:State().index < i and not P:State().finished do P:Next() end
end

ns.UI:Show()
P:Load(ns.DEFAULT_STORY_ID)
local st = P:State()
T.eq(#UI.list._dp.elements, N, "one element per playlist row")
T.eq(UI.list._dp.elements[3].index, 3, "element index")
T.eq(UI.list._dp.elements[3].row, st.rows[3], "element row")
T.eq(UI.list._scrollTo.index, st.leadStart, "scroll anchors on leadStart after load")
T.eq(UI.list._scrollTo.align, 0.33, "scroll align one third")
T.eq(UI.titleText:GetText(), ns.Library["b:starter"].title, "title")
T.eq(UI.counterText:GetText(), "1 / " .. SN, "counter 1")
T.eq(UI.statusText:GetText(), C.ready, "ready status")
T.eq(UI.sendButton:GetText(), "Send next line", "send label")

-- Row phases and colours: cursor on row 2 with the opening note as lead (D-07a)
local frames = WowStub.InitRows(UI.list)
colorIs(frames[2].Text, NORMAL_FONT_COLOR, "current row gold")
T.eq(frames[2].Highlight:IsShown(), true, "current highlight shown")
T.eq(frames[1].Num:GetText(), "", "a note has no number")
T.eq(frames[1].Text:GetText(), "Note: " .. rows[1].text, "a note says so")
colorIs(frames[1].Text, ns.Style.NOTE_COLOR, "lead note in note colour")
T.eq(frames[1]._alpha, 1, "lead note undimmed")
T.eq(frames[3].Highlight:IsShown(), false, "upcoming no highlight")
colorIs(frames[3].Text, HIGHLIGHT_FONT_COLOR, "upcoming normal")
T.eq(frames[3]._alpha, 1, "upcoming alpha 1")
T.eq(frames[2].Text:GetText(), "Tjoff " .. rows[2].text, "emote shows name")
T.eq(frames[2].Num:GetText(), "1", "the first line to send is number 1")
T.eq(frames[3].Num:GetText(), "2", "and so on, as in the counter")
T.eq(frames[2].Text._fontObject, ns.Style.fonts.current, "the current line is larger")
T.eq(frames[3].Text._fontObject, ns.Style.fonts.row, "the others are not")
T.eq(frames[4].Text:GetText(), "Tjoff " .. C.animActions[rows[4].token] .. ".", "animation in words")
colorIs(frames[4].Text, ns.Style.BADGE_COLORS.anim, "animation colour")
T.eq(frames[3].Flag:GetText(), "", "short row no flag")

-- After the press that passes the note: rows 1-7 passed (dimmed), row 8 lead (undimmed)
seek(9)
T.eq(UI.list._scrollTo.index, 8, "scroll anchors on the lead note")
frames = WowStub.InitRows(UI.list)
T.ok(frames[1]._alpha < 1, "passed row dimmed")
T.ok(frames[7]._alpha < 1, "passed row 7 dimmed")
T.eq(frames[8]._alpha, 1, "lead note row 8 alpha 1")
colorIs(frames[8].Text, ns.Style.NOTE_COLOR, "lead note in note colour")
colorIs(frames[9].Text, NORMAL_FONT_COLOR, "row 9 current gold")
T.eq(UI.counterText:GetText(), P:State().pos .. " / " .. SN, "counter follows pos")

-- Sent status and scroll after a press
seek(7)
WowStub.Click("LMTYASSendButton")
T.eq(UI.statusText:GetText(), C.sent:format(6, "SAY"), "sent status uses pos")
T.eq(UI.list._scrollTo.align, 0.33, "scroll after send")

-- Lockdown: red, cursor unchanged
seek(7)
WowStub.state.lockdown = true
WowStub.Click("LMTYASSendButton")
WowStub.state.lockdown = false
T.eq(UI.statusText:GetText(), C.errors.lockdown, "lockdown status")
T.eq(UI.statusColor, "error", "lockdown red")
T.eq(P:State().index, 7, "cursor unchanged on lockdown")

-- Finished state
seek(N + 1)
T.eq(UI.sendButton:GetText(), "Choose next story", "finished label")
T.eq(UI.sendButton:IsEnabled(), true, "finished: enabled")
T.eq(UI.counterText:GetText(), SN .. " / " .. SN, "finished counter")
WowStub.PickMenu(UI.menuButton, "Restart")
T.eq(UI.statusText:GetText(), C.restarted, "restart status")
T.eq(UI.sendButton:IsEnabled(), true, "restart enabled")

-- Byte flags and split rows
ns.Story.Register({
  id = "t:flags", schema = 1, rev = 1, title = "Flags", start = "main",
  nodes = { main = { lines = {
    { kind = "say", text = ("word "):rep(60) },
    { kind = "say", text = ("a"):rep(210) },
    { kind = "say", text = ("b"):rep(50) },
    { kind = "anim", token = "BOW" },
  } } },
})
T.ok(P:Load("t:flags"), "flags story loads")
T.eq(#UI.list._dp.elements, 5, "split adds a row")
frames = WowStub.InitRows(UI.list)
local f1 = frames[1].Flag:GetText()
T.ok(f1:find("^part 1/2, %d+ bytes$") ~= nil, "split flag text")
colorIs(frames[1].Flag, RED_FONT_COLOR, "split flag red")
T.eq(frames[3].Flag:GetText(), "210 bytes", "warn flag text")
colorIs(frames[3].Flag, ORANGE_FONT_COLOR, "warn flag orange")
T.eq(frames[4].Flag:GetText(), "", "50-byte row no flag")
T.eq(frames[1].Num:GetText() .. frames[2].Num:GetText(), "12", "each part of a split line is its own press and number")
for i = 1, 5 do
  T.ok(WowStub.Extent(UI.list, i) >= UI.ROW_MIN, "extent >= min " .. i)
end
ns.Library["t:flags"] = nil
P:Load(ns.DEFAULT_STORY_ID)

-- No story / finished states never error (WR-02)
UI:Refresh({ index = 1, total = 0, sendableTotal = 0, pos = 0, finished = false, rows = {} }, nil, nil)
UI:Refresh(P:State(), nil, nil)

-- Constants (IN-04)
T.eq(UI.DEFAULT_W, 440, "DEFAULT_W")
T.eq(UI.DEFAULT_H, 430, "DEFAULT_H")
T.eq(UI.MIN_W, 360, "MIN_W")
T.eq(UI.MIN_H, 300, "MIN_H")
T.eq(UI.ANCHOR, 0.33, "ANCHOR")

-- No "|" in anything displayed
for i = 1, N + 1 do
  seek(i)
  for _, fs in ipairs({ UI.titleText, UI.counterText, UI.statusText, UI.sendButton }) do
    T.ok(not tostring(fs:GetText()):find("|", 1, true), "no pipe " .. i)
  end
end
for _, fr in ipairs(WowStub.InitRows(UI.list)) do
  for _, fs in ipairs({ fr.Num, fr.Text, fr.Flag }) do
    T.ok(not tostring(fs:GetText()):find("|", 1, true), "no pipe in row")
  end
end

return T.failures()
