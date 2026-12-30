local _, ns = ...

-- Story data model (schema 1): a graph of sections with lines, and how it becomes the rows that are
-- told. Core/StoryCheck.lua says whether a story is right.
local Story = {}
ns.Story = Story
ns.Library = ns.Library or {}
ns.DEFAULT_STORY_ID = "b:starter"

Story.SCHEMA = 1
Story.MAX_BYTES = 255
Story.KINDS = { say = true, yell = true, emote = true, anim = true, note = true }

-- Lines with text that the audience reads: they can be edited, split and told by race.
local SPOKEN = { say = true, yell = true, emote = true }
function Story.IsSpoken(kind)
  return SPOKEN[kind] == true
end

-- Branching graph limits. Choice rows are playlist rows only, never authored kinds.
Story.MAX_OPTIONS = 9
Story.LABEL_MAX = 80
Story.PROMPT_MAX = 255
Story.TITLE_MAX = 60
Story.MAX_NODES = 100
Story.MAX_LINES = 600
Story.MAX_ROWS = 2000
Story.MAX_WALK_STEPS = 500
Story.MAX_SOURCE_BYTES = 32768
Story.MAX_PICKS = 100

-- Whitelisted animation tokens with friendly display names.
Story.ANIM_TOKENS = {
  "TALK", "TALKEX", "TALKQ", "NOD", "NO", "SHRUG", "POINT", "WAVE", "BOW", "SALUTE",
  "LAUGH", "CRY", "SHY", "GASP", "COWER", "PONDER", "APPLAUD", "CHEER", "ROAR", "DANCE",
  "SING", "SIT", "STAND", "KNEEL", "PRAY", "BEG", "SLEEP", "EAT", "DRINK", "READ",
  "CHICKEN", "FLEX", "KISS", "RUDE", "TRAIN",
}
Story.ANIM_NAMES = {
  TALK = "Talk", BOW = "Bow", WAVE = "Wave", LAUGH = "Laugh", POINT = "Point", SIT = "Sit",
  STAND = "Stand", KNEEL = "Kneel", CRY = "Cry", SHY = "Shy", SALUTE = "Salute", APPLAUD = "Applaud",
  TALKEX = "Talk excitedly", TALKQ = "Ask", NOD = "Nod", NO = "Shake head", SHRUG = "Shrug", GASP = "Gasp",
  COWER = "Cower", PONDER = "Ponder", CHEER = "Cheer", ROAR = "Roar", DANCE = "Dance", SING = "Sing",
  PRAY = "Pray", BEG = "Beg", SLEEP = "Sleep", EAT = "Eat", DRINK = "Drink", READ = "Read",
  CHICKEN = "Chicken", FLEX = "Flex", KISS = "Blow a kiss", RUDE = "Rude gesture", TRAIN = "Train",
}
-- The word a story uses, where the client's own token says little.
local ANIM_WORDS = { TALKEX = "excited", TALKQ = "question" }

function Story.IsAnimToken(token)
  for _, t in ipairs(Story.ANIM_TOKENS) do
    if t == token then return true end
  end
  return false
end

function Story.AnimWord(token)
  return ANIM_WORDS[token] or token:lower()
end

-- "bow", "Excited" or "talkex" -> the token, or nil.
function Story.AnimToken(word)
  word = word:lower()
  for _, token in ipairs(Story.ANIM_TOKENS) do
    if Story.AnimWord(token) == word or token:lower() == word then return token end
  end
  return nil
end

-- Removes "|" (FontString escape introducer) and control bytes.
function Story.Sanitize(text)
  return (tostring(text):gsub("[|%z\1-\31\127]", ""))
end

Story.BYTE_WARN = 200

local SENDABLE = { say = true, yell = true, emote = true, anim = true }
function Story.IsSendable(kind)
  return SENDABLE[kind] == true
end

local trim = ns.Util.Trim

local function isContinuation(b)
  return b ~= nil and b >= 0x80 and b <= 0xBF
end

-- Splits text into parts of at most max bytes. Sanitizes first, cuts on the last
-- space in the back half of the window, else hard-cuts on a UTF-8 boundary. Never returns
-- an empty part; every pass consumes at least one byte, so it always terminates.
function Story.Split(text, max)
  max = max or Story.MAX_BYTES
  local rest = trim(Story.Sanitize(text))
  local parts = {}
  while #rest > max do
    local cut = max
    while cut > 1 and isContinuation(rest:byte(cut + 1)) do cut = cut - 1 end
    if isContinuation(rest:byte(cut + 1)) then cut = max end -- invalid UTF-8: plain cut
    local part, nextStart
    for i = math.min(cut + 1, #rest), math.floor(max / 2), -1 do
      if rest:byte(i) == 32 then
        part, nextStart = rest:sub(1, i - 1), i + 1
        break
      end
    end
    if not part then
      part, nextStart = rest:sub(1, cut), cut + 1
    end
    part = trim(part)
    if part ~= "" then parts[#parts + 1] = part end
    rest = trim(rest:sub(nextStart))
  end
  if rest ~= "" then parts[#parts + 1] = rest end
  return parts
end

-- Sorted string keys of story.nodes (never rely on pairs order for output).
function Story.SortedNodeNames(story)
  local names = {}
  for k in pairs(story.nodes or {}) do
    if type(k) == "string" then names[#names + 1] = k end
  end
  table.sort(names)
  return names
end

-- Stories that failed validation, kept so the Library can show a "needs fixing" row.
Story.loadFailures = {}

local function recordFailure(id, errors)
  for _, f in ipairs(Story.loadFailures) do
    if f.id == id then f.errors = errors; return end
  end
  Story.loadFailures[#Story.loadFailures + 1] = { id = id, errors = errors }
end

function Story.Register(story)
  local id = type(story) == "table" and type(story.id) == "string" and Story.Sanitize(story.id) or "?"
  local pok, ok, errors = pcall(Story.Validate, story)
  if not pok then
    errors, ok = { "invalid structure: " .. Story.Sanitize(tostring(ok)) }, false
  end
  if not ok then
    recordFailure(id, errors)
    ns.Print(ns.Copy.storyNotLoaded:format(id, Story.Sanitize(tostring(errors[1]))))
    return false
  end
  for i = #Story.loadFailures, 1, -1 do
    if Story.loadFailures[i].id == id then table.remove(Story.loadFailures, i) end
  end
  ns.Library[story.id] = story
  return true
end

function Story.LinearLines(story)
  return story.nodes[story.start].lines
end

-- 32-bit djb2-style content hash of the ORIGINAL authored lines (pass Story.LinearLines(story),
-- never the split playlist rows). Changes only when a line's kind, text or token changes.
function Story.Fingerprint(lines)
  local h = 5381
  for _, line in ipairs(lines) do
    local s = tostring(line.kind) .. "\1" .. (line.token or "") .. "\1" .. (line.text or "") .. "\2"
    for i = 1, #s do
      h = (h * 33 + s:byte(i)) % 4294967296
    end
  end
  return h
end

-- Fingerprint of the whole graph. A linear one-node story keeps the hash of its lines alone, so that saved
-- resume records stay valid.
function Story.GraphFingerprint(story)
  local names = Story.SortedNodeNames(story)
  if #names == 1 and names[1] == story.start then
    local n = story.nodes[names[1]]
    if not n.choice and not n.next then
      return Story.Fingerprint(Story.LinearLines(story))
    end
  end
  local h = 5381
  local function feed(str)
    for i = 1, #str do
      h = (h * 33 + str:byte(i)) % 4294967296
    end
  end
  for _, name in ipairs(names) do
    local n = story.nodes[name]
    feed(name .. "\3")
    for _, line in ipairs(n.lines or {}) do
      feed(tostring(line.kind) .. "\1" .. (line.token or "") .. "\1" .. (line.text or "") .. "\2")
    end
    if n.choice then
      feed("C" .. tostring(n.choice.prompt) .. "\4")
      for _, opt in ipairs(n.choice.options or {}) do
        feed(tostring(opt.label) .. "\1" .. tostring(opt.target) .. "\4")
      end
    end
    if n.next then feed("N" .. tostring(n.next) .. "\4") end
  end
  return h
end

function Story.Stats(story)
  local sendable, count, branching = 0, 0, false
  for _, name in ipairs(Story.SortedNodeNames(story)) do
    local n = story.nodes[name]
    count = count + 1
    for _, line in ipairs(n.lines or {}) do
      if Story.IsSendable(line.kind) then sendable = sendable + 1 end
    end
    if n.choice then branching = true end
  end
  return { sendable = sendable, nodes = count, branching = branching }
end

-- Shortest and longest telling in sendable lines, computed over walked paths.
-- Choice loops are cut at the repeated node; a state cap falls back to Stats.
function Story.PathRange(story)
  local nodes = story.nodes
  local function sendableIn(node)
    local n = 0
    for _, line in ipairs(node.lines or {}) do
      if Story.IsSendable(line.kind) then n = n + 1 end
    end
    return n
  end
  local function edgesOf(node)
    local out = {}
    if type(node.choice) == "table" and type(node.choice.options) == "table" then
      for _, opt in ipairs(node.choice.options) do
        if type(opt) == "table" and type(nodes[opt.target]) == "table" then out[#out + 1] = opt.target end
      end
    end
    if type(node.next) == "string" and type(nodes[node.next]) == "table" then out[#out + 1] = node.next end
    return out
  end
  local cap, visited = 5000, 1
  local minC, maxC
  local onStack = { [story.start] = true }
  local first = nodes[story.start]
  local stack = { { name = story.start, acc = sendableIn(first), edges = edgesOf(first), ei = 0, followed = false } }
  while #stack > 0 do
    local f = stack[#stack]
    f.ei = f.ei + 1
    local target = f.edges[f.ei]
    if target == nil then
      if not f.followed then
        if not minC or f.acc < minC then minC = f.acc end
        if not maxC or f.acc > maxC then maxC = f.acc end
      end
      onStack[f.name] = nil
      stack[#stack] = nil
    elseif not onStack[target] then
      f.followed = true
      visited = visited + 1
      if visited > cap then
        local s = Story.Stats(story).sendable
        return s, s
      end
      local node = nodes[target]
      onStack[target] = true
      stack[#stack + 1] = { name = target, acc = f.acc + sendableIn(node), edges = edgesOf(node), ei = 0, followed = false }
    end
  end
  if not minC then
    local s = Story.Stats(story).sendable
    return s, s
  end
  return minC, maxC
end

-- Flattens one node into playlist rows: over-long say/emote lines become split rows
-- (one press each); notes are rows too (never sent). Text is sanitized.
local function appendLineRows(rows, node, name, ctx)
  for src, line in ipairs(node.lines) do
    if line.kind == "anim" then
      rows[#rows + 1] = { kind = "anim", token = line.token, src = src, part = 1, parts = 1, split = false, bytes = 0, node = name }
    elseif line.kind == "note" then
      local text = Story.Sanitize(line.text or "")
      rows[#rows + 1] = { kind = "note", text = text, src = src, part = 1, parts = 1, split = false, bytes = #text, node = name }
    else
      local resolved = (ns.Voice and ns.Voice.Resolve(line, ctx)) or line.text or ""
      local parts = Story.Split(resolved, Story.MAX_BYTES)
      for i, text in ipairs(parts) do
        rows[#rows + 1] = {
          kind = line.kind, text = text, src = src, part = i, parts = #parts,
          split = #parts > 1, bytes = #text, node = name,
        }
      end
    end
  end
end

-- Walks the graph from the start node following picks (one per choice, in order).
-- Returns rows, pendingRow (the unresolved trailing choice row or nil), consumed picks.
-- Bounded by MAX_WALK_STEPS and MAX_ROWS so a malformed graph cannot loop forever.
function Story.Walk(story, picks, ctx)
  picks = picks or {}
  local rows, name, steps, pi, consumed = {}, story.start, 0, 1, 0
  while name and steps < Story.MAX_WALK_STEPS and #rows < Story.MAX_ROWS do
    steps = steps + 1
    local node = story.nodes[name]
    if type(node) ~= "table" then break end
    appendLineRows(rows, node, name, ctx)
    local c = node.choice
    if c then
      local labels = {}
      for i, o in ipairs(c.options) do labels[i] = o.label end
      local prompt = Story.Sanitize(c.prompt)
      local row = { kind = "choice", node = name, prompt = prompt, text = prompt, options = labels, bytes = 0 }
      rows[#rows + 1] = row
      local k = picks[pi]
      if type(k) == "number" and k == math.floor(k) and k >= 1 and k <= #c.options then
        row.picked = k
        pi = pi + 1
        consumed = consumed + 1
        name = c.options[k].target
      else
        return rows, row, consumed
      end
    else
      name = node.next
    end
  end
  while #rows > Story.MAX_ROWS do rows[#rows] = nil end
  return rows, nil, consumed
end

-- How full a line is: nil | "warn" | "split" | "over", and a label with bytes used of those there are.
-- The label has no unit: a letter such as "é" takes two.
function Story.ByteFlag(row, text)
  if not Story.IsSpoken(row.kind) then return nil end
  text = text or row.text or ""
  local n = #text
  if row.split then
    return "split", ("part %d/%d"):format(row.part, row.parts)
  elseif n > Story.MAX_BYTES then
    return "over", ("%d of %d"):format(n, Story.MAX_BYTES)
  elseif n >= Story.BYTE_WARN then
    return "warn", ("%d of %d"):format(n, Story.MAX_BYTES)
  end
  return nil
end

-- Display only: emotes are shown with the player's name; stored text never has it.
function Story.DisplayText(line, playerName, overrideText)
  local text = overrideText or line.text
  if line.kind == "emote" then
    return (playerName or "") .. " " .. text
  elseif line.kind == "anim" then
    return Story.ANIM_NAMES[line.token]
  end
  return text
end
