local _, ns = ...
local Player, Cursor = ns.Player, ns.Cursor

-- Whether a line was heard: the client may drop one without a word, so each waits for its echo in chat.

-- Lines that were sent and not heard yet. Only the tests ask.
function Player:PendingCount()
  return #Cursor.pending
end

-- How an echo may match what was sent, best first: the same text, the same but for spaces and
-- capitals, and slurred by drink.
local MATCHES = {
  function(sent, heard) return sent == heard end,
  function(sent, heard) return ns.Util.MatchText(sent) == ns.Util.MatchText(heard) end,
  ns.Util.SoundsAlike,
}

local function removePending(p)
  for i, q in ipairs(Cursor.pending) do
    if q == p then
      table.remove(Cursor.pending, i)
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
      for _, p in ipairs(Cursor.pending) do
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
    held[#held + 1] = { reason = "unconfirmed", pos = Cursor.OrdinalOf(r.idx) }
  elseif name == "STORY_TOLD" then
    held[#held + 1] = { id = (...), told = r }
  end
end

local function withLive(fn)
  if not Cursor.live then return fn() end
  local practice = Cursor.Capture()
  Cursor.Apply(Cursor.live)
  Cursor.live = nil
  held = {}
  local ok, ret = pcall(fn)
  local problems = held
  held = nil
  Cursor.live = Cursor.Capture()
  Cursor.Apply(practice)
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
  if not Cursor.story or type(text) ~= "string" then return false end
  local p = findPending(kind, text)
  if not p then return false end
  removePending(p)
  if p.state == "waiting" then return true end
  -- Late echo for a line we rolled back or marked unconfirmed.
  if p.state == "rolledBack" and Cursor.index == p.idx and p.navGen == Cursor.navGen then
    Cursor.rowStatus[p.idx] = nil
    Cursor.index = Cursor.NextSendable(p.idx)
    Cursor.Save()
    fire("CURSOR_CHANGED", Player:State(), nil, "late")
    if Cursor.index > #Cursor.rows then fire("STORY_TOLD", Cursor.story.id, true) end
  else
    Cursor.rowStatus[p.idx] = nil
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
  for _, q in ipairs(Cursor.pending) do
    if q.seq == seq then
      p = q
      break
    end
  end
  if not p or p.state ~= "waiting" or not Cursor.story then return end
  if Cursor.index == Cursor.NextSendable(p.idx) and p.navGen == Cursor.navGen then
    local wasLast = Cursor.index > #Cursor.rows
    Cursor.index = p.idx
    if p.override then Cursor.overrides[p.idx] = p.override end
    Cursor.rowStatus[p.idx] = "failed"
    p.state = "rolledBack"
    Cursor.Save()
    fire("SEND_FAILED", Player:State(),
      { ok = false, sent = false, kind = p.kind, reason = "no_echo", index = p.idx, pos = Cursor.OrdinalOf(p.idx), async = true })
    if wasLast then fire("STORY_TOLD", Cursor.story.id, false) end
  else
    p.state = "unconfirmed"
    if Cursor.rowStatus[p.idx] ~= "failed" then Cursor.rowStatus[p.idx] = "unconfirmed" end
    fire("SEND_UNCONFIRMED", Player:State(), p)
  end
end

-- No echo within ECHO_TIMEOUT. Snap back if the teller has not acted since, else flag it.
function Player:EchoTimeout(seq)
  withLive(function() echoTimeout(seq) end)
end

local function midStory()
  if not Cursor.story then return false end
  if Cursor.WaitingChoice() then return true end
  return Cursor.index > Cursor.NextSendable(0) and Cursor.index <= #Cursor.rows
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
