local _, ns = ...

-- A yelled line, and a line told by race, from the text the teller wrote to the chat.
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
WowStub.Fire("PLAYER_LOGIN")

local P, Own = ns.Player, ns.Own
local SOURCE = "Hold!\n[Dwarf] Hold, lads!\n/yell To arms!\n[Dwarf] For Khaz Modan!\n/cheer\nRest now."
local ok, id = Own.Save("The Line", SOURCE)
T.eq(ok, true, "saved")

ns.Voice.SetTellAs("Dwarf")
P:Load(id)
local rows = P:State().rows
T.eq(#rows, 4, "a line for one race takes no row of its own")
T.eq(rows[1].text .. " " .. rows[2].text, "Hold, lads! For Khaz Modan!", "told by a dwarf")

local function send()
  WowStub.calls = {}
  P:Next()
  T.eq(#WowStub.calls, 1, "one press, one message")
  return WowStub.calls[1]
end
send()
WowStub.Fire("CHAT_MSG_SAY", "Hold, lads!", UnitName("player"), nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, UnitGUID("player"))
T.eq(P.PendingCount(), 0, "said and heard")
local yell = WowStub.InitRows(ns.UI.list)[2].Text._color
T.eq(ns.UI.sendButton:GetText(), ns.Copy.yellLabel, "the button says that the line is a yell")
T.eq(yell.g, ns.Style.BADGE_COLORS.yell.g, "and the line is red")
local call = send()
T.eq(ns.UI.sendButton:GetText(), ns.Copy.sendLabel, "and is itself again after it")
T.eq(call.fn, "SendChatMessage", "yelled")
T.eq(call.args and call.args[2] or call[2], "YELL", "as a yell")
T.eq(P.PendingCount(), 1, "waits for its echo")
WowStub.Fire("CHAT_MSG_SAY", "For Khaz Modan!", UnitName("player"), nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, UnitGUID("player"))
T.eq(P.PendingCount(), 1, "a /say with the same words is another line")
WowStub.Fire("CHAT_MSG_YELL", "For Khaz Modan!", UnitName("player"), nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, UnitGUID("player"))
T.eq(P.PendingCount(), 0, "heard")
call = send()
T.eq(call.fn, "PerformEmote", "a new animation")
T.eq(call.args and call.args[1] or call[1], "CHEER", "with its token")

-- A yell can be changed before it is sent, like the other lines
P:JumpTo(2)
T.eq((P:SetOverride(2, "For Ironforge!")), true, "edited")

ns.Voice.SetTellAs("neutral")
P:Load(id)
T.eq(P:State().rows[2].text, "To arms!", "the line above for everyone else")

-- Rehearsal says how it would be told
WowStub.prints = {}
P.StartRehearsal()
WowStub.calls = {}
P:Next()
P:Next()
T.eq(#WowStub.calls, 0, "nothing is sent")
P.StopRehearsal()

-- Shared and read back
local text = ns.Share.Text(Own.Get(id))
T.ok(ns.Share.Read(text)[1].source:find("[Dwarf] For Khaz Modan!", 1, true) ~= nil, "goes with the story when it is shared")
T.ok(ns.Parse.Serialize(ns.Library[id]):find("/yell To arms!", 1, true) ~= nil, "yell as text")
T.eq(#ns.Parse.Run(ns.Parse.Serialize(ns.Library[id])).errors, 0, "that can be read")

T.eq(#WowStub.errors, 0, "no Lua errors")
return T.failures()
