local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P = ns.Player
local function idx() return P:State().index end
local function gen() return P:State().navGen end

ns.Story.Register({
  id = "t:branch", schema = 1, rev = 1, title = "Branch", start = "main",
  nodes = {
    main = {
      lines = {
        { kind = "say", text = "m1" }, { kind = "note", text = "n" }, { kind = "say", text = "m2" },
      },
      choice = { prompt = "Which tale?", options = { { label = "Alpha", target = "a" }, { label = "Beta", target = "b" } } },
    },
    a = { lines = { { kind = "say", text = "a1" }, { kind = "say", text = "a2" } }, next = "fin" },
    b = { lines = { { kind = "emote", text = "b1" } }, next = "fin" },
    fin = { lines = { { kind = "anim", token = "BOW" } } },
  },
})

local fired = {}
local resumeResult
ns.Events:On("CURSOR_CHANGED", function(_, result, cause)
  fired[#fired + 1] = cause
  if cause == "resume" then resumeResult = result end
end)

local function hasNode(name)
  for _, row in ipairs(P:State().rows) do
    if row.node == name then return true end
  end
  return false
end

-- ===== Pending choice =====
T.ok(P:Load("t:branch"), "load branch story")
T.eq(idx(), 1, "starts at first sendable")
P:Next(); P:Next()
T.eq(idx(), 4, "cursor on the choice row")
T.ok(P:State().choice ~= nil, "state.choice set while pending")
T.eq(P:State().choice.prompt, "Which tale?", "choice prompt")
T.eq(#P:State().choice.options, 2, "two options")
T.eq(P:State().choice.index, 4, "choice index")
T.eq(P:IsMidStory(), true, "mid-story while parked on a choice")

local calls = #WowStub.calls
local r = P:Next()
T.eq(r.ok, false, "next on choice refused")
T.eq(r.reason, "choice_pending", "choice_pending reason")
T.eq(#WowStub.calls, calls, "refused next sends nothing")
T.eq(P:Skip().reason, "choice_pending", "skip refused on choice")

-- ===== Choose refusals =====
local g = gen()
T.eq(P:Choose(3).reason, "no_choice", "choose 3 out of range")
T.eq(P:Choose(0).reason, "no_choice", "choose 0")
T.eq(P:Choose(1.5).reason, "no_choice", "choose fractional")
T.eq(idx(), 4, "refused choose keeps index")
T.eq(gen(), g, "refused choose keeps navGen")

-- ===== Choose =====
calls = #WowStub.calls
r = P:Choose(2)
T.ok(r.ok, "choose 2 ok")
T.eq(r.option, 2, "result option")
T.eq(r.label, "Beta", "result label")
T.eq(fired[#fired], "pick", "pick cause")
T.eq(gen(), g + 1, "pick bumps navGen")
T.eq(#WowStub.calls, calls, "choose sends nothing")
T.eq(idx(), 5, "cursor on b's emote row")
T.eq(P:State().rows[5].kind, "emote", "b emote row")
T.eq(#P:State().rows, 6, "main + choice + b + end rows")
T.ok(not hasNode("a"), "unchosen section absent")
T.eq(P:State().choice, nil, "choice cleared after pick")
T.eq(P:State().picks[1], 2, "picks recorded")
T.eq(LMTYAS_CharDB.resume.picks[1], 2, "resume record holds picks")
T.eq(P:Choose(1).reason, "no_choice", "choose when not on a choice")

-- ===== Prev across the choice =====
P:SetOverride(5, "edited b1")
g = gen()
r = P:Prev()
T.ok(r.ok, "prev ok")
T.eq(fired[#fired], "unpick", "unpick cause")
T.eq(idx(), 4, "back on the choice row")
T.eq(#P:State().rows, 4, "rows truncated to the choice")
T.eq(P:State().rows[4].picked, nil, "pick cleared")
T.eq(P:GetOverride(5), nil, "override above the choice dropped")
T.eq(P:State().picks[1], nil, "picks cleared")
T.eq(gen(), g + 1, "unpick bumps navGen")
T.eq(#WowStub.calls, calls, "unpick sends nothing")
P:Choose(1)
T.ok(hasNode("a"), "option 1 shows a's rows")
T.ok(not hasNode("b"), "b rows gone")
T.eq(idx(), 5, "cursor on a1")

-- Prev inside a branch behaves as before
P:Skip()
T.eq(idx(), 6, "skip to a2")
P:Prev()
T.eq(idx(), 5, "prev inside branch moves one sendable back")
T.eq(fired[#fired], "prev", "plain prev cause")

-- JumpTo
P:JumpTo(1)
T.eq(idx(), 1, "jump to earlier say keeps picks")
T.eq(P:State().picks[1], 1, "picks kept")
P:JumpTo(4)
T.eq(fired[#fired], "unpick", "jump to resolved choice unpicks")
T.eq(idx(), 4, "jump lands on choice")

-- Restart
P:Choose(2)
P:Restart()
T.eq(#P:State().picks, 0, "restart clears picks")
T.eq(P:State().rows[#P:State().rows].kind, "choice", "rows end at the pending choice")
T.eq(idx(), 1, "restart back at the start")

-- ===== Resume =====
P:Next(); P:Next()
P:Choose(2)
T.eq(LMTYAS_CharDB.resume.picks[1], 2, "record picks before reload")
local want = idx()
resumeResult = nil
P:Resume()
T.eq(idx(), want, "resume on same row")
T.eq(resumeResult.notice, "same", "resume notice same")
T.eq(P:State().picks[1], 2, "resume keeps pick")
T.ok(hasNode("b") and not hasNode("a"), "resume keeps branch")

LMTYAS_CharDB.resume.picks = { 7 }
resumeResult = nil
P:Resume()
T.eq(resumeResult.notice, "changed", "unresolvable pick -> changed")
T.eq(#P:State().picks, 0, "changed starts clean")
T.eq(idx(), 1, "changed starts at the beginning")

LMTYAS_CharDB.resume = { storyId = "t:branch", fp = 1, index = 1, picks = { "x" } }
P:Resume()
T.eq(P:State().storyId, ns.DEFAULT_STORY_ID, "non-numeric pick -> starter")
local big = {}
for i = 1, 101 do big[i] = 1 end
LMTYAS_CharDB.resume = { storyId = "t:branch", fp = 1, index = 1, picks = big }
P:Load("t:branch")
LMTYAS_CharDB.resume = { storyId = "t:branch", fp = 1, index = 1, picks = big }
P:Resume()
T.eq(P:State().storyId, ns.DEFAULT_STORY_ID, "101 picks -> starter")

-- Phase 2 shaped record (no picks field) keeps notice "same"
P:Load(ns.DEFAULT_STORY_ID)
P:JumpTo(3)
local rec = LMTYAS_CharDB.resume
rec.picks = nil
resumeResult = nil
P:Resume()
T.eq(resumeResult.notice, "same", "phase 2 record resumes silently")
T.eq(idx(), 3, "phase 2 record index kept")

-- ===== Entry: Choose keybinds and hidden-window feedback =====
for i = 1, 9 do
  T.eq(_G["BINDING_NAME_LMTYAS_CHOOSE_" .. i], "Choose option " .. i, "binding name " .. i)
end
T.ok(ns.Copy.errors.choice_pending ~= nil, "choice_pending copy")

local function printedHas(needle)
  for _, line in ipairs(WowStub.printed) do
    if line:find(needle, 1, true) then return true end
  end
  return false
end

ns.UI:Hide()
P:Load("t:branch")
WowStub.printed = {}
LMTYAS_SendNext()
LMTYAS_SendNext()
T.ok(printedHas("Choice: Which tale?"), "hidden send prints the prompt at a choice")
T.ok(printedHas("1) Alpha") and printedHas("2) Beta"), "hidden send prints numbered options")

WowStub.printed = {}
calls = #WowStub.calls
LMTYAS_SendNext()
T.ok(printedHas(ns.Copy.errorsFull.choice_pending), "hidden send on choice prints the error")
T.ok(printedHas("2) Beta"), "hidden send on choice reprints options")
T.eq(#WowStub.calls, calls, "refused hidden send sends nothing")

WowStub.printed = {}
r = LMTYAS_Choose(2)
T.ok(r.ok, "LMTYAS_Choose picks")
T.ok(printedHas("Picked 2: Beta"), "hidden choose prints the label")
T.eq(#WowStub.calls, calls, "choose keybind sends nothing")

WowStub.printed = {}
r = LMTYAS_Choose(5)
T.eq(r.reason, "no_choice", "choose without a choice")
T.eq(#WowStub.printed, 0, "no-op choose prints nothing")

-- ===== Bindings.xml =====
local bf = io.open("Bindings.xml", "rb")
T.ok(bf ~= nil, "Bindings.xml readable")
if bf then
  local x = bf:read("*a"); bf:close()
  local stop = x:find("@do-not-package@", 1, true)
  for i = 1, 9 do
    local at = x:find('name="LMTYAS_CHOOSE_' .. i .. '" category="BINDING_HEADER_LMTYAS"', 1, true)
    T.ok(at ~= nil and at < stop, "choose binding " .. i .. " packaged")
  end
  T.ok(x:find("key=", 1, true) == nil, "no default keys")
end

-- ===== Dev story =====
local dev = ns.Library["d:branch"]
if dev then
  local ok = ns.Story.Validate(dev)
  T.ok(ok, "d:branch validates")
  local st = ns.Story.Stats(dev)
  T.eq(st.branching, true, "d:branch branches")
  T.eq(#dev.nodes.main.choice.options, 3, "d:branch has a 3-option choice")
  T.eq(#dev.nodes.fox.choice.options, 2, "d:branch has a 2-option choice")
  T.eq(dev.nodes.bell.next, "ending", "d:branch has a goto rejoin")
end

return T.failures()
