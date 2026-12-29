local _, ns = ...

-- Replies from the audience in the prompter (04.6 plan 01).
LMTYAS_DB = { schema = 1, ui = { showReplies = "yes" } }
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, A, R = ns.Player, ns.UI, ns.Audience, ns.Replies
local ANNA = "Player-1111-AAAAAAAA"
WowStub.now = 1000

local function hear(event, text, name, guid, lineID)
  WowStub.Fire("CHAT_MSG_" .. event, text, name or "Anna", "", "", "", "", 0, 0, "", 0, lineID or 7, guid or ANNA)
end
local function list()
  local out = {}
  for i, r in ipairs(A.List()) do out[i] = r.text end
  return table.concat(out, "|")
end
local function forget() A.SetActive(false) R.Activate() end
-- What is on screen, top to bottom.
local function strip()
  local out = {}
  if not R.frame:IsShown() then return out end
  for i = #R.rows, 1, -1 do
    if R.rows[i]:IsShown() then out[#out + 1] = R.rows[i].plain end
  end
  return out
end
local function shown() return table.concat(strip(), "|") end

T.eq(ns.DB.ui.showReplies, true, "a damaged setting counts as on")

-- ===== Listening =====
UI:Hide()
hear("SAY", "too early")
T.eq(list(), "", "nothing is collected while the prompter is hidden")
UI:Show()
UI.frame:SetSize(420, 380)

hear("SAY", "A fine tale!")
T.eq(shown(), "Anna: A fine tale!", "say")
hear("EMOTE", "leans closer.")
hear("TEXT_EMOTE", "Anna-Otherrealm cheers.", "Anna-Otherrealm")
T.eq(shown(), "Anna: A fine tale!|Anna leans closer.|Anna cheers.", "oldest at the top, name once, no realm")
hear("SAY", "Four", "Bo-Otherrealm")
T.eq(shown(), "Anna leans closer.|Anna cheers.|Bo: Four", "the newest three")

-- own lines
forget()
for _, e in ipairs({ "SAY", "EMOTE", "TEXT_EMOTE" }) do
  hear(e, "mine", "Tjoff", UnitGUID())
  hear(e, "mine", "Tjoff", "")
  hear(e, "mine", "Tjoff-Realm", "")
end
T.eq(list(), "", "the teller's own lines never show")

-- secret values: any use but passing them on raises an error
do
  local secret = newproxy(true)
  local mt = getmetatable(secret)
  local function boom() error("secret value was used") end
  for _, k in ipairs({ "__index", "__len", "__eq", "__lt", "__le", "__concat", "__tostring", "__call" }) do mt[k] = boom end
  local real = issecretvalue
  issecretvalue = function(v) return rawequal(v, secret) end
  local errs = #WowStub.errors
  for _, e in ipairs({ "SAY", "EMOTE", "TEXT_EMOTE" }) do
    hear(e, secret)
    hear(e, "x", secret)
    hear(e, "x", "Anna", secret)
    hear(e, secret, secret, secret)
  end
  T.eq(#WowStub.errors, errs, "hidden values raise no error")
  T.eq(list(), "", "and show nothing")
  issecretvalue = real
end

-- censored until the player asks for it
C_ChatInfo.IsChatLineCensored = function(id) return id == 99 end
hear("SAY", "rude", nil, nil, 99)
hear("SAY", "kind", nil, nil, 98)
T.eq(list(), "kind", "a censored line stays hidden")
C_ChatInfo.IsChatLineCensored = nil

-- plain text
local plain = ns.Util.PlainChat
T.eq(plain("look |cff1eff00|Hitem:123:0:0|h[Fine Sword]|h|r here"), "look [Fine Sword] here", "item link")
T.eq(plain("|cnGREEN_FONT_COLOR:hi|r |TInterface\\x:16|t|A:star:1:1|a|Kq1|kthere"), "hi there", "colour, texture, atlas, token")
T.eq(plain("a||b|c12|\1\127"), "abc12", "no escape is left")
T.eq(plain("one|ntwo"), "one two", "line break")
forget()
hear("SAY", "|cffff0000|r")
T.eq(list(), "", "a line that is empty when plain is not shown")

-- the teller's name
local function named(event, text, me)
  WowStub.state.playerName = me or "Tjoff"
  forget()
  hear(event, text)
  local r = A.List()[1]
  WowStub.state.playerName = "Tjoff"
  return r and r.named
end
T.eq(named("SAY", "Well told, tjoff!"), true, "name in any case")
T.eq(named("SAY", "Tjoffsson, hello"), false, "part of a longer name")
T.eq(named("SAY", "Tjoff\195\165 is here"), false, "followed by a letter such as \195\165")
T.eq(named("SAY", "XTjoff Tjoff"), true, "a later whole word counts")
T.eq(named("SAY", "Hail \195\133ke!", "\195\133ke"), true, "name with a letter outside a-z")
T.eq(named("SAY", "did you see"), false, "you in speech is anyone")
T.eq(named("EMOTE", "looks at you"), false, "you in a typed emote is anyone")
T.eq(named("TEXT_EMOTE", "Anna waves at you."), true, "you in a ready-made emote is the teller")
T.eq(named("TEXT_EMOTE", "Anna waves at Young Bo."), false, "you as part of a word")

-- Forever names: "First Surname"
do
  local own = ns.Util.IsOwnLine
  T.eq(ns.Util.PlayerFullName(), "Tjoff", "no surname")
  T.eq(own("Tjoff Stone", ""), false, "another player with the same first name")
  WowStub.state.surname = "Stone"
  T.eq(ns.Util.PlayerFullName(), "Tjoff Stone", "both names")
  for _, n in ipairs({ "Tjoff", "Tjoff Stone", "Tjoff-Stone", "Tjoff Stone-Realm" }) do T.eq(own(n, ""), true, "own: " .. n) end
  for _, n in ipairs({ "Tjoff Stonesson", "Tjoff Berg", "Tjoff-Berg", "Tjoffa Stone", "Anna Stone" }) do T.eq(own(n, ""), false, "not own: " .. n) end
  T.eq(own("Tjoff Stone", ANNA), false, "the id decides when there is one")
  T.eq(named("SAY", "Well told, Stone!"), true, "surname")
  T.eq(named("SAY", "a stone fell"), false, "a common word is not the surname")
  T.eq(named("SAY", "Stonework"), false, "part of a word")
  T.eq(named("SAY", "tjoff!"), true, "the first name still counts")
  forget()
  hear("SAY", "Hello", "Anna Berg")
  hear("EMOTE", "nods.", "Anna Berg")
  hear("TEXT_EMOTE", "Anna Berg waves.", "Anna Berg")
  T.eq(shown(), "Anna Berg: Hello|Anna Berg nods.|Anna Berg waves.", "others with both names, once")
  -- an emote in the prompter reads as chat will show it
  local _, id = ns.Own.Save("Names", "*leans closer*")
  P:Load(id)
  T.eq(WowStub.InitRows(UI.list)[1].Text:GetText():find("Tjoff Stone leans closer", 1, true) ~= nil, true, "preview with both names")
  ns.Own.Delete(id)
  P:Load(ns.DEFAULT_STORY_ID)
  WowStub.state.surname = ""
  T.eq(ns.Util.PlayerFullName(), "Tjoff", "an empty surname is none")
  WowStub.state.surname = nil
end

hear("SAY", "Bravo Tjoff")
T.eq(R.rows[1].Mark:IsShown(), true, "gold mark")
T.eq(R.rows[1].Text._color.g, NORMAL_FONT_COLOR.g, "gold text")
hear("SAY", "Plain")
T.eq(R.rows[1].Mark:IsShown(), false, "no mark on the next one")
T.eq(R.rows[1].Text:GetText(), "|cffb3a792Anna:|r Plain", "name muted")
hear("EMOTE", "nods")
T.eq(R.rows[1].Text._color.b, ORANGE_FONT_COLOR.b, "emotes in the emote colour")

-- ===== Going away =====
forget()
WowStub.RunTimers()
WowStub.pendingTimers, WowStub.timerDelays = {}, {}
hear("SAY", "one")
WowStub.now = 1010
hear("SAY", "two")
T.eq(#WowStub.pendingTimers, 1, "one timer for the oldest")
T.eq(WowStub.timerDelays[1], 30, "after 30 seconds")
WowStub.now = 1030
WowStub.RunTimers()
T.eq(shown(), "Anna: two", "the oldest goes")
T.eq(WowStub.timerDelays[1], 10, "then the next one's turn")
WowStub.now = 1040
WowStub.RunTimers()
T.eq(R.frame:IsShown(), false, "empty: the strip is gone")
T.eq(#WowStub.pendingTimers, 0, "and no timer runs")
hear("SAY", "bye")
UI:Hide()
UI:Show()
T.eq(shown(), "", "hiding the prompter forgets")

-- ===== Room =====
local function bottom() local _, _, _, _, y = UI.list:GetPoint(2) return y - UI.LIST_BOTTOM end
local function size(w, h)
  UI.frame:SetSize(w, h)
  for _, f in ipairs(UI.frame._hooks.OnSizeChanged) do f(UI.frame) end
end
local function fill() for i = 1, 3 do hear("SAY", "r" .. i) end end
forget()
P:Load(ns.DEFAULT_STORY_ID)
fill()
T.eq(#strip(), 3, "380 high: three")
T.eq(bottom(), 48, "the list gives the height")
size(360, 240)
T.eq(#strip(), 3, "the lowest window: still three")
size(360, 190)
T.eq(shown(), "Anna: r3", "too little room: the newest one")
T.ok(UI:ListRoom() - bottom() >= 60, "the list keeps 60")
P:StartRehearsal()
T.eq(#strip(), 0, "and none in rehearsal")
T.eq(bottom(), 0, "nothing taken")
size(360, 380)
T.eq(#strip(), 3, "rehearsal with room: shown (D-11)")
P:StopRehearsal()
size(420, 380)

-- the same number of lines: no layout
local full = UI.list._full
hear("SAY", "another")
T.eq(UI.list._full, full, "a new reply alone lays nothing out")
T.eq(strip()[3], "Anna: another", "but shows")

-- the current row
forget()
P:JumpTo(5)
UI.list._scrollTo = nil
hear("SAY", "x")
T.eq(UI.list._scrollTo.index, 5, "the current row is brought into view")
T.eq(UI.list._scrollTo.align, ScrollBoxConstants.AlignNearest, "with the shortest move")
UI.list._inView, UI.list._scrollTo = false, nil
hear("SAY", "y")
T.eq(UI.list._scrollTo, nil, "a teller who has scrolled away stays there")
UI.list._inView = nil

-- editing
forget()
hear("SAY", "before")
UI:BeginEdit(5)
local h = bottom()
hear("SAY", "during")
T.eq(bottom(), h, "the height waits for the edit")
T.eq(shown(), "Anna: during", "the newest shows in the room there is")
UI:EndEdit()
T.eq(shown(), "Anna: before|Anna: during", "then both")
UI:BeginEdit(5)
WowStub.now = WowStub.now + 60
WowStub.RunTimers()
T.eq(bottom(), 33, "expired during an edit: still the same height")
UI:EndEdit()
T.eq(bottom(), 0, "then given back")

-- tooltip only when cut off
hear("SAY", "a long one")
R.rows[1].Text.IsTruncated = function() return true end
WowStub.Enter(R.rows[1])
T.eq(GameTooltip.lines[1], "Anna: a long one", "cut off: all of it in the tooltip")
R.rows[1].Text.IsTruncated = function() return false end
GameTooltip:SetOwner(UI.frame)
WowStub.Enter(R.rows[1])
T.eq(#GameTooltip.lines, 0, "not cut off: no tooltip")
T.eq(R.rows[1]:GetScript("OnClick"), nil, "a click does nothing")

-- ===== Setting =====
local setting
for _, s in ipairs(WowStub.settings.addons) do if s.variable == "LMTYAS_REPLIES" then setting = s end end
T.eq(setting.default, true, "on from the start")
T.eq(setting.name, "Show replies from nearby players", "label")
setting:SetValue(false)
T.eq(R.frame:IsShown(), false, "off: gone at once")
hear("SAY", "unheard")
T.eq(list(), "", "off: nothing is collected")
UI:Hide()
UI:Show()
hear("SAY", "unheard")
T.eq(list(), "", "also after opening again")
setting:SetValue(true)
hear("SAY", "heard")
T.eq(shown(), "Anna: heard", "on again")

-- nothing of it in saved data, and nothing sent
local function holds(t, needle, seen)
  seen = seen or {}
  if type(t) == "string" then return t:find(needle, 1, true) ~= nil end
  if type(t) ~= "table" or seen[t] then return false end
  seen[t] = true
  for k, v in pairs(t) do if holds(k, needle, seen) or holds(v, needle, seen) then return true end end
  return false
end
T.ok(not holds(LMTYAS_DB, "heard") and not holds(LMTYAS_CharDB, "heard"), "never saved")
T.eq(#WowStub.calls, 0, "nothing was sent")
T.eq(#WowStub.errors, 0, "no errors")

return T.failures()
