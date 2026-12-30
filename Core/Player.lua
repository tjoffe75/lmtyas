local _, ns = ...

-- The Player tells the story at the cursor. One Next() = at most one chat action; notes are passed
-- over and never cost a press. Core/PlayerResume.lua loads stories and finds the place again, and
-- Core/PlayerEcho.lua follows whether a line was heard.
local Player = {}
ns.Player = Player
local Cursor = ns.Cursor

local seqCounter = 0
local MAX_PENDING = 20

function Player:State()
  if not Cursor.story then
    return { index = 1, total = 0, sendableTotal = 0, pos = 0, finished = false, rows = {} }
  end
  local total = #Cursor.rows
  local sendableTotal = Cursor.SendableCount()
  local finished = Cursor.index > total
  local choice
  local ci = Cursor.WaitingChoice()
  if ci then choice = { index = ci, prompt = Cursor.rows[ci].prompt, options = Cursor.rows[ci].options } end
  return {
    choice = choice,
    picks = Cursor.CopyList(Cursor.picks),
    storyId = Cursor.story.id,
    title = Cursor.story.title,
    rows = Cursor.rows,
    index = Cursor.index,
    total = total,
    sendableTotal = sendableTotal,
    pos = finished and sendableTotal or Cursor.OrdinalOf(Cursor.index),
    line = Cursor.rows[Cursor.index],
    nextLine = Cursor.rows[Cursor.NextSendable(Cursor.index)],
    finished = finished,
    firstSendable = Cursor.NextSendable(0),
    leadStart = Cursor.LeadStart(),
    navGen = Cursor.navGen,
    overrides = Cursor.overrides,
    rowStatus = Cursor.rowStatus,
    rehearsing = Cursor.live ~= nil,
  }
end

-- The line that Back would go to, or nil when there is none before i.
function Player:PrevSendable(i)
  return Cursor.PrevSendable(i)
end

-- passed: before the lead notes; lead: notes directly before the cursor; current; upcoming; and
-- leftout wherever an emote stands while they are off.
function Player:RowPhase(i)
  if not Cursor.story then return "upcoming" end
  if Cursor.rows[i] and Cursor.LeavesOut(Cursor.rows[i]) then return "leftout" end
  if i == Cursor.index then return "current" end
  if i > Cursor.index then return "upcoming" end
  if i < Cursor.LeadStart() then return "passed" end
  return "lead"
end

-- Where the current line stands in the story: { section, src }, src nil for a question. nil at the end.
function Player:Place()
  local row = Cursor.rows[Cursor.index]
  if not row then return nil end
  return { section = row.node == Cursor.story.start and "main" or row.node, src = row.src }
end

-- "failed" when the client refused this line, else nil.
function Player:RowStatus(i)
  return Cursor.rowStatus[i]
end

function Player:SendsEmotes()
  return ns.DB.ui.sendEmotes == true
end

-- Tells with the emotes and animations of a story, or passes over them. Never sends. The move counts
-- also when the cursor stays: a line that waits for its echo must not pull the cursor back to an emote.
function Player:SetEmotes(on)
  ns.DB.ui.sendEmotes = on == true
  if not Cursor.story then return end
  Cursor.Settle()
  Cursor.navGen = Cursor.navGen + 1
  if Cursor.live then Cursor.live.navGen = Cursor.live.navGen + 1 end
  Cursor.Save()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "emotes")
end

-- Starts a private run through the loaded story from its first line. The live telling is parked.
function Player:StartRehearsal()
  if not Cursor.story or Cursor.live then return false end
  local parked = Cursor.Capture()
  Cursor.Load(Cursor.story)
  Cursor.live = parked
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "rehearse")
  return true
end

-- Puts the live telling back exactly as it was.
function Player:StopRehearsal()
  if not Cursor.live then return false end
  Cursor.EndRehearsal()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "rehearse_end")
  return true
end

function Player:IsRehearsing()
  return Cursor.live ~= nil
end

-- One rehearsed line: the same cursor step as a send, but only the teller hears of it.
local function rehearseLine()
  local row = Cursor.rows[Cursor.index]
  local result = {
    ok = true, sent = false, rehearsed = true, kind = row.kind, index = Cursor.index, pos = Cursor.OrdinalOf(Cursor.index),
    text = ns.Story.Sanitize(Cursor.overrides[Cursor.index] or row.text or ""), token = row.token,
  }
  Cursor.index = Cursor.NextSendable(Cursor.index)
  ns.Events:Fire("REHEARSED", result)
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), result, "rehearsed")
  return result
end

function Player:Next()
  if not Cursor.story then
    return { ok = false, sent = false, reason = "no_story" }
  end
  if Cursor.index > #Cursor.rows then
    return { ok = false, sent = false, reason = "finished", index = Cursor.index }
  end
  if Cursor.rows[Cursor.index].kind == "choice" then
    return { ok = false, sent = false, reason = "choice_pending", index = Cursor.index }
  end
  -- Must stay above the only ns.Sender call: a rehearsed line never becomes public.
  if Cursor.live then return rehearseLine() end
  local acted = Cursor.index
  local pos = Cursor.OrdinalOf(acted)
  local row = Cursor.rows[acted]
  local override = Cursor.overrides[acted]
  local result = ns.Sender.Send({ kind = row.kind, text = override or row.text, token = row.token })
  result.index = acted
  result.pos = pos
  result.text = override or row.text
  if result.ok then
    Cursor.overrides[acted] = nil
    Cursor.rowStatus[acted] = nil
    Cursor.index = Cursor.NextSendable(Cursor.index)
    -- Anim lines give no echo signal (probe), so only lines with text get a pending record.
    local p
    if ns.Story.IsSpoken(row.kind) then
      seqCounter = seqCounter + 1
      p = {
        seq = seqCounter, idx = acted, kind = row.kind,
        text = ns.Story.Sanitize(override or row.text),
        override = override, navGen = Cursor.navGen, state = "waiting",
      }
      Cursor.pending[#Cursor.pending + 1] = p
      if #Cursor.pending > MAX_PENDING then table.remove(Cursor.pending, 1) end
    end
    Cursor.Save()
    ns.Events:Fire("CURSOR_CHANGED", Player:State(), result, "sent")
    if p then ns.Events:Fire("SEND_PENDING", p) end
    if Cursor.index > #Cursor.rows then ns.Events:Fire("STORY_TOLD", Cursor.story.id, true) end
  else
    Cursor.rowStatus[acted] = "failed"
    ns.Events:Fire("SEND_FAILED", Player:State(), result)
  end
  return result
end

function Player:Restart()
  if not Cursor.story then return end
  Cursor.picks = {}
  Cursor.rows = ns.Story.Walk(Cursor.story, Cursor.picks, Cursor.voice)
  Cursor.overrides = {}
  Cursor.rowStatus = {}
  Cursor.pending = {}
  Cursor.index = Cursor.NextSendable(0)
  Cursor.navGen = Cursor.navGen + 1
  Cursor.Save()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "restart")
end

-- Session edit of a say/emote row. Text only; the kind never changes.
function Player:SetOverride(i, text)
  if not Cursor.story then return false, "no_story" end
  local row = Cursor.rows[i]
  if not row or not ns.Story.IsSpoken(row.kind) then return false, "not_editable" end
  text = strtrim(ns.Story.Sanitize(text or ""))
  if text == "" then return false, "empty" end
  if #text > ns.Story.MAX_BYTES then return false, "too_long" end
  if text == row.text then
    Cursor.overrides[i] = nil
  else
    Cursor.overrides[i] = text
  end
  ns.Events:Fire("EDIT_CHANGED", Player:State(), i)
  return true
end

function Player:GetOverride(i)
  return Cursor.overrides[i]
end

-- Manual navigation. Never sends; lands only on sendable rows.
local function moveTo(i, cause)
  Cursor.index = i
  Cursor.navGen = Cursor.navGen + 1
  Cursor.Save()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, cause)
  return { ok = true, index = Cursor.index }
end

-- Drops the pick at choice row ci and every row after it; the choice becomes pending again.
local function unpickAt(ci)
  local k = 0
  for j = 1, ci do
    if Cursor.rows[j].kind == "choice" then k = k + 1 end
  end
  for j = #Cursor.picks, k, -1 do Cursor.picks[j] = nil end
  Cursor.rows = ns.Story.Walk(Cursor.story, Cursor.picks, Cursor.voice)
  for key in pairs(Cursor.overrides) do
    if key > #Cursor.rows then Cursor.overrides[key] = nil end
  end
  for key in pairs(Cursor.rowStatus) do
    if key > #Cursor.rows then Cursor.rowStatus[key] = nil end
  end
  for i = #Cursor.pending, 1, -1 do
    if Cursor.pending[i].idx > #Cursor.rows then table.remove(Cursor.pending, i) end
  end
  return moveTo(ci, "unpick")
end

-- Picks option n at the pending choice. Pure navigation: never sends.
function Player:Choose(n)
  if not Cursor.story then return { ok = false, reason = "no_story" } end
  local ci = Cursor.WaitingChoice()
  if not ci or type(n) ~= "number" or n ~= math.floor(n) or n < 1 or n > #Cursor.rows[ci].options then
    return { ok = false, reason = "no_choice" }
  end
  local label = Cursor.rows[ci].options[n]
  Cursor.picks[#Cursor.picks + 1] = n
  Cursor.rows = ns.Story.Walk(Cursor.story, Cursor.picks, Cursor.voice)
  local r = moveTo(Cursor.NextSendable(ci), "pick")
  r.option = n
  r.label = label
  return r
end

function Player:Prev()
  if not Cursor.story then return { ok = false, reason = "no_story" } end
  for j = math.min(Cursor.index, #Cursor.rows + 1) - 1, 1, -1 do
    local row = Cursor.rows[j]
    if row.kind == "choice" and row.picked then return unpickAt(j) end
    if Cursor.IsStop(row) then return moveTo(j, "prev") end
  end
  return { ok = false, reason = "at_start", index = Cursor.index }
end

function Player:Skip()
  if not Cursor.story then return { ok = false, reason = "no_story" } end
  if Cursor.index > #Cursor.rows then return { ok = false, reason = "finished", index = Cursor.index } end
  if Cursor.WaitingChoice() then return { ok = false, reason = "choice_pending", index = Cursor.index } end
  return moveTo(Cursor.NextSendable(Cursor.index), "skip")
end

-- Where a click on row i puts the cursor: a note leads to the next line, or back when none follows.
local function landingOf(i)
  if Cursor.IsStop(Cursor.rows[i]) then return i end
  local target = Cursor.NextSendable(i)
  if target > #Cursor.rows then target = Cursor.PrevSendable(i) or target end
  return target
end

-- What JumpTo(i) would change, for the row hints: nil when nothing.
-- { action = "unpick" } or { action = "move", index, pos, choice = true when a choice waits there }.
function Player:JumpTarget(i)
  local row = Cursor.story and Cursor.rows[i]
  if not row then return nil end
  if row.kind == "choice" and row.picked then return { action = "unpick" } end
  local target = landingOf(i)
  if target == Cursor.index or target > #Cursor.rows then return nil end
  return { action = "move", index = target, pos = Cursor.OrdinalOf(target), choice = Cursor.rows[target].kind == "choice" }
end

function Player:JumpTo(i)
  if not Cursor.story then return { ok = false, reason = "no_story" } end
  i = math.max(1, math.min(math.floor(tonumber(i) or 1), #Cursor.rows))
  if Cursor.rows[i].kind == "choice" and Cursor.rows[i].picked then return unpickAt(i) end
  return moveTo(landingOf(i), "jump")
end
