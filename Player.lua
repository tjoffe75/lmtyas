local _, ns = ...

-- Story cursor. In-memory only (resume is Phase 2). One Next() = at most one chat action.
local Player = {}
ns.Player = Player

local story, lines, index

local function nextLineOf()
  return lines and lines[index + 1] or nil
end

function Player.State()
  if not story then
    return { index = 1, total = 0, finished = false }
  end
  return {
    storyId = story.id,
    title = story.title,
    index = index,
    total = #lines,
    line = lines[index],
    nextLine = nextLineOf(),
    finished = index > #lines,
  }
end

function Player.Load(_, storyId)
  local s = ns.Library[storyId]
  if not s then return false end
  story = s
  lines = ns.Story.LinearLines(s)
  index = 1
  ns.Events:Fire("CURSOR_CHANGED", Player.State(), nil, "load")
  return true
end

function Player.Next()
  if not story then
    return { ok = false, sent = false, reason = "no_story" }
  end
  if index > #lines then
    return { ok = false, sent = false, reason = "finished", index = index }
  end
  local acted = index
  local result = ns.Sender.Send(lines[acted])
  result.index = acted
  if result.ok then
    index = index + 1
    ns.Events:Fire("CURSOR_CHANGED", Player.State(), result, result.kind == "note" and "note" or "sent")
  else
    ns.Events:Fire("SEND_FAILED", Player.State(), result)
  end
  return result
end

function Player.Restart()
  if not story then return end
  index = 1
  ns.Events:Fire("CURSOR_CHANGED", Player.State(), nil, "restart")
end

ns.Events:On("DB_READY", function()
  Player:Load(ns.DEFAULT_STORY_ID)
end)
