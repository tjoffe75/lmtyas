local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, C = ns.Player, ns.Copy
local function st() return P:State() end

local function deepCopy(v)
  if type(v) ~= "table" then return v end
  local c = {}
  for k, x in pairs(v) do c[k] = deepCopy(x) end
  return c
end
local function same(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then return a == b end
  for k, v in pairs(a) do
    if not same(v, b[k]) then return false end
  end
  for k in pairs(b) do
    if a[k] == nil then return false end
  end
  return true
end
local function saved()
  return deepCopy({ resume = LMTYAS_CharDB.resume, positions = LMTYAS_CharDB.positions })
end
-- Printed lines without the colour wrapper.
local function printed()
  local out = {}
  for i, l in ipairs(WowStub.printed) do out[i] = (l:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  return out
end
local function printedHas(text)
  for _, l in ipairs(printed()) do
    if l:find(text, 1, true) then return true end
  end
  return false
end

local SOURCE = "# a note\nsay: One.\n*waves*\n/bow\n? Which?\n-> Left @a\n-> Right @b\n\n"
  .. "@a\nLeft one.\nLeft two.\n-> @end\n\n@b\nRight one.\n-> @end\n\n@end\nThe end."
local okSave, id = ns.Own.Save("Practice", SOURCE)
T.ok(okSave, "story saved")
-- rows: 1 note, 2 say, 3 emote, 4 anim, 5 choice, then the branch

-- ===== Full pass: nothing reaches the sender =====
do
  P:Load(id)
  local realSend, sends = ns.Sender.Send, 0
  ns.Sender.Send = function(...)
    sends = sends + 1
    return realSend(...)
  end
  local calls, before = #WowStub.calls, saved()
  ns.UI:Show()
  T.eq(st().rehearsing, false, "live at start")
  T.eq(P:StartRehearsal(), true, "started")
  T.eq(P:IsRehearsing() and st().rehearsing, true, "rehearsing")
  T.eq(P:StartRehearsal(), false, "second start refused")
  WowStub.printed = {}
  local r = P:Next()
  T.ok(r.ok and r.rehearsed and r.sent == false, "rehearsed result")
  T.eq(r.pos, 1, "result position")
  T.eq(printed()[1], "[Rehearsal] You say: One.", "say line")
  T.eq(WowStub.printed[1]:find("|cffb9ab8c", 1, true), 1, "note colour")
  P:Next()
  T.eq(printed()[2], "[Rehearsal] You: waves", "emote line")
  P:Next()
  T.eq(printed()[3], "[Rehearsal] Animation: Bow", "animation line")
  T.eq(#WowStub.printed, 3, "exactly one line per press")
  r = P:Next()
  T.eq(r.reason, "choice_pending", "a choice still waits for a pick")
  T.eq(#WowStub.printed, 3, "a refused press prints no line")
  P:Choose(1)
  P:Prev()
  T.ok(st().choice ~= nil, "Back reopens the choice")
  P:Choose(2)
  P:JumpTo(3)
  P:Skip()
  P:Restart()
  T.eq(st().index, 2, "restarted")
  local guard = 0
  while not st().finished and guard < 50 do
    guard = guard + 1
    if st().choice then P:Choose(1) else LMTYAS_SendNext() end
  end
  T.eq(st().finished, true, "reached the end")
  T.eq(P:Next().reason, "finished", "finished refuses")
  T.eq(sends, 0, "the sender is never called")
  T.eq(#WowStub.calls, calls, "a full pass makes no chat call")
  T.ok(same(saved(), before), "saved progress untouched during rehearsal")
  T.eq(P:PendingCount(), 0, "nothing waits for an echo")
  T.eq(P:StopRehearsal(), true, "stopped")
  T.eq(P:StopRehearsal(), false, "second stop refused")
  T.eq(st().index, 2, "live line back")
  T.ok(same(saved(), before), "saved progress untouched after rehearsal")
  -- and live really sends again
  P:Next()
  T.eq(sends, 1, "live press sends again")
  T.eq(#WowStub.calls, calls + 1, "live press reaches chat")
  ns.Sender.Send = realSend
end

-- ===== Works where chat is blocked =====
do
  P:Load(id)
  P:StartRehearsal()
  WowStub.state.lockdown, WowStub.state.restricted = true, true
  local r = P:Next()
  WowStub.state.lockdown, WowStub.state.restricted = false, false
  T.ok(r.ok, "rehearses while chat is blocked")
  T.eq(st().rowStatus[2], nil, "no failed mark")
  P:StopRehearsal()
end

-- ===== The live telling comes back exactly =====
do
  P:Load(id)
  P:JumpTo(5)
  P:Choose(1)
  P:SetOverride(7, "My own words.")
  WowStub.state.blockSends = true
  P:Next()
  WowStub.state.blockSends = false
  local s = st()
  T.eq(s.rowStatus[s.index], "failed", "live row failed")
  local want, before = deepCopy(s), saved()
  local wantPos = s.pos
  P:StartRehearsal()
  T.eq(st().index, 2, "rehearsal starts at line 1")
  T.eq(#st().picks, 0, "fresh picks")
  T.eq(P:GetOverride(7), nil, "fresh edits")
  P:SetOverride(2, "Practice words.")
  WowStub.printed = {}
  P:Next()
  T.eq(printed()[1], "[Rehearsal] You say: Practice words.", "edited text is rehearsed")
  P:JumpTo(5)
  P:Choose(2)
  P:JumpTo(99)
  P:Next()
  T.eq(st().finished, true, "rehearsed to the end")
  T.eq(P:IsMidStory(), true, "mid-story answers for the live telling")
  local pos, title = P:LivePosition()
  T.eq(pos, wantPos, "live position")
  T.eq(title, "Practice", "live title")
  T.eq(st().finished, true, "asking leaves the rehearsal alone")
  T.ok(same(saved(), before), "progress still untouched")
  P:StopRehearsal()
  T.ok(same(deepCopy(st()), want), "index, rows, picks, edits and marks are back")
  T.eq(P:GetOverride(2), nil, "the rehearsal edit is gone")
end

-- ===== Echo bookkeeping for a line sent just before =====
do
  local seq
  ns.Events:On("SEND_PENDING", function(p) seq = p.seq end)
  local function sendThenRehearse()
    P:Load(id)
    P:Next() -- live, line 2
    P:StartRehearsal()
    P:Next()
    WowStub.printed = {}
  end
  sendThenRehearse()
  local at = st().index
  P:EchoTimeout(seq)
  T.eq(st().index, at, "a live timeout does not move the rehearsal")
  T.eq(st().rowStatus[2], nil, "rehearsal rows unmarked")
  T.eq(P:IsRehearsing(), true, "still rehearsing")
  T.ok(printedHas("lmtyas: " .. C.errorsFull.no_echo), "the teller is told")
  T.eq(LMTYAS_CharDB.resume.index, 2, "saved live position rolled back")
  P:StopRehearsal()
  T.eq(st().index, 2, "live cursor is back on the line")
  T.eq(st().rowStatus[2], "failed", "live row marked")

  sendThenRehearse()
  T.eq(P:ConfirmEcho("say", "One."), true, "live echo confirms during rehearsal")
  P:EchoTimeout(seq)
  T.eq(#WowStub.printed, 0, "nothing to report")
  P:StopRehearsal()
  T.eq(st().index, 3, "live cursor stays past the line")
  T.eq(P:PendingCount(), 0, "live pending cleared")

  -- moved on before the timeout: unconfirmed instead
  P:Load(id)
  P:Next()
  P:Skip()
  P:StartRehearsal()
  WowStub.printed = {}
  P:EchoTimeout(seq)
  T.ok(printedHas(C.unconfirmedFull:format(1)), "unconfirmed line reported with its number")
  P:StopRehearsal()
  T.eq(st().rowStatus[2], "unconfirmed", "live row unconfirmed")

  -- an error inside must not leave the two tellings swapped
  sendThenRehearse()
  at = st().index
  local realNext, realHandler, seen = ns.Cursor.NextSendable, geterrorhandler, nil
  _G.geterrorhandler = function() return function(e) seen = e end end
  ns.Cursor.NextSendable = function() error("boom") end
  P:EchoTimeout(seq)
  ns.Cursor.NextSendable, _G.geterrorhandler = realNext, realHandler
  T.ok(tostring(seen):find("boom", 1, true) ~= nil, "error reported")
  T.eq(P:IsRehearsing(), true, "still rehearsing after an error")
  T.eq(st().index, at, "rehearsal cursor kept after an error")
  P:StopRehearsal()
end

-- ===== Hidden window =====
do
  P:Load(id)
  P:StartRehearsal()
  ns.UI:Hide()
  WowStub.printed = {}
  LMTYAS_SendNext()
  T.eq(#WowStub.printed, 1, "hidden: one line per press")
  T.eq(printed()[1], "[Rehearsal] You say: One.", "hidden: the line itself")
  LMTYAS_Skip()
  LMTYAS_Prev()
  LMTYAS_SendNext()
  LMTYAS_SendNext() -- animation, then the choice is listed
  LMTYAS_SendNext() -- refused
  LMTYAS_Choose(2)
  LMTYAS_SendNext()
  LMTYAS_SendNext()
  LMTYAS_SendNext() -- already finished
  for i, l in ipairs(printed()) do
    T.eq(l:find("[Rehearsal] ", 1, true), 1, "hidden line " .. i .. " is marked: " .. l)
  end
  T.ok(printedHas("[Rehearsal] " .. C.choiceHeader:format("Which?")), "choice listed")
  T.ok(printedHas("[Rehearsal] Finished. Nothing was sent."), "end announced")
  T.ok(not printedHas("sent line"), "never says a line was sent")
  local pops = #WowStub.popups
  P:JumpTo(3)
  LMTYAS_Restart()
  T.eq(#WowStub.popups, pops, "restart asks nothing in rehearsal")
  T.eq(st().index, 2, "restarted at once")
  P:StopRehearsal()
end

-- ===== Loading ends a rehearsal =====
do
  P:Load(id)
  P:Next()
  local liveIndex = st().index
  P:StartRehearsal()
  T.eq(P:Load("nope"), false, "unknown story refused")
  T.eq(P:IsRehearsing(), true, "a refused load keeps the rehearsal")
  P:Load(ns.DEFAULT_STORY_ID)
  T.eq(P:IsRehearsing(), false, "Load ends it")
  T.eq(LMTYAS_CharDB.positions[id].index, liveIndex, "the live place of the first story is kept")
  P:Load(id, { resume = true })
  T.eq(st().index, liveIndex, "and resumed")

  P:StartRehearsal()
  P:JumpTo(5)
  ns.Own.Save("Practice", SOURCE .. "\nReally.", id)
  T.eq(P:IsRehearsing(), false, "editing the story ends it")
  T.eq(st().index, liveIndex, "live place kept through the edit")

  P:StartRehearsal()
  ns.DB:Init()
  T.eq(P:IsRehearsing(), false, "a fresh login is live")

  P:Load(id)
  P:StartRehearsal()
  ns.Own.Delete(id)
  T.eq(P:IsRehearsing(), false, "deleting the story ends it")
  T.eq(st().storyId, ns.DEFAULT_STORY_ID, "starter loaded")
end

-- ===== The prompter says so in words =====
local UI = ns.UI
local function hover(f)
  WowStub.Enter(f)
  local text = table.concat(GameTooltip.lines, "\n")
  WowStub.Leave(f)
  return text
end
local function listTop()
  local _, _, _, _, y = UI.list:GetPoint(1)
  return y
end
do
  local _, two = ns.Own.Save("Two lines", "First.\nSecond.")
  UI:Show()
  P:Load(two)
  P:Next()
  local top = listTop()
  local function look(label, banner, send, toggle, ember)
    T.eq(UI.rehearsalBanner:IsShown(), banner, label .. ": banner")
    T.eq(UI.sendButton:GetText(), send, label .. ": Send label")
    T.eq(WowStub.OpenMenu(UI.menuButton)[1].text, toggle, label .. ": menu label")
    T.eq(UI.endButton:GetText(), "End rehearsal", label .. ": the banner has the way back")
    T.eq(UI.sendButton.lmtyasEmber, ember, label .. ": ember")
    T.eq(listTop(), banner and top - 28 or top, label .. ": list position")
  end
  look("live", false, C.sendLabel, "Rehearse", true)
  WowStub.PickMenu(UI.menuButton, "Rehearse")
  look("rehearsing", true, "Rehearse line", "End rehearsal", false)
  T.eq(UI.bannerTitle:GetText(), "Rehearsal", "banner title")
  T.eq(UI.bannerText:GetText(), "Only you see these lines.", "banner text")
  T.eq(UI.statusText:GetText(), "Rehearsal at line 1. Nothing is sent.", "start status")
  T.ok(hover(UI.sendButton):find("Nothing is sent", 1, true) ~= nil, "Send tooltip")
  T.ok(table.concat(WowStub.OpenMenu(UI.menuButton)[2].tip(), " "):find("Asks first", 1, true) == nil, "Restart tooltip promises no question")

  local calls = #WowStub.calls
  WowStub.Click(UI.sendButton)
  T.eq(UI.statusText:GetText(), "Rehearsed line 1. Nothing was sent.", "line status")
  -- closing and opening the window changes nothing
  UI:Hide()
  UI:Show()
  look("shown again", true, "Rehearse line", "End rehearsal", false)
  WowStub.Click(UI.sendButton)
  look("finished", true, "Rehearsal done", "End rehearsal", false)
  T.eq(UI.sendButton:IsEnabled(), false, "Send disabled at the end")
  T.eq(UI.statusText:GetText(), "Rehearsal finished. Nothing was sent.", "end status")
  WowStub.PickMenu(UI.menuButton, "Restart")
  T.eq(UI.statusText:GetText(), "Rehearsal at line 1. Nothing is sent.", "restart status")
  P:JumpTo(2)
  WowStub.Click(UI.skipButton)
  T.eq(UI.statusText:GetText(), "Rehearsal finished. Nothing was sent.", "skip to the end status")
  WowStub.Click(UI.endButton)
  look("ended", false, C.sendLabel, "Rehearse", true)
  T.eq(UI.statusText:GetText(), "Rehearsal ended. Live at line 2.", "ended status")
  T.eq(#WowStub.calls, calls, "none of it was sent")

  -- live story already finished
  P:Next()
  WowStub.PickMenu(UI.menuButton, "Rehearse")
  WowStub.PickMenu(UI.menuButton, "End rehearsal")
  T.eq(UI.statusText:GetText(), "Rehearsal ended. The story is finished.", "ended on a finished story")
  T.eq(UI.sendButton:GetText(), C.nextStoryLabel, "live finished label back")

  -- an edit kept in rehearsal
  P:Load(two)
  WowStub.PickMenu(UI.menuButton, "Rehearse")
  UI:BeginEdit(1)
  UI.editBox:SetText("Practice only.")
  UI.editBox._scripts.OnEnterPressed()
  T.eq(UI.statusText:GetText(), "Edit kept for this rehearsal.", "edit status")
  WowStub.Click(UI.endButton)
  T.eq(P:GetOverride(1), nil, "edit gone after rehearsal")

  -- a truncated status shows itself on hover
  UI:SetStatus("A long status", "neutral")
  rawset(UI.statusText, "IsTruncated", function() return true end)
  T.eq(hover(UI.statusHit), "A long status", "truncated status on hover")
  rawset(UI.statusText, "IsTruncated", nil)

  for _, k in ipairs({ "rehearsalStart", "rehearsedLine", "rehearsalFinished", "rehearsalEnded",
    "rehearsalEndedDone", "editKeptRehearsal" }) do
    T.ok(#(C[k]:gsub("%%d", "999")) <= 52, k .. " fits the status line")
  end
  ns.Own.Delete(two)
end

-- ===== Library during a rehearsal =====
do
  local Lib = ns.LibraryUI
  local _, a = ns.Own.Save("Told live", "a1\na2\na3\na4")
  local _, b = ns.Own.Save("Another", "b1\nb2")
  P:Load(a)
  P:Next()
  P:Next()
  P:StartRehearsal()
  Lib:Open()
  Lib:Tell(b)
  local args = WowStub.popupArgs[#WowStub.popupArgs]
  T.eq(args.name, "LMTYAS_SWITCH", "leaving a live telling asks first")
  T.eq(args.text_arg1, C.switchConfirm:format(3, "Told live"), "the question names the live line")
  T.eq(P:IsRehearsing(), true, "still rehearsing until answered")
  StaticPopupDialogs["LMTYAS_SWITCH"].OnAccept({}, args.data)
  T.eq(P:IsRehearsing(), false, "switching ends the rehearsal")
  T.eq(st().storyId, b, "other story loaded")

  P:Load(a, { resume = true })
  T.eq(st().pos, 3, "live place was saved")
  P:StartRehearsal()
  Lib:Open()
  Lib:Select(a)
  T.eq(Lib.tellButton:GetText(), "Continue", "the rehearsal can go on")
  T.ok(hover(Lib.tellButton):find(C.tipContinueRehearsal, 1, true) ~= nil, "and the tooltip says it is private")
  Lib:Tell(a)
  T.eq(P:IsRehearsing(), true, "Continue never turns a rehearsal public")
  T.eq(st().pos, 1, "on the rehearsed line")
  T.ok(UI:IsShown() and not Lib.frame:IsShown(), "prompter in front")
  while not st().finished do P:Skip() end
  Lib:Open()
  Lib:Tell(a)
  T.eq(P:IsRehearsing(), false, "Tell on a finished rehearsal goes live")
  T.eq(st().pos, 3, "on the live line")
  T.ok(UI:IsShown() and not Lib.frame:IsShown(), "prompter in front")

  -- opts.rehearse (used by the welcome window)
  Lib:Tell(a, { rehearse = true })
  T.eq(P:IsRehearsing(), true, "same story: rehearsal started")
  Lib:Tell(b, { rehearse = true })
  args = WowStub.popupArgs[#WowStub.popupArgs]
  StaticPopupDialogs["LMTYAS_SWITCH"].OnAccept({}, args.data)
  T.eq(st().storyId, b, "switched")
  T.eq(P:IsRehearsing(), true, "rehearsal started after the switch")
  P:StopRehearsal()
  ns.Own.Delete(a)
  ns.Own.Delete(b)
end

-- ===== No story =====
do
  local def = ns.DEFAULT_STORY_ID
  P:StartRehearsal()
  ns.DEFAULT_STORY_ID = "b:none"
  LMTYAS_CharDB.resume = nil
  P:Resume()
  T.eq(st().storyId, nil, "no story loaded")
  T.eq(P:StartRehearsal(), false, "cannot rehearse nothing")
  T.eq(LMTYAS_ToggleRehearsal(), false, "toggle refused")
  T.eq(P:IsRehearsing(), false, "still live")
  T.eq(WowStub.OpenMenu(UI.menuButton)[1].enabled, false, "toggle disabled")
  T.eq(UI.rehearsalBanner:IsShown(), false, "no banner")
  T.eq(UI.sendButton.lmtyasEmber, true, "ember as in live")
  T.ok(table.concat(WowStub.OpenMenu(UI.menuButton)[1].tip(), " "):find(C.tipRestartNoStory, 1, true) ~= nil, "toggle says why")
  ns.DEFAULT_STORY_ID = def
  P:Resume()
  T.eq(st().storyId, def, "story back")
  T.eq(WowStub.OpenMenu(UI.menuButton)[1].enabled, true, "toggle enabled again")
end

return T.failures()
