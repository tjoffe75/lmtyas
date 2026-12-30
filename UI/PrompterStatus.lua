local _, ns = ...
local Copy = ns.Copy
local UI = ns.UI

-- The words in the prompter's status row: what the last press did, what went wrong, and what a click on
-- the row under the pointer would do.

local COLORS = {
  neutral = HIGHLIGHT_FONT_COLOR,
  error = RED_FONT_COLOR,
  warning = ORANGE_FONT_COLOR,
  finished = GRAY_FONT_COLOR,
}

-- A row hint borrows the status line: { row, text, color, full } of what it covers. Every real
-- status goes through SetStatus and so wins over the hint.
local covered

function UI:SetStatus(text, colorKey, full)
  covered = nil
  self.statusFull = full
  self.statusColor = colorKey or "neutral"
  ns.Util.SetColor(self.statusText, COLORS[colorKey] or COLORS.neutral)
  self.statusText:SetText(text or "")
end

function UI:ShowHint(row, text)
  if covered then
    covered.row = row
  else
    covered = { row = row, text = self.statusText:GetText(), color = self.statusColor, full = self.statusFull }
  end
  self.statusFull = nil
  ns.Util.SetColor(self.statusText, ns.Style.MUTED_COLOR)
  self.statusText:SetText(text)
end

function UI:HideHint(row)
  if covered and covered.row == row then self:SetStatus(covered.text, covered.color, covered.full) end
end

-- Status that survives a refresh with no cause (window shown again).
local lastStatus = { text = "", color = "neutral" }
function UI:SetBaseStatus(text, colorKey, full)
  lastStatus.text, lastStatus.color, lastStatus.full = text, colorKey, full
  UI:SetStatus(text, colorKey, full)
end

local function ready() return Copy.ready, "neutral", Copy.readyFull end

-- What the status line says after each cause: text, colour and full text. Nothing: it stays.
local STATUS = {
  load = ready,
  sent = function(state, result)
    if state.finished then return Copy.finished, "finished", Copy.finishedFull end
    local said = Copy.sent[result.kind]:format(result.pos)
    return said, "neutral", said .. Copy.sentMore
  end,
  prev = function(state) return Copy.movedBack:format(state.pos) end,
  jump = function(state) return Copy.jumped:format(state.pos) end,
  skip = function(state)
    if not state.finished then return Copy.skipped:format(state.pos) end
    if state.rehearsing then return Copy.rehearsalFinished, "finished" end
    return Copy.finishedSkipped, "finished", Copy.finishedFull
  end,
  restart = function(state) return state.rehearsing and Copy.rehearsalStart or Copy.restarted end,
  resume = function(state, result)
    local notice = result and result.notice
    if notice == "same" then return Copy.resumed:format(state.pos) end
    if notice == "updated" then return Copy.resumeUpdated:format(state.pos) end
    if notice == "changed" then return Copy.resumeChanged end
    return ready()
  end,
  late = function(state)
    local n = state.finished and state.pos or state.pos - 1
    return Copy.late:format(n), "neutral", Copy.lateFull:format(n)
  end,
  pick = function(state)
    -- The event comes before Choose has filled in result.option, so look for the last answer.
    for i = #state.rows, 1, -1 do
      local r = state.rows[i]
      if r.kind == "choice" and r.picked then return Copy.picked:format(r.picked, r.options[r.picked]) end
    end
  end,
  emotes = function(state)
    if state.finished then return Copy.finishedSkipped, "finished", Copy.finishedFull end
    return (ns.Player:SendsEmotes() and Copy.emotesNowOn or Copy.emotesNowOff):format(state.pos)
  end,
  rehearse = function() return Copy.rehearsalStart end,
  rehearsed = function(state, result)
    if state.finished then return Copy.rehearsalFinished, "finished" end
    return Copy.rehearsedLine:format(result.pos)
  end,
  rehearse_end = function(state)
    return state.finished and Copy.rehearsalEndedDone or Copy.rehearsalEnded:format(state.pos)
  end,
}

-- What was heard or not matters more than a waiting choice.
local ECHO_CAUSES = { failed = true, unconfirmed = true, late = true, lateclear = true }

function UI:ShowCause(state, result, cause)
  if cause == nil then
    self:SetStatus(lastStatus.text, lastStatus.color, lastStatus.full)
  elseif state.choice and not ECHO_CAUSES[cause] then
    self:SetBaseStatus(Copy.choiceStatus, "neutral")
  elseif STATUS[cause] then
    local text, color, full = STATUS[cause](state, result)
    if text then self:SetBaseStatus(text, color or "neutral", full) end
  end
end

-- The end was reached without sending the last line, or Send was pressed there again.
function UI:ShowFinished()
  if ns.Player:IsRehearsing() then
    UI:SetBaseStatus(Copy.rehearsalFinished, "finished")
  else
    UI:SetBaseStatus(Copy.finishedSkipped, "finished", Copy.finishedFull)
  end
end

function UI:ShowNavRefusal(reason)
  self:SetStatus(Copy.errors[reason] or Copy.errors.error, "error",
    Copy.errorsFull[reason] or Copy.errorsFull.error)
end
