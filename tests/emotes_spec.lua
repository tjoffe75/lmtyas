local _, ns = ...

-- Telling without the emotes: which lines are passed over, and that no emote gets out while they are off.
LMTYAS_DB = { schema = 1, ui = { sendEmotes = "maybe" } }
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, C = ns.Player, ns.UI, ns.Copy
T.eq(ns.DB.ui.sendEmotes, true, "a damaged setting counts as on")

local _, id = ns.Own.Save("Quiet", "/e coughs.\nOne.\n# slowly\n/e waves.\n/bow\nTwo.\n/e leaves.")
local _, other = ns.Own.Save("Other", "Here.\nThere.")
local function kindNow() return P:State().line and P:State().line.kind end
local function press()
  local before = #WowStub.calls
  LMTYAS_SendNext()
  return #WowStub.calls - before
end
local function toggle() WowStub.Click(UI.emotesButton) end

UI:Show()
P:Load(id)
T.eq(kindNow(), "emote", "on: the story starts with its emote")
T.eq(UI.emotesButton:GetText(), C.emotesOn, "the button says so")

-- Off, by the button
local calls = #WowStub.calls
toggle()
T.eq(#WowStub.calls, calls, "the button sends nothing")
T.eq(LMTYAS_DB.ui.sendEmotes, false, "and is remembered")
T.eq(UI.emotesButton:GetText(), C.emotesOff, "off")
T.eq(P:State().line.text, "One.", "the cursor leaves the emote")
T.eq(UI.statusText:GetText(), C.emotesNowOff:format(2), "a line keeps its number")
T.eq(P:RowPhase(1), "leftout", "an emote that was passed")
T.eq(P:RowPhase(4), "leftout", "and one that is to come")
T.eq(P:Prev().reason, "at_start", "Back does not go to an emote")

T.eq(press(), 1, "one press, one line")
WowStub.Echo("say", "One.")
T.eq(P:State().line.text, "Two.", "past the emote and the animation")
T.eq(P:RowPhase(3), "lead", "a note before the emotes still belongs to the next line")
P:JumpTo(4)
T.eq(P:State().line.text, "Two.", "a click on an emote leads to the next line")
T.eq(press(), 1, "the last spoken line")
WowStub.Echo("say", "Two.")
T.eq(P:State().finished, true, "ends the story, with an emote left")
T.eq(P:State().pos, 6, "all counted")
for i = calls + 1, #WowStub.calls do
  T.ok(WowStub.calls[i].chatType ~= "EMOTE", "no emote was sent")
end

-- A line that waits for its echo must not pull the cursor back to an emote
toggle()
P:Restart()
T.eq(press(), 1, "the emote is sent")
toggle()
WowStub.RunTimers()
T.eq(P:State().line.text, "One.", "the cursor stays on the spoken line")
T.eq(P:RowStatus(1), "unconfirmed", "the emote is marked")

-- A place saved on an emote
toggle()
P:Restart()
P:Skip()
P:Skip()
T.eq(kindNow(), "emote", "left on an emote")
P:Load(other)
toggle()
P:Load(id, { resume = true })
T.eq(P:State().line.text, "Two.", "goes on at the next spoken line, and does not start over")

-- Turned off in a rehearsal: the live telling must not stand on an emote afterwards
toggle()
P:Restart()
P:StartRehearsal()
toggle()
T.eq(P:State().line.text, "One.", "the rehearsal moves on")
P:StopRehearsal()
T.eq(P:State().line.text, "One.", "and so does the telling")

-- The settings page and the button are the same setting
WowStub.Click(ns.SettingsUI.controls.emotes[true])
T.eq(P:SendsEmotes(), true, "on by the settings page")
T.eq(UI.emotesButton:GetText(), C.emotesOn, "the button follows")

return T.failures()
