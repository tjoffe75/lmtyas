-- mode: dev
local addonName, ns = ...
WowStub.timersForbidden = false

local PLAYER_GUID = "Player-0000-00000000"

-- Core unregisters ADDON_LOADED after the first load; re-arm it for repeat loads.
local function reload()
  for _, f in ipairs(WowStub.frames) do
    if f._events.PLAYER_ENTERING_WORLD then f._events.ADDON_LOADED = true end
  end
  WowStub.Fire("ADDON_LOADED", addonName)
end

local function reset()
  WowStub.calls = {}
  WowStub.printed = {}
end

local function chat(event, text, guid, sender)
  WowStub.Fire(event, text, sender or "Tjoff-Realm", "", "", "", "", 0, 0, "", 0, 1, guid)
end

-- 1. cold start with no SavedVariables, and nothing runs on its own
LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", addonName)
WowStub.Fire("PLAYER_ENTERING_WORLD")
WowStub.RunTimers()
T.eq(#WowStub.calls, 0, "no case runs at load / PEW / timers")
local cold = LMTYAS_DB.probe.cold
T.eq(cold.reads[1].at, "ADDON_LOADED", "first read tagged")
T.eq(cold.reads[1].firstRead.present, false, "no SV on first ever load")
T.eq(cold.reads[1].firstRead.count, nil, "no count on first load")
T.eq(cold.count, 1, "counter 1 after first load")
T.eq(cold.reads[#cold.reads].at, "PEW+2s", "PEW read recorded")
T.eq(cold.reads[#cold.reads].count, 1, "PEW read sees counter")

-- 2. Q1: one SAY, one record after the window closes
reset()
T.eq(type(ns.Probe), "table", "probe exists in dev")
ns.Probe:Run("Q1", "button")
T.eq(#WowStub.calls, 1, "Q1 makes one call")
T.eq(WowStub.calls[1].fn, "SendChatMessage", "Q1 sends chat")
T.eq(WowStub.calls[1].args[1], "lmtyas probe Q1", "Q1 text")
T.eq(WowStub.calls[1].args[2], "SAY", "Q1 type")
T.eq(ns.Probe.windowOpen, true, "window open")

-- second case while window open is refused
reset()
ns.Probe:Run("Q2", "button")
T.eq(#WowStub.calls, 0, "no second case")
T.eq(WowStub.printed[1], "lmtyas probe: wait for the current case to finish.", "wait message")

-- echoes
chat("CHAT_MSG_SAY", "lmtyas probe Q1 |cffff0000x|r", PLAYER_GUID)
chat("CHAT_MSG_SAY", "hi there", "Player-1-2", "Other-Realm")
WowStub.RunTimers()
T.eq(ns.Probe.windowOpen, false, "window closed")
local log = LMTYAS_DB.probe.log
T.eq(#log, 1, "one record")
local r = log[1]
T.eq(r.case, "Q1", "record case")
T.eq(r.path, "button", "record path")
T.eq(r.tag, "none", "default tag")
T.eq(r.conds.interface, 16001, "conds interface")
T.eq(r.conds.build, "70959", "conds build")
T.eq(r.conds.inInstance, false, "conds inInstance")
T.eq(r.conds.inCombat, false, "conds inCombat")
T.eq(r.conds.lockdown, false, "conds lockdown")
T.eq(r.conds.targetExists, false, "conds target")
T.eq(r.conds.inGroup, false, "conds group")
T.eq(r.conds.zone, "Stub Zone", "conds zone")
T.ok(r.conds.t ~= nil, "conds time")
T.eq(#r.actions, 1, "one action")
T.eq(r.actions[1].api, "SAY", "action api")
T.eq(r.actions[1].pcallOk, true, "action pcall")
T.eq(#r.echoes, 2, "two echoes")
T.eq(r.echoes[1].event, "CHAT_MSG_SAY", "echo event")
T.eq(r.echoes[1].own, true, "own echo")
T.eq(r.echoes[2].own, false, "foreign echo")
T.ok(r.echoes[1].dt ~= nil, "echo dt")

-- events after the window do not add echoes
chat("CHAT_MSG_SAY", "late", PLAYER_GUID)
T.eq(#r.echoes, 2, "closed window records nothing")

-- 3. multi-action cases
reset()
ns.Probe:Run("Q6a", "button"); WowStub.RunTimers()
T.eq(#WowStub.calls, 2, "Q6a two calls")
T.eq(WowStub.calls[1].fn, "SendChatMessage", "Q6a first")
T.eq(WowStub.calls[2].fn, "SendChatMessage", "Q6a second")
reset()
ns.Probe:Run("Q6c", "button"); WowStub.RunTimers()
T.eq(WowStub.calls[1].fn, "SendChatMessage", "Q6c say first")
T.eq(WowStub.calls[2].fn, "PerformEmote", "Q6c emote second")
reset()
ns.Probe:Run("Q6d", "button"); WowStub.RunTimers()
T.eq(WowStub.calls[1].fn, "PerformEmote", "Q6d emote first")
T.eq(WowStub.calls[2].fn, "SendChatMessage", "Q6d say second")

-- 4. animation arguments
reset()
ns.Probe:Run("Q3a", "button"); WowStub.RunTimers()
T.eq(WowStub.calls[1].args[1], "TALK", "Q3a token")
T.eq(WowStub.calls[1].args[2], "none", "Q3a target none")
reset()
ns.Probe:Run("Q3b", "button"); WowStub.RunTimers()
T.eq(WowStub.calls[1].args[1], "TALK", "Q3b token")
T.eq(#WowStub.calls[1].args, 1, "Q3b has no second argument")

-- 5. deferred negative cases
reset()
ns.Probe:Run("Q4-say", "button")
T.eq(#WowStub.calls, 0, "Q4-say sends nothing immediately")
T.eq(WowStub.timerDelays[1], 0, "Q4-say delay 0")
WowStub.RunTimers()
T.eq(#WowStub.calls, 1, "Q4-say sends inside timer")
T.eq(WowStub.calls[1].fn, "SendChatMessage", "Q4-say is SAY")
reset()
ns.Probe:Run("Q5", "button")
T.eq(#WowStub.calls, 0, "Q5 nothing immediately")
T.eq(WowStub.timerDelays[1], 0.5, "Q5 delay 0.5")
WowStub.RunTimers()
T.eq(WowStub.calls[1].fn, "PerformEmote", "Q5 emote in timer")

-- 6. tag
ns.Probe:SetTag("campfire")
ns.Probe:Run("Q1", "button"); WowStub.RunTimers()
local last = LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log]
T.eq(last.tag, "campfire", "tag stamped")
ns.Probe:SetTag("a b!c")
T.eq(ns.Probe.tag, "abc", "tag sanitized")
ns.Probe:SetTag("none")

-- 7. dump text
local dump = ns.Probe.DumpText()
local firstLine = dump:match("^[^\n]*")
T.eq(firstLine:sub(1, 15), "lmtyas-probe v1", "dump header")
T.ok(firstLine:find("interface=16001", 1, true), "dump interface")
T.ok(firstLine:find("build=70959", 1, true), "dump build")
T.eq(dump:find("|", 1, true), nil, "dump has no pipe")
T.ok(dump:find("case=Q1", 1, true), "dump has records")
T.ok(dump:find("cold:", 1, true), "dump has cold lines")

-- 8. clear keeps cold
ns.Probe.Clear()
T.eq(#LMTYAS_DB.probe.log, 0, "log cleared")
T.eq(type(LMTYAS_DB.probe.cold), "table", "cold kept")

-- 9. cold start with seeded SavedVariables: raw read before increment
LMTYAS_DB = { schema = 1, probe = { cold = { count = 3, marker = "m42" }, log = {} } }
reload()
cold = LMTYAS_DB.probe.cold
local fr = cold.reads[#cold.reads]
T.eq(fr.at, "ADDON_LOADED", "seeded read tag")
T.eq(fr.firstRead.present, true, "seeded present")
T.eq(fr.firstRead.count, 3, "seeded pre-increment count")
T.eq(fr.firstRead.marker, "m42", "seeded marker")
T.eq(cold.count, 4, "counter incremented after read")

-- 10. garbage probe tables are replaced
LMTYAS_DB = { schema = 1, probe = "junk" }
reload()
T.eq(type(LMTYAS_DB.probe), "table", "junk probe replaced")
T.eq(type(LMTYAS_DB.probe.log), "table", "log table")
T.eq(LMTYAS_DB.probe.cold.count, 1, "counter from scratch")

-- 11. cold reads capped at 10
for _ = 1, 15 do reload() end
T.ok(#LMTYAS_DB.probe.cold.reads <= 10, "reads capped")

-- 12. slash subcommands, panel and dump window
local slash = SlashCmdList["LMTYAS"]
reset()
slash("probe")
T.eq(LMTYASProbeFrame:IsShown(), true, "probe panel shown")
slash("probe dump")
T.eq(LMTYASProbeDumpFrame:IsShown(), true, "dump frame shown")
local shown = ns.Probe.dumpEdit:GetText()
T.eq(shown:sub(1, 15), "lmtyas-probe v1", "dump edit text")
T.eq(shown:find("|", 1, true), nil, "dump edit has no pipe")
slash("probe tag indoors")
T.eq(ns.Probe.tag, "indoors", "slash tag")
slash("probe tag none")
slash("probe run q7-say")
T.eq(#WowStub.calls, 1, "slash run sends once")
WowStub.RunTimers()
local lastRec = LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log]
T.eq(lastRec.case, "Q7-say", "slash run case (case-insensitive)")
T.eq(lastRec.path, "slash", "slash run path")
slash("probe clear")
T.eq(#LMTYAS_DB.probe.log, 0, "slash clear")
WowStub.printed = {}
slash("probe bogus")
T.eq(WowStub.printed[1],
  "lmtyas probe: /lmtyas probe [dump | clear | auras | tag <label> | run <case> | armcompartment say|emote|anim]",
  "probe help line")

-- effects on the character (04.7)
WowStub.printed = {}
WowStub.state.auras = { [1229739] = "Welcoming Campfire" }
slash("probe auras")
T.eq(WowStub.printed[1], "lmtyas probe: Welcoming Campfire = 1229739", "one effect")
T.eq(WowStub.printed[2], "lmtyas probe: 1 effects, 0 hidden by the client.", "count")
WowStub.printed = {}
C_UnitAuras.GetAuraDataByIndex = function() error("restricted") end
slash("probe auras")
T.eq(WowStub.printed[1], "lmtyas probe: 0 effects, 1 hidden by the client.", "a refused read is told")

-- panel button
reset()
WowStub.Click(ns.Probe.buttons["Q2"])
T.eq(#WowStub.calls, 1, "button sends once")
T.eq(WowStub.calls[1].args[2], "EMOTE", "Q2 is EMOTE")
WowStub.RunTimers()
T.eq(LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log].path, "button", "button path")
T.eq(ns.Probe.buttons["Q7-say"], nil, "no Q7 grid button")

-- EditBox Enter
reset()
local eb = ns.Probe.editBox
eb:SetText("emote")
eb._scripts.OnEnterPressed(eb)
T.eq(#WowStub.calls, 1, "editbox sends once")
T.eq(WowStub.calls[1].args[2], "EMOTE", "editbox emote")
WowStub.RunTimers()
T.eq(LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log].path, "editbox", "editbox path")
T.eq(LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log].case, "Q7-emote", "editbox case")

-- keybind globals
reset()
T.eq(BINDING_NAME_LMTYAS_PROBE_A, "Probe: say (dev)", "binding A name")
T.eq(BINDING_NAME_LMTYAS_PROBE_B, "Probe: emote (dev)", "binding B name")
T.eq(BINDING_NAME_LMTYAS_PROBE_C, "Probe: animation (dev)", "binding C name")
ns.UI:Hide()
LMTYAS_ProbeKey("A"); WowStub.RunTimers()
LMTYAS_ProbeKey("B"); WowStub.RunTimers()
LMTYAS_ProbeKey("C"); WowStub.RunTimers()
T.eq(#WowStub.calls, 3, "three key presses")
T.eq(WowStub.calls[3].fn, "PerformEmote", "key C is animation")
T.eq(LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log].path, "binding", "binding path")
T.eq(LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log].case, "Q7-anim", "key C case")

-- armed compartment click is one-shot
reset()
slash("probe armcompartment say")
LMTYAS_OnAddonCompartmentClick("lmtyas", "LeftButton")
T.eq(ns.LibraryUI.frame:IsShown(), false, "armed click does not toggle")
T.eq(#WowStub.calls, 1, "armed click sends")
WowStub.RunTimers()
T.eq(LMTYAS_DB.probe.log[#LMTYAS_DB.probe.log].path, "compartment", "compartment path")
LMTYAS_OnAddonCompartmentClick("lmtyas", "LeftButton")
T.eq(ns.LibraryUI.frame:IsShown(), true, "next click toggles again")
T.eq(#WowStub.calls, 1, "no second send")
ns.LibraryUI.frame:Hide()

return T.failures()
