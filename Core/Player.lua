local _, ns = ...

-- Story cursor over the playlist. The position is saved per character (LMTYAS_CharDB.resume). One Next() = at most
-- one chat action; notes are passed over and never cost a press.
local Player = {}
ns.Player = Player

local story, rows, index
local navGen = 0
-- Session text overrides: index -> text. In memory only, never persisted, never written
-- to the saved story; cleared on send of that line, Restart, Load and /reload.
local overrides = {}
-- index -> "failed" for lines the client refused; cleared on a successful send, Load, Restart.
local rowStatus = {}
-- Sent say/emote lines still waiting for the teller's own chat echo:
-- { seq, idx, kind, text, override, navGen, state = "waiting"|"rolledBack"|"unconfirmed" }.
-- Bookkeeping only: nothing in here ever sends or retries.
local pending = {}
local seqCounter = 0
local MAX_PENDING = 20
local storyFp
-- Choice picks (option numbers, one per resolved choice on the walked path).
local picks = {}
local voiceCtx

-- Rehearsal: while the teller practises, the live telling is parked here and the
-- locals above belong to the rehearsal. In memory only; nothing from a rehearsal is ever saved.
local live

local function captureSet()
  return {
    story = story, rows = rows, index = index, navGen = navGen, overrides = overrides, rowStatus = rowStatus,
    pending = pending, storyFp = storyFp, picks = picks, voiceCtx = voiceCtx,
  }
end

local function applySet(t)
  story, rows, index, navGen = t.story, t.rows, t.index, t.navGen
  overrides, rowStatus, pending = t.overrides, t.rowStatus, t.pending
  storyFp, picks, voiceCtx = t.storyFp, t.picks, t.voiceCtx
end

-- Back to the live telling without an event: the caller is about to load or reload it.
local function endRehearsalQuietly()
  if not live then return end
  applySet(live)
  live = nil
end

local function copyList(t)
  local c = {}
  for i, v in ipairs(t) do c[i] = v end
  return c
end

-- A row the cursor may rest on: a sendable line or a choice still waiting for a pick.
local function isStop(row)
  return ns.Story.IsSendable(row.kind) or (row.kind == "choice" and not row.picked)
end

Player.MAX_POSITIONS = 200

local ordinalOf

local function evictOldest(positions)
  local count = 0
  for _ in pairs(positions) do count = count + 1 end
  while count > Player.MAX_POSITIONS do
    local oldestKey, oldestT
    for k, v in pairs(positions) do
      local t = type(v) == "table" and type(v.t) == "number" and v.t or -math.huge
      if oldestKey == nil or t < oldestT then oldestKey, oldestT = k, t end
    end
    positions[oldestKey] = nil
    count = count - 1
  end
end

-- Persists the cursor and this story's own reading position. Must run after every index change.
local function saveResume()
  if live then return end -- a rehearsal never touches saved progress
  local cdb = ns.DB and ns.DB.charDb
  if not cdb or not story then return end
  local row = rows[index]
  local function record()
    return {
      storyId = story.id, fp = storyFp, index = index,
      kind = row and row.kind or nil, text = row and row.text or nil, token = row and row.token or nil,
      picks = copyList(picks), pos = ordinalOf(index), done = index > #rows, total = #rows, t = time(),
    }
  end
  cdb.resume = record()
  if type(cdb.positions) ~= "table" then cdb.positions = {} end
  cdb.positions[story.id] = record()
  evictOldest(cdb.positions)
end

-- First sendable row index after i, or #rows + 1 (END).
function Player:NextSendable(i)
  local r = rows or {}
  for j = i + 1, #r do
    if isStop(r[j]) then return j end
  end
  return #r + 1
end

-- Last sendable row index before i, or nil when there is none.
function Player:PrevSendable(i)
  local r = rows or {}
  for j = math.min(i, #r + 1) - 1, 1, -1 do
    if isStop(r[j]) then return j end
  end
  return nil
end

local function leadStartOf()
  local s = index
  while s > 1 and (rows[s - 1].kind == "note" or (rows[s - 1].kind == "choice" and rows[s - 1].picked)) do
    s = s - 1
  end
  return s
end

local function sendableCount()
  local n = 0
  for _, r in ipairs(rows) do
    if ns.Story.IsSendable(r.kind) then n = n + 1 end
  end
  return n
end

-- Ordinal of row i among sendable rows (the count of sendable rows up to and including i).
function ordinalOf(i)
  local n = 0
  for j = 1, math.min(i, #rows) do
    if ns.Story.IsSendable(rows[j].kind) then n = n + 1 end
  end
  return n
end

local function pendingChoiceIndex()
  local row = rows and rows[index]
  if row and row.kind == "choice" and not row.picked then return index end
  return nil
end

function Player:State()
  if not story then
    return { index = 1, total = 0, sendableTotal = 0, pos = 0, finished = false, rows = {} }
  end
  local total = #rows
  local sendableTotal = sendableCount()
  local finished = index > total
  local choice
  local ci = pendingChoiceIndex()
  if ci then choice = { index = ci, prompt = rows[ci].prompt, options = rows[ci].options } end
  return {
    choice = choice,
    picks = copyList(picks),
    storyId = story.id,
    title = story.title,
    rows = rows,
    index = index,
    total = total,
    sendableTotal = sendableTotal,
    pos = finished and sendableTotal or ordinalOf(index),
    line = rows[index],
    nextLine = rows[Player:NextSendable(index)],
    finished = finished,
    firstSendable = Player:NextSendable(0),
    leadStart = leadStartOf(),
    navGen = navGen,
    overrides = overrides,
    rowStatus = rowStatus,
    rehearsing = live ~= nil,
  }
end

-- passed: before the lead notes; lead: notes directly before the cursor; current; upcoming.
function Player:RowPhase(i)
  if not story then return "upcoming" end
  if i == index then return "current" end
  if i > index then return "upcoming" end
  if i < leadStartOf() then return "passed" end
  return "lead"
end

-- Where the current line stands in the story: { section, src }, src nil for a question. nil at the end.
function Player:Place()
  local row = rows[index]
  if not row then return nil end
  return { section = row.node == story.start and "main" or row.node, src = row.src }
end

-- "failed" when the client refused this line, else nil.
function Player:RowStatus(i)
  return rowStatus[i]
end

local function loadStory(s, p)
  story = s
  voiceCtx = ns.Voice and ns.Voice.Context() or nil
  picks = p or {}
  local consumed
  rows, _, consumed = ns.Story.Walk(s, picks, voiceCtx)
  storyFp = ns.Story.GraphFingerprint(s)
  overrides = {}
  rowStatus = {}
  pending = {}
  index = Player:NextSendable(0)
  navGen = navGen + 1
  return consumed
end

local function isWhole(v)
  return type(v) == "number" and v == math.floor(v)
end

local function textOrNil(v)
  return v == nil or type(v) == "string"
end

-- Saved answers: a list without gaps, of option numbers that a question can have.
local function validPicks(list)
  if list == nil then return true end
  if type(list) ~= "table" then return false end
  local n = 0
  for k, v in pairs(list) do
    if type(k) ~= "number" or not isWhole(v) or v < 1 or v > ns.Story.MAX_OPTIONS then return false end
    n = n + 1
  end
  return n <= ns.Story.MAX_PICKS and n == #list
end

local function validRecord(r)
  if type(r) ~= "table" then return false end
  if type(r.storyId) ~= "string" or not ns.Library[r.storyId] then return false end
  if type(r.fp) ~= "number" then return false end
  if not isWhole(r.index) or r.index < 1 then return false end
  if not textOrNil(r.kind) or not textOrNil(r.text) or not textOrNil(r.token) then return false end
  if r.kind ~= nil and not (ns.Story.KINDS[r.kind] or r.kind == "choice") then return false end
  return validPicks(r.picks)
end

-- The story is as it was, and the record's row is still one that the cursor can stand on.
local function unchanged(r)
  local i = r.index
  if r.fp ~= storyFp or i > #rows + 1 then return false end
  if i == #rows + 1 then return true end -- the story was finished
  return isStop(rows[i]) and (r.kind == nil or rows[i].kind == r.kind)
end

-- Where the record's line stands in a story that was changed: the nearest row with the same content.
local function findAgain(r)
  local i, best = r.index, nil
  for j, row in ipairs(rows) do
    if isStop(row) and row.kind == r.kind and row.text == r.text and row.token == r.token
      and (not best or math.abs(j - i) < math.abs(best - i)) then
      best = j
    end
  end
  if best then return best end
  -- The line itself was rewritten and nothing else came or went: it still stands where it stood.
  if r.total == #rows and rows[i] and isStop(rows[i]) and rows[i].kind == r.kind then return i end
  return nil
end

-- Loads the record's story and puts the cursor back; remaps by row content when the story
-- changed. Returns "same" | "updated" | "changed". The record must be valid.
local function restore(r)
  local saved = copyList(r.picks or {})
  if loadStory(ns.Library[r.storyId], saved) < #saved then
    -- A saved pick no longer resolves: start from the beginning.
    loadStory(ns.Library[r.storyId], {})
    return "changed"
  end
  if unchanged(r) then
    index = r.index
    return "same"
  end
  local i = findAgain(r)
  if not i then return "changed" end
  index = i
  return "updated"
end

local function positionRecord(storyId)
  local cdb = ns.DB and ns.DB.charDb
  local r = cdb and type(cdb.positions) == "table" and cdb.positions[storyId]
  if validRecord(r) and r.storyId == storyId then return r end
  return nil
end

-- Saves and announces where the cursor landed when a story was put on screen.
local function announce(notice, cause)
  local st = Player:State()
  ns.Events:Fire("CURSOR_CHANGED", st, notice and { notice = notice, pos = st.pos } or nil, cause)
  if notice == "updated" or notice == "changed" then
    ns.Events:Fire("RESUME_NOTICE", notice, st.pos)
  end
  return true
end

-- opts.resume: continue where this story was left; a finished story starts over.
function Player:Load(storyId, opts)
  local s = ns.Library[storyId]
  if not s then return false end
  endRehearsalQuietly()
  local notice
  local r = opts and opts.resume and positionRecord(storyId)
  if r then
    notice = restore(r)
    if index > #rows then
      loadStory(s)
      notice = nil
    end
  else
    loadStory(s)
  end
  saveResume()
  return announce(notice, "load")
end

-- The loaded story object was replaced (edited own story): keep the place when possible.
function Player:Reload()
  if not story then return false end
  local s = ns.Library[story.id]
  if not s then return false end
  endRehearsalQuietly()
  local cdb = ns.DB and ns.DB.charDb
  local r = positionRecord(story.id)
  if not r and cdb and validRecord(cdb.resume) and cdb.resume.storyId == story.id then r = cdb.resume end
  local notice = "none"
  if r then
    notice = restore(r)
  else
    loadStory(s)
  end
  saveResume()
  return announce(notice, "resume")
end

-- { pos, finished } of a story's saved reading position (pos = lines told so far), or nil when it has none.
function Player:PositionOf(id)
  local r = positionRecord(id)
  if not r then return nil end
  local pos = type(r.pos) == "number" and r.pos >= 0 and r.pos or 0
  local finished = r.done == true
  -- The stored ordinal is the line the cursor rests on; lines told are one fewer until the end.
  if not finished then pos = math.max(0, pos - 1) end
  return { pos = pos, finished = finished }
end

-- True for a story that is there, also when it could not be read this session: an own story with
-- a saved record, or a shipped story that failed to register.
function Player:StoryExists(id)
  if type(id) ~= "string" then return false end
  if ns.Library[id] then return true end
  if ns.DB.stories and ns.DB.stories[id] ~= nil then return true end
  for _, f in ipairs(ns.Story.loadFailures) do
    if f.id == id then return true end
  end
  return false
end

-- Restores the saved position. An unreadable story keeps its record: the default story
-- takes its place on screen, but is not saved until the teller moves in it.
function Player:Resume()
  endRehearsalQuietly()
  local cdb = ns.DB and ns.DB.charDb
  local r = cdb and cdb.resume
  local notice = "none"
  local unreadable = type(r) == "table" and Player:StoryExists(r.storyId) and not ns.Library[r.storyId]
  if validRecord(r) then
    notice = restore(r)
  else
    local def = ns.Library[ns.DEFAULT_STORY_ID]
    if not def then
      -- Default story missing (failed validation / file removed): show the UI's
      -- "No story loaded" state instead of throwing on every login.
      story, rows, index = nil, {}, 1
      ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "resume")
      return false
    end
    loadStory(def)
  end
  if not unreadable then saveResume() end
  return announce(notice, "resume")
end

-- Starts a private run through the loaded story from its first line. The live telling is parked.
function Player:StartRehearsal()
  if not story or live then return false end
  local parked = captureSet()
  loadStory(story)
  live = parked
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "rehearse")
  return true
end

-- Puts the live telling back exactly as it was.
function Player:StopRehearsal()
  if not live then return false end
  endRehearsalQuietly()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "rehearse_end")
  return true
end

function Player:IsRehearsing()
  return live ~= nil
end

-- One rehearsed line: the same cursor step as a send, but only the teller hears of it.
local function rehearseLine()
  local row = rows[index]
  local result = {
    ok = true, sent = false, rehearsed = true, kind = row.kind, index = index, pos = ordinalOf(index),
    text = ns.Story.Sanitize(overrides[index] or row.text or ""), token = row.token,
  }
  index = Player:NextSendable(index)
  ns.Events:Fire("REHEARSED", result)
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), result, "rehearsed")
  return result
end

function Player:Next()
  if not story then
    return { ok = false, sent = false, reason = "no_story" }
  end
  if index > #rows then
    return { ok = false, sent = false, reason = "finished", index = index }
  end
  if rows[index].kind == "choice" then
    return { ok = false, sent = false, reason = "choice_pending", index = index }
  end
  -- Must stay above the only ns.Sender call: a rehearsed line never becomes public.
  if live then return rehearseLine() end
  local acted = index
  local pos = ordinalOf(acted)
  local row = rows[acted]
  local override = overrides[acted]
  local result = ns.Sender.Send({ kind = row.kind, text = override or row.text, token = row.token })
  result.index = acted
  result.pos = pos
  result.text = override or row.text
  if result.ok then
    overrides[acted] = nil
    rowStatus[acted] = nil
    index = Player:NextSendable(index)
    -- Anim lines give no echo signal (probe), so only lines with text get a pending record.
    local p
    if ns.Story.IsSpoken(row.kind) then
      seqCounter = seqCounter + 1
      p = {
        seq = seqCounter, idx = acted, kind = row.kind,
        text = ns.Story.Sanitize(override or row.text),
        override = override, navGen = navGen, state = "waiting",
      }
      pending[#pending + 1] = p
      if #pending > MAX_PENDING then table.remove(pending, 1) end
    end
    saveResume()
    ns.Events:Fire("CURSOR_CHANGED", Player:State(), result, "sent")
    if p then ns.Events:Fire("SEND_PENDING", p) end
    if index > #rows then ns.Events:Fire("STORY_TOLD", story.id, true) end
  else
    rowStatus[acted] = "failed"
    ns.Events:Fire("SEND_FAILED", Player:State(), result)
  end
  return result
end

function Player:Restart()
  if not story then return end
  picks = {}
  rows = ns.Story.Walk(story, picks, voiceCtx)
  overrides = {}
  rowStatus = {}
  pending = {}
  index = Player:NextSendable(0)
  navGen = navGen + 1
  saveResume()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "restart")
end

-- Session edit of a say/emote row. Text only; the kind never changes.
function Player:SetOverride(i, text)
  if not story then return false, "no_story" end
  local row = rows[i]
  if not row or not ns.Story.IsSpoken(row.kind) then return false, "not_editable" end
  text = strtrim(ns.Story.Sanitize(text or ""))
  if text == "" then return false, "empty" end
  if #text > ns.Story.MAX_BYTES then return false, "too_long" end
  if text == row.text then
    overrides[i] = nil
  else
    overrides[i] = text
  end
  ns.Events:Fire("EDIT_CHANGED", Player:State(), i)
  return true
end

function Player:GetOverride(i)
  return overrides[i]
end

-- Manual navigation. Never sends; lands only on sendable rows.
local function moveTo(i, cause)
  index = i
  navGen = navGen + 1
  saveResume()
  ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, cause)
  return { ok = true, index = index }
end

-- Drops the pick at choice row ci and every row after it; the choice becomes pending again.
local function unpickAt(ci)
  local k = 0
  for j = 1, ci do
    if rows[j].kind == "choice" then k = k + 1 end
  end
  for j = #picks, k, -1 do picks[j] = nil end
  rows = ns.Story.Walk(story, picks, voiceCtx)
  for key in pairs(overrides) do
    if key > #rows then overrides[key] = nil end
  end
  for key in pairs(rowStatus) do
    if key > #rows then rowStatus[key] = nil end
  end
  for i = #pending, 1, -1 do
    if pending[i].idx > #rows then table.remove(pending, i) end
  end
  return moveTo(ci, "unpick")
end

-- Picks option n at the pending choice. Pure navigation: never sends.
function Player:Choose(n)
  if not story then return { ok = false, reason = "no_story" } end
  local ci = pendingChoiceIndex()
  if not ci or type(n) ~= "number" or n ~= math.floor(n) or n < 1 or n > #rows[ci].options then
    return { ok = false, reason = "no_choice" }
  end
  local label = rows[ci].options[n]
  picks[#picks + 1] = n
  rows = ns.Story.Walk(story, picks, voiceCtx)
  local r = moveTo(Player:NextSendable(ci), "pick")
  r.option = n
  r.label = label
  return r
end

function Player:Prev()
  if not story then return { ok = false, reason = "no_story" } end
  for j = math.min(index, #rows + 1) - 1, 1, -1 do
    local row = rows[j]
    if row.kind == "choice" and row.picked then return unpickAt(j) end
    if isStop(row) then return moveTo(j, "prev") end
  end
  return { ok = false, reason = "at_start", index = index }
end

function Player:Skip()
  if not story then return { ok = false, reason = "no_story" } end
  if index > #rows then return { ok = false, reason = "finished", index = index } end
  if pendingChoiceIndex() then return { ok = false, reason = "choice_pending", index = index } end
  return moveTo(Player:NextSendable(index), "skip")
end

-- Where a click on row i puts the cursor: a note leads to the next line, or back when none follows.
local function landingOf(i)
  if isStop(rows[i]) then return i end
  local target = Player:NextSendable(i)
  if target > #rows then target = Player:PrevSendable(i) or target end
  return target
end

-- What JumpTo(i) would change, for the row hints: nil when nothing.
-- { action = "unpick" } or { action = "move", index, pos, choice = true when a choice waits there }.
function Player:JumpTarget(i)
  local row = story and rows[i]
  if not row then return nil end
  if row.kind == "choice" and row.picked then return { action = "unpick" } end
  local target = landingOf(i)
  if target == index or target > #rows then return nil end
  return { action = "move", index = target, pos = ordinalOf(target), choice = rows[target].kind == "choice" }
end

function Player:JumpTo(i)
  if not story then return { ok = false, reason = "no_story" } end
  i = math.max(1, math.min(math.floor(tonumber(i) or 1), #rows))
  if rows[i].kind == "choice" and rows[i].picked then return unpickAt(i) end
  return moveTo(landingOf(i), "jump")
end

-- Lines that were sent and not heard yet. Only the tests ask.
function Player:PendingCount()
  return #pending
end

-- How an echo may match what was sent, best first: the same text, the same but for spaces and
-- capitals, and slurred by drink.
local MATCHES = {
  function(sent, heard) return sent == heard end,
  function(sent, heard) return ns.Util.MatchText(sent) == ns.Util.MatchText(heard) end,
  ns.Util.SoundsAlike,
}

local function removePending(p)
  for i, q in ipairs(pending) do
    if q == p then
      table.remove(pending, i)
      return
    end
  end
end

-- Oldest pending of this kind whose text matches; waiting entries are preferred over
-- rolled-back/unconfirmed ones. No blind FIFO fallback: a hand-typed /say must never
-- confirm (and so mask) a dropped story line.
local function findPending(kind, text)
  for _, matches in ipairs(MATCHES) do
    for _, wantWaiting in ipairs({ true, false }) do
      for _, p in ipairs(pending) do
        if p.kind == kind and (p.state == "waiting") == wantWaiting and matches(p.text, text) then return p end
      end
    end
  end
  return nil
end

-- Echo bookkeeping belongs to the live telling, also when it arrives during a rehearsal: a line
-- the client dropped just before must still be marked. withLive swaps the live telling in, runs fn
-- (which may save), and puts the rehearsal back. The prompter shows the rehearsal, so the usual
-- events are held; a problem is reported as LIVE_SEND_PROBLEM instead. STORY_TOLD (id, told) says
-- whether the last line was heard, so it is passed on once the rehearsal is back.
local held

local function fire(name, ...)
  if not held then
    ns.Events:Fire(name, ...)
    return
  end
  local _, r = ...
  if name == "SEND_FAILED" then
    held[#held + 1] = { reason = "failed", pos = r.pos }
  elseif name == "SEND_UNCONFIRMED" then
    held[#held + 1] = { reason = "unconfirmed", pos = ordinalOf(r.idx) }
  elseif name == "STORY_TOLD" then
    held[#held + 1] = { id = (...), told = r }
  end
end

local function withLive(fn)
  if not live then return fn() end
  local practice = captureSet()
  applySet(live)
  live = nil
  held = {}
  local ok, ret = pcall(fn)
  local problems = held
  held = nil
  live = captureSet()
  applySet(practice)
  if not ok then
    geterrorhandler()(ret)
    return false
  end
  for _, p in ipairs(problems) do
    if p.id then
      ns.Events:Fire("STORY_TOLD", p.id, p.told)
    else
      ns.Events:Fire("LIVE_SEND_PROBLEM", p.reason, p.pos)
    end
  end
  return ret
end

local function confirmEcho(kind, text)
  if not story or type(text) ~= "string" then return false end
  local p = findPending(kind, text)
  if not p then return false end
  removePending(p)
  if p.state == "waiting" then return true end
  -- Late echo for a line we rolled back or marked unconfirmed.
  if p.state == "rolledBack" and index == p.idx and p.navGen == navGen then
    rowStatus[p.idx] = nil
    index = Player:NextSendable(p.idx)
    saveResume()
    fire("CURSOR_CHANGED", Player:State(), nil, "late")
    if index > #rows then fire("STORY_TOLD", story.id, true) end
  else
    rowStatus[p.idx] = nil
    fire("CURSOR_CHANGED", Player:State(), nil, "lateclear")
  end
  return true
end

-- Own chat echo seen. Returns true when it matched a pending line.
function Player:ConfirmEcho(kind, text)
  return withLive(function() return confirmEcho(kind, text) end)
end

local function echoTimeout(seq)
  local p
  for _, q in ipairs(pending) do
    if q.seq == seq then
      p = q
      break
    end
  end
  if not p or p.state ~= "waiting" or not story then return end
  if index == Player:NextSendable(p.idx) and p.navGen == navGen then
    local wasLast = index > #rows
    index = p.idx
    if p.override then overrides[p.idx] = p.override end
    rowStatus[p.idx] = "failed"
    p.state = "rolledBack"
    saveResume()
    fire("SEND_FAILED", Player:State(),
      { ok = false, sent = false, kind = p.kind, reason = "no_echo", index = p.idx, pos = ordinalOf(p.idx), async = true })
    if wasLast then fire("STORY_TOLD", story.id, false) end
  else
    p.state = "unconfirmed"
    if rowStatus[p.idx] ~= "failed" then rowStatus[p.idx] = "unconfirmed" end
    fire("SEND_UNCONFIRMED", Player:State(), p)
  end
end

-- No echo within ECHO_TIMEOUT. Snap back if the teller has not acted since, else flag it.
function Player:EchoTimeout(seq)
  withLive(function() echoTimeout(seq) end)
end

local function midStory()
  if not story then return false end
  if pendingChoiceIndex() then return true end
  return index > Player:NextSendable(0) and index <= #rows
end

-- Mid-story: past the first sendable line and not finished. During a rehearsal this and
-- LivePosition answer for the live telling, because that is what switching story would leave.
function Player:IsMidStory()
  return withLive(midStory)
end

-- Position and title of the live telling.
function Player:LivePosition()
  local state = withLive(function() return Player:State() end)
  return state and state.pos or 0, state and state.title or ""
end

ns.Events:On("DB_READY", function()
  local cdb = ns.DB.charDb
  if cdb and type(cdb.positions) == "table" then
    for k in pairs(cdb.positions) do
      if not Player:StoryExists(k) then cdb.positions[k] = nil end
    end
  end
  Player:Resume()
end)

-- Library edits. id-less events (login registration) are handled by DB_READY/Resume.
ns.Events:On("LIBRARY_CHANGED", function(id)
  local cdb = ns.DB and ns.DB.charDb
  if id == nil then return end
  if ns.Library[id] == nil and cdb and type(cdb.positions) == "table" then
    cdb.positions[id] = nil
  end
  if not story then return end
  if ns.Library[story.id] == nil then
    if ns.Library[ns.DEFAULT_STORY_ID] then Player:Load(ns.DEFAULT_STORY_ID) end
  elseif ns.Library[story.id] ~= story then
    Player:Reload()
  end
end)
