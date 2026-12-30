local _, ns = ...

-- The cursor: which story is told, its rows, and where in them the teller stands. The position is
-- saved per character (LMTYAS_CharDB). Only the files of the Player use this; everything else asks
-- ns.Player. Nothing here sends or fires an event.
local Cursor = {}
ns.Cursor = Cursor

Cursor.story, Cursor.rows, Cursor.index = nil, nil, nil
Cursor.navGen = 0 -- counts the moves, so that a late echo knows whether the teller has moved on
-- Session text overrides: index -> text. In memory only, never persisted, never written
-- to the saved story; cleared on send of that line, Restart, Load and /reload.
Cursor.overrides = {}
-- index -> "failed" for lines the client refused; cleared on a successful send, Load, Restart.
Cursor.rowStatus = {}
-- Sent lines with text that still wait for the teller's own chat echo:
-- { seq, idx, kind, text, override, navGen, state = "waiting"|"rolledBack"|"unconfirmed" }.
-- Bookkeeping only: nothing in here ever sends or retries.
Cursor.pending = {}
Cursor.fingerprint = nil
Cursor.picks = {} -- option numbers, one for each answered choice on the walked path
Cursor.voice = nil -- the race and faction the story is told as

-- Rehearsal: while the teller practises, the live telling is parked here and the fields above belong
-- to the rehearsal. In memory only; nothing from a rehearsal is ever saved.
Cursor.live = nil

local FIELDS = {
  "story", "rows", "index", "navGen", "overrides", "rowStatus", "pending", "fingerprint", "picks", "voice",
}

function Cursor.Capture()
  local set = {}
  for _, k in ipairs(FIELDS) do set[k] = Cursor[k] end
  return set
end

function Cursor.Apply(set)
  for _, k in ipairs(FIELDS) do Cursor[k] = set[k] end
end

-- Back to the live telling without an event: the caller is about to load or reload it.
function Cursor.EndRehearsal()
  if not Cursor.live then return end
  Cursor.Apply(Cursor.live)
  Cursor.live = nil
  Cursor.Settle() -- emotes may have been turned off meanwhile
end

function Cursor.CopyList(t)
  local c = {}
  for i, v in ipairs(t) do c[i] = v end
  return c
end

-- A row that is told or answered: a sendable line or a choice still waiting for a pick.
function Cursor.IsPlace(row)
  return ns.Story.IsSendable(row.kind) or (row.kind == "choice" and not row.picked)
end

-- An emote or animation that the teller has chosen to leave out. It keeps its number.
function Cursor.LeavesOut(row)
  return (row.kind == "emote" or row.kind == "anim") and not ns.DB.ui.sendEmotes
end

-- A row the cursor may rest on.
function Cursor.IsStop(row)
  return Cursor.IsPlace(row) and not Cursor.LeavesOut(row)
end

-- Moves on from a row that is left out.
function Cursor.Settle()
  local row = Cursor.rows and Cursor.rows[Cursor.index]
  if row and not Cursor.IsStop(row) then Cursor.index = Cursor.NextSendable(Cursor.index) end
end

Cursor.MAX_POSITIONS = 200

local function evictOldest(positions)
  local count = 0
  for _ in pairs(positions) do count = count + 1 end
  while count > Cursor.MAX_POSITIONS do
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
function Cursor.Save()
  if Cursor.live then return end -- a rehearsal never touches saved progress
  local cdb = ns.DB and ns.DB.charDb
  if not cdb or not Cursor.story then return end
  local row = Cursor.rows[Cursor.index]
  local function record()
    return {
      storyId = Cursor.story.id, fp = Cursor.fingerprint, index = Cursor.index,
      kind = row and row.kind or nil, text = row and row.text or nil, token = row and row.token or nil,
      picks = Cursor.CopyList(Cursor.picks), pos = Cursor.OrdinalOf(Cursor.index),
      done = Cursor.index > #Cursor.rows, total = #Cursor.rows, t = time(),
    }
  end
  cdb.resume = record()
  if type(cdb.positions) ~= "table" then cdb.positions = {} end
  cdb.positions[Cursor.story.id] = record()
  evictOldest(cdb.positions)
end

-- First sendable row index after i, or #rows + 1 (END).
function Cursor.NextSendable(i)
  local r = Cursor.rows or {}
  for j = i + 1, #r do
    if Cursor.IsStop(r[j]) then return j end
  end
  return #r + 1
end

-- Last sendable row index before i, or nil when there is none.
function Cursor.PrevSendable(i)
  local r = Cursor.rows or {}
  for j = math.min(i, #r + 1) - 1, 1, -1 do
    if Cursor.IsStop(r[j]) then return j end
  end
  return nil
end

-- Where the notes, answered questions and left out lines directly before the cursor begin.
function Cursor.LeadStart()
  local s, rows = Cursor.index, Cursor.rows
  while s > 1 and not Cursor.IsStop(rows[s - 1]) do s = s - 1 end
  return s
end

function Cursor.SendableCount()
  local n = 0
  for _, r in ipairs(Cursor.rows) do
    if ns.Story.IsSendable(r.kind) then n = n + 1 end
  end
  return n
end

-- Ordinal of row i among sendable rows (the count of sendable rows up to and including i).
function Cursor.OrdinalOf(i)
  local n = 0
  for j = 1, math.min(i, #Cursor.rows) do
    if ns.Story.IsSendable(Cursor.rows[j].kind) then n = n + 1 end
  end
  return n
end

-- The row of the question the cursor stands on, or nil.
function Cursor.WaitingChoice()
  local row = Cursor.rows and Cursor.rows[Cursor.index]
  if row and row.kind == "choice" and not row.picked then return Cursor.index end
  return nil
end

-- Puts the cursor on the first line of a story. p: the answers to walk past. Returns how many of them
-- the story still has.
function Cursor.Load(s, p)
  Cursor.story = s
  Cursor.voice = ns.Voice and ns.Voice.Context() or nil
  Cursor.picks = p or {}
  local rows, _, consumed = ns.Story.Walk(s, Cursor.picks, Cursor.voice)
  Cursor.rows = rows
  Cursor.fingerprint = ns.Story.GraphFingerprint(s)
  Cursor.overrides = {}
  Cursor.rowStatus = {}
  Cursor.pending = {}
  Cursor.index = Cursor.NextSendable(0)
  Cursor.navGen = Cursor.navGen + 1
  return consumed
end

ns.Events:On("DB_READY", function()
  if type(ns.DB.ui.sendEmotes) ~= "boolean" then ns.DB.ui.sendEmotes = true end
end)
