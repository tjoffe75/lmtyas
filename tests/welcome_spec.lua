local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local W, P, C, UI = ns.Welcome, ns.Player, ns.Copy, ns.UI
local frame = LMTYASWelcomeFrame
local function shown() return frame:IsShown() end
local function world() WowStub.Fire("PLAYER_ENTERING_WORLD", true, false) end
local function lastPopup() return WowStub.popupArgs[#WowStub.popupArgs] end

-- ===== First login =====
do
  T.eq(W.frame, frame, "frame name")
  T.eq(shown(), false, "hidden at load")
  WowStub.printed = {}
  WowStub.Fire("PLAYER_LOGIN")
  T.eq(shown(), false, "nothing at PLAYER_LOGIN")
  T.eq(LMTYAS_DB.seenWelcome, false, "not seen yet")
  world()
  T.eq(shown(), true, "shown on the first world entry")
  T.eq(LMTYAS_DB.seenWelcome, true, "counts as seen")
  T.eq(#WowStub.printed, 0, "no chat line")
  WowStub.Click(frame.CloseButton)
  frame:Hide() -- the template's own close script is not part of the stub
  T.eq(UI:IsShown(), false, "closing opens nothing else")
  world()
  T.eq(shown(), false, "not shown again")

  -- a later login
  ns.DB:Init()
  world()
  T.eq(shown(), false, "not shown on the next login")

  -- newer saved data
  local keep = LMTYAS_DB
  LMTYAS_DB = { schema = 99 }
  ns.DB:Init()
  world()
  T.eq(shown(), false, "newer schema: not shown")
  T.eq(LMTYAS_DB.seenWelcome, nil, "newer schema: not written")
  LMTYAS_DB = keep
  ns.DB:Init()

  local special = false
  for _, n in ipairs(UISpecialFrames) do special = special or n == "LMTYASWelcomeFrame" end
  T.ok(special, "Escape closes it")
  T.eq(frame:GetFrameStrata(), "HIGH", "strata")
end

-- ===== Contents =====
do
  SlashCmdList["LMTYAS"]("welcome")
  T.eq(shown(), true, "/lmtyas welcome shows it although it was seen")
  T.eq(W.lead:GetText(), "Gather round the fire.", "lead")
  T.ok(W.body:GetText():find("Nothing is sent until you press.", 1, true) ~= nil, "body")
  T.eq(W.starterButton:GetText(), "Try the starter story", "first choice")
  T.eq(W.chooseButton:GetText(), "Choose a story", "second choice")
  T.eq(W.keyButton:GetText(), "Set a key", "third choice")
  T.eq(W.starterButton.lmtyasKind, "primary", "the starter is the main choice")
  T.eq(W.chooseButton.lmtyasKind, "normal", "second is normal")
  T.eq(W.keyButton.lmtyasKind, "normal", "third is normal")
  T.eq(W.starterCaption:GetText(), "Opens in rehearsal. Only you see the lines.", "starter caption")
  T.ok(W.footer:GetText():find("/lmtyas welcome", 1, true) ~= nil, "footer tells how to return")
  for _, b in ipairs({ W.starterButton, W.chooseButton, W.keyButton }) do
    T.eq(b:GetWidth(), 328, "button width")
    T.eq(b:GetHeight(), 28, "button height")
  end
  -- 44 top, lead 14 + 8, body 14, three blocks of 16 + 28 + 4 + 14, footer 16 + 14, bottom 16
  T.eq(frame:GetHeight(), 312, "height follows the texts")
  local listed = false
  for _, l in ipairs(C.help) do listed = listed or l == "/lmtyas welcome opens the welcome window." end
  T.ok(listed, "listed in help")
end

-- ===== The key caption is live =====
do
  T.eq(W.keyCaption:GetText(), "No key set. The Send button works too.", "no key")
  WowStub.bindings["LMTYAS_SEND_NEXT"] = "F"
  WowStub.Fire("UPDATE_BINDINGS")
  T.eq(W.keyCaption:GetText(), "Your Send key is F.", "key shows at once")
  WowStub.bindings["LMTYAS_SEND_NEXT"] = nil
  WowStub.Fire("UPDATE_BINDINGS")
  T.eq(W.keyCaption:GetText(), "No key set. The Send button works too.", "unbound again")
end

-- ===== Set a key =====
do
  local S = WowStub.settings
  S.opened, WowStub.printed = {}, {}
  WowStub.Click(W.keyButton)
  T.eq(S.opened[1], Settings.KEYBINDINGS_CATEGORY_ID, "Key Bindings opens")
  T.eq(shown(), true, "window stays")
  S.opened, WowStub.printed = {}, {}
  WowStub.state.inCombat = true
  WowStub.Click(W.keyButton)
  WowStub.state.inCombat = false
  T.eq(#S.opened, 0, "not in combat")
  T.eq(WowStub.printed[1], "lmtyas: " .. C.keysCombat, "says why")
  T.eq(shown(), true, "window stays in combat too")
end

-- ===== Choose a story =====
do
  WowStub.Click(W.chooseButton)
  T.eq(shown(), false, "window closes")
  T.eq(ns.LibraryUI.frame:IsShown(), true, "Library opens")
  ns.LibraryUI.frame:Hide()
end

-- ===== Try the starter story: the first press is never public =====
do
  local calls = #WowStub.calls
  UI:Hide()
  W:Show()
  WowStub.Click(W.starterButton)
  T.eq(shown(), false, "window closes")
  T.eq(P:State().storyId, ns.DEFAULT_STORY_ID, "starter loaded")
  T.eq(P.IsRehearsing(), true, "in rehearsal")
  T.eq(P:State().pos, 1, "at line 1")
  T.eq(UI:IsShown(), true, "prompter shown")
  WowStub.printed = {}
  WowStub.Click(UI.sendButton)
  T.eq(#WowStub.calls, calls, "the first press sends nothing")
  T.ok((WowStub.printed[1] or ""):find("[Rehearsal]", 1, true) ~= nil, "it is shown to the player")
  P.StopRehearsal()

  -- while telling another story: ask first
  local _, id = ns.Own.Save("In progress", "One.\nTwo.\nThree.")
  P:Load(id)
  P:Next()
  calls = #WowStub.calls
  local pops = #WowStub.popupArgs
  W:Show()
  WowStub.Click(W.starterButton)
  T.eq(#WowStub.popupArgs, pops + 1, "asks before leaving the story")
  T.eq(lastPopup().name, "LMTYAS_SWITCH", "with the usual question")
  T.eq(P:State().storyId, id, "nothing changes until answered")
  T.eq(P:State().pos, 2, "line kept")
  T.eq(P.IsRehearsing(), false, "still live")
  StaticPopupDialogs["LMTYAS_SWITCH"].OnAccept({}, lastPopup().data)
  T.eq(P:State().storyId, ns.DEFAULT_STORY_ID, "accepted: starter loaded")
  T.eq(P.IsRehearsing(), true, "accepted: in rehearsal")
  T.eq(LMTYAS_CharDB.positions[id].index, 2, "the other story keeps its place")
  P.StopRehearsal()
  T.eq(#WowStub.calls, calls, "nothing sent")
  ns.Own.Delete(id)
end

-- ===== Starter missing =====
do
  local starter = ns.Library[ns.DEFAULT_STORY_ID]
  ns.Library[ns.DEFAULT_STORY_ID] = nil
  W:Show()
  T.eq(W.starterButton:IsEnabled(), false, "starter button disabled")
  WowStub.Enter(W.starterButton)
  T.eq(GameTooltip.lines[#GameTooltip.lines], C.tipWelcomeNoStarter, "tooltip says why")
  WowStub.Leave(W.starterButton)
  ns.Library[ns.DEFAULT_STORY_ID] = starter
  W:Show()
  T.eq(W.starterButton:IsEnabled(), true, "enabled again")
  frame:Hide()
end

return T.failures()
