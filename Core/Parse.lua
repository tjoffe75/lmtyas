local _, ns = ...

-- Markup parser (pure Lua, no WoW API): pasted text -> story graph + preview items +
-- line-numbered errors and warnings. The README describes the markup.
local Parse = {}
ns.Parse = Parse

local OPTION = "^%->%s*(.-)%s*@([%w_%-]+)$"

local trim = ns.Util.Trim

local function buildStory(result, id, title, rev, rawMeta)
  local meta = { own = true }
  local clean = ns.Story.CleanMeta(rawMeta)
  if clean then
    for k, v in pairs(clean) do meta[k] = v end
  end
  return {
    id = id, schema = 1, rev = rev, title = title, start = "main",
    nodes = result.nodes, background = result.background, meta = meta,
  }
end

local function isEmptyNode(n)
  return #n.lines == 0 and n.choice == nil and n.next == nil
end

-- Formats result.errors as plain strings ("line N: msg", line 0 without a prefix).
function Parse.FormatErrors(result)
  local out = {}
  for _, e in ipairs(result.errors) do
    out[#out + 1] = e.line > 0 and ("line " .. e.line .. ": " .. e.msg) or e.msg
  end
  return out
end

local ANIM_HELP = "Help shows those that work, such as /bow /wave /cheer. Or write it as an emote between two *."

local KIND_WORDS = { say = "spoken", yell = "yelled", emote = "an emote" }

-- The ways to say how a line is told, but for plain text: the kind and the text, or nil.
local function told(line)
  local text = line:match("^[Ss][Aa][Yy]:%s*(.*)$") or line:match("^/[Ss]%s+(.*)$")
  if text then return "say", text end
  text = line:match("^/[Yy]%s+(.+)$") or line:match("^/[Yy][Ee][Ll][Ll]%s+(.+)$")
  if text then return "yell", text end
  text = line:match("^/[Ee]%s+(.+)$") or line:match("^/[Mm][Ee]%s+(.+)$")
  if not text and #line > 2 and line:sub(1, 1) == "*" and line:sub(-1) == "*" then text = line:sub(2, -2) end
  if text then return "emote", text end
  return nil
end

-- "[Dwarf, Gnome] By my beard!": told instead of the line above by these. Returns the keys, the
-- text and the names that are no race or faction; nil for a line that names none at all.
function Parse.Variant(line)
  local names, text = line:match("^%s*%[([^%[%]]+)%]%s*(.-)%s*$")
  if not names then return nil end
  local keys, unknown = {}, {}
  for name in names:gmatch("[^,]+") do
    name = trim(name)
    local key = ns.Voice.canonical(name)
    if key then keys[#keys + 1] = key elseif name ~= "" then unknown[#unknown + 1] = name end
  end
  if #keys == 0 then return nil end
  return keys, text, unknown
end

local MAX_NAMED = 6

-- "You have @bell and 3 more.": the sections there are, for a line that points at none of them.
local function haveSections(nodes)
  local names = {}
  for name in pairs(nodes) do if name ~= "main" then names[#names + 1] = "@" .. name end end
  if #names == 0 then return "Start one with that name on a line of its own." end
  table.sort(names)
  local more = #names - MAX_NAMED
  local list = table.concat(names, ", ", 1, math.min(#names, MAX_NAMED))
  return "You have " .. list .. (more > 0 and " and " .. more .. " more." or ".")
end

-- The graph check speaks of the story as a whole. Where it names a section, the writer is told at
-- that section's line, in the words of the help.
local PLAIN = {
  { "^section '(.-)' is unreachable$", "nothing leads to @%s yet. Point an answer or a jump at it." },
  { "^section '(.-)' ends without rejoining$", "the story ends here for those who come to @%s. Add a jump if it should go on." },
  { "^gotos form a cycle at section '(.-)'$", "the jumps go round in a circle at @%s, and the story never ends." },
}
local function plain(msg, sectionLine)
  for _, p in ipairs(PLAIN) do
    local name = msg:match(p[1])
    if name then return sectionLine[name] or 0, p[2]:format(name) end
  end
  if msg == "story has no sendable line" then return 0, "There is nothing to say yet. Write a line before the first @section." end
  return 0, msg
end

-- One reading of a text: where the reader is, and what it has found so far.
local Reader = {}
Reader.__index = Reader

local function newReader()
  local main = { lines = {} }
  return setmetatable({
    result = {
      nodes = { main = main }, start = "main", background = nil, items = {}, errors = {}, warnings = {},
      stats = { say = 0, yell = 0, emote = 0, note = 0, anim = 0, sections = 0, choices = 0 },
    },
    node = main,              -- the section that lines go to
    mode = "lines",           -- lines | choice | closed
    nodeCount = 1,
    mainImplicit = true,      -- no "@main" has been written
    sectionLine = { main = 0 },
    refs = {},                -- every place that points at a section
    bgLines = {},
    -- choiceNode, choiceLine: the choice that still takes options
    -- inBg, bgSeen, bgCur: the background sheet
    -- base: the line with text just above, which a [Race] line can stand in for
  }, Reader)
end

function Reader:err(line, msg)
  local r = self.result
  r.errors[#r.errors + 1] = { line = line, msg = msg }
  r.items[#r.items + 1] = { line = line, kind = "error", text = msg, bytes = 0, parts = 1 }
end

function Reader:warn(line, msg)
  local warnings = self.result.warnings
  warnings[#warnings + 1] = { line = line, msg = msg }
end

function Reader:add(line, kind, fields)
  fields.line, fields.kind = line, kind
  fields.bytes = fields.bytes or (fields.text and #fields.text or 0)
  fields.parts = fields.parts or 1
  local items = self.result.items
  items[#items + 1] = fields
end

-- Sanitized, trimmed copy of user text; warns when something was removed.
function Reader:clean(n, raw)
  local c = ns.Story.Sanitize(raw)
  if c ~= raw then self:warn(n, "removed | or control characters") end
  return trim(c)
end

function Reader:refer(n, target)
  self.refs[#self.refs + 1] = { line = n, target = target }
end

function Reader:closeChoice()
  if not self.choiceNode then return end
  local n, max = #self.choiceNode.choice.options, ns.Story.MAX_OPTIONS
  if n < 2 or n > max then
    self:err(self.choiceLine, ("a choice needs 2-%d options (found %d)"):format(max, n))
  end
  self.choiceNode = nil
end

-- A line that is said, yelled or shown as an emote.
function Reader:speech(n, kind, raw)
  local S, stats = ns.Story, self.result.stats
  local t = self:clean(n, raw)
  if t == "" then
    return self:err(n, kind == "say" and "say: needs text" or "an emote needs text")
  end
  local parts = #S.Split(t, S.MAX_BYTES)
  self.base = { kind = kind, text = t }
  self.node.lines[#self.node.lines + 1] = self.base
  if parts > 1 then
    self:warn(n, ("long line: it will be sent as %d messages, one for each press"):format(parts))
  end
  stats[kind] = stats[kind] + 1
  self:add(n, kind, { text = t, parts = math.max(parts, 1) })
end

-- "[Dwarf] ...": told by dwarves instead of the line above, which is over.
function Reader:variant(n, over, keys, raw, unknown)
  local S, Voice = ns.Story, ns.Voice
  if #unknown > 0 then
    return self:err(n, "there is no race called " .. S.Sanitize(unknown[1]):sub(1, 30) .. ". Use " .. Voice.FormatSuits(Voice.RACES) .. ", Alliance or Horde.")
  elseif not over then
    return self:err(n, "put this right under the line it is told instead of")
  end
  self.base = over -- more can follow, also after a mistake
  local kind, inner = told(raw)
  if kind and kind ~= over.kind then
    return self:err(n, "the line above is " .. KIND_WORDS[over.kind] .. ", so this one must be too")
  end
  local t = self:clean(n, inner or raw)
  if t == "" then
    return self:err(n, "write what is told instead after the ]")
  elseif #t > S.MAX_BYTES then
    return self:err(n, ("too long for one race by %d: such a line is never split"):format(#t - S.MAX_BYTES))
  elseif #S.Split(over.text, S.MAX_BYTES) > 1 then
    return self:err(n, "the line above is too long to be told in another way. Make two lines of it.")
  end
  over.variants = over.variants or {}
  for _, key in ipairs(keys) do
    if over.variants[key] then
      return self:err(n, "there is already a line for " .. Voice.FormatSuits({ key }) .. " here")
    end
    over.variants[key] = t
  end
  local who = Voice.FormatSuits(keys)
  self:add(n, "variant", { text = who .. ": " .. t, who = who, keys = keys, bytes = #t })
end

-- The section that lines go to after "@name". One that cannot be used gets a node of its own, so
-- that its lines are still checked.
function Reader:open(n, name)
  local nodes, max = self.result.nodes, ns.Story.MAX_NODES
  local existing = nodes[name]
  if existing and name == "main" and self.mainImplicit and isEmptyNode(existing) then
    self.mainImplicit = false
    return existing
  end
  local node = { lines = {} }
  if existing then
    self:err(n, "section '@" .. name .. "' appears twice")
  elseif self.nodeCount >= max then
    if not self.tooMany then self:err(n, ("too many sections (max %d)"):format(max)) end
    self.tooMany = true
  else
    nodes[name] = node
    self.nodeCount = self.nodeCount + 1
    self.sectionLine[name] = n
  end
  return node
end

function Reader:section(n, line)
  self:closeChoice()
  self.inBg = false
  local name = line:match("^@([%w_%-]+)$")
  if not name then
    self:err(n, "'@...' is not a valid section name (letters, digits, - and _ only)")
    self.node, self.mode = { lines = {} }, "lines"
    return
  end
  name = name:lower()
  if name == "background" then
    if self.bgSeen then self:err(n, "section '@background' appears twice") end
    self.bgSeen, self.inBg, self.bgCur = true, true, nil
    self.result.background = self.result.background or {}
  else
    self.node, self.mode = self:open(n, name), "lines"
  end
  self:add(n, "section", { text = name })
end

function Reader:background(n, line)
  local h = line:match("^##%s*(.-)$")
  if not h then
    local t = self:clean(n, line)
    if not self.bgCur then
      self:err(n, "text in @background must come after a '## heading'")
    elseif t ~= "" then
      self.bgCur.text = self.bgCur.text == "" and t or (self.bgCur.text .. "\n" .. t)
      self:add(n, "body", { text = t })
    end
    return
  end
  h = self:clean(n, h)
  self.bgCur = { text = "" } -- also after a mistake: the text below belongs to it
  local over = #h - ns.Story.BG_HEADING_MAX
  if h == "" then
    self:err(n, "a '##' heading needs a name")
  elseif over > 0 then
    self:err(n, ("the heading is too long by %d"):format(over))
  else
    self.bgCur.heading = h
    self.bgLines[self.bgCur] = n
    local bg = self.result.background
    bg[#bg + 1] = self.bgCur
    self:add(n, "heading", { text = h })
  end
end

-- "-> Label @section" under a question. False when the line is something else, which ends the choice.
function Reader:option(n, line)
  local label, target = line:match(OPTION)
  if not label or label == "" then
    if line:sub(1, 2) ~= "->" then return false end
    self:err(n, "options look like '-> Label @section'")
    return true
  end
  local l, max = self:clean(n, label), ns.Story.LABEL_MAX
  target = target:lower()
  if l == "" then
    self:err(n, "an option needs a label")
  elseif #l > max then
    self:err(n, ("the answer is too long by %d"):format(#l - max))
  else
    local opts = self.choiceNode.choice.options
    opts[#opts + 1] = { label = l, target = target }
    self:refer(n, target)
    self:add(n, "option", { label = l, target = target })
  end
  return true
end

function Reader:note(n, raw)
  local t = self:clean(n, raw)
  if t == "" then return self:warn(n, "empty note was ignored") end
  self.node.lines[#self.node.lines + 1] = { kind = "note", text = t }
  self.result.stats.note = self.result.stats.note + 1
  self:add(n, "note", { text = t })
end

function Reader:question(n, raw)
  local p, max = self:clean(n, raw), ns.Story.PROMPT_MAX
  if p == "" then
    self:err(n, "a '?' choice needs a prompt")
  elseif #p > max then
    self:err(n, ("the question is too long by %d"):format(#p - max))
  end
  self.node.choice = { prompt = p, options = {} }
  self.mode, self.choiceNode, self.choiceLine = "choice", self.node, n
  self.result.stats.choices = self.result.stats.choices + 1
  self:add(n, "choice", { text = p })
end

-- "-> @section", outside a choice.
function Reader:jump(n, line)
  local label, target = line:match(OPTION)
  if not label then
    return self:err(n, "'->' lines look like '-> @section' or '-> Label @section'")
  elseif label ~= "" then
    return self:err(n, "stray option: '-> Label @section' must follow a '? prompt' line")
  end
  target = target:lower()
  self.node.next, self.mode = target, "closed"
  self:refer(n, target)
  self:add(n, "goto", { target = target })
end

-- "/bow". The slash words that take text have been tried before this.
function Reader:slash(n, line)
  local S = ns.Story
  local low = line:lower()
  if low == "/s" or low == "/y" or low == "/yell" or low == "/e" or low == "/me" then
    return self:err(n, line .. " needs text after it")
  end
  local word = line:match("^/(%a+)$")
  local token = word and S.AnimToken(word)
  if token then
    self.node.lines[#self.node.lines + 1] = { kind = "anim", token = token }
    self.result.stats.anim = self.result.stats.anim + 1
    self:add(n, "anim", { token = token })
  elseif word then
    self:err(n, "/" .. S.Sanitize(word):sub(1, 30) .. " is not a storyteller animation. " .. ANIM_HELP)
  else
    local w = S.Sanitize(line:match("^/(%S*)") or ""):sub(1, 30)
    self:err(n, "/" .. w .. " does not work here. Write the words alone to say them, or *stars around them* for an emote.")
  end
end

-- One line that is not empty. The order matters: what is tried first wins.
function Reader:line(n, line)
  local over = self.base
  self.base = nil
  local first = line:sub(1, 1)
  if first == "@" then return self:section(n, line) end
  if self.inBg then return self:background(n, line) end
  if self.mode == "choice" then
    if self:option(n, line) then return end
    self:closeChoice()
    self.mode = "closed"
  end
  if self.mode == "closed" then
    return self:err(n, "unreachable: it comes after a question or a jump. Move it up, or start a new @section.")
  end

  local keys, forText, unknown = Parse.Variant(line)
  if keys then return self:variant(n, over, keys, forText, unknown) end
  local kind, words = told(line)
  if line:find("^%[[^%]]+%]") then
    self:warn(n, "said out loud, brackets and all. For one race only, write a name in them, such as [Dwarf] or [Horde].")
  end
  if kind then return self:speech(n, kind, words) end
  if first == "#" then return self:note(n, line:match("^#%s*(.*)$")) end
  if first == "?" then return self:question(n, line:match("^%?%s*(.*)$")) end
  if first == "/" then return self:slash(n, line) end
  if line:sub(1, 2) == "->" then return self:jump(n, line) end
  if first == "*" then
    self:warn(n, "said out loud, star and all. Put a * at the end too to make it an emote.")
  end
  self:speech(n, "say", line)
end

function Reader:read(text)
  local lineNo, content, max = 0, 0, ns.Story.MAX_LINES
  for raw in (text .. "\n"):gmatch("(.-)\n") do
    lineNo = lineNo + 1
    local line = trim(raw)
    if line ~= "" then
      content = content + 1
      if content > max then
        self:err(lineNo, ("too many lines (max %d)"):format(max))
        break
      end
      self:line(lineNo, line)
    end
  end
  self:closeChoice()
end

-- What can only be seen when all of the text has been read.
function Reader:checkWhole()
  local result, nodes = self.result, self.result.nodes
  if self.bgSeen and #result.background == 0 then
    self:err(0, "@background needs at least one '## heading'")
    result.background = nil
  end
  for _, sec in ipairs(result.background or {}) do
    if sec.text == "" then
      self:err(self.bgLines[sec] or 0, "background section '" .. sec.heading .. "' has no text")
    end
  end
  for _, name in ipairs(ns.Story.SortedNodeNames(result)) do
    if isEmptyNode(nodes[name]) then
      self:warn(self.sectionLine[name] or 0, "section '@" .. name .. "' is empty and ends the story")
    end
  end
  result.stats.sections = self.nodeCount
  for _, ref in ipairs(self.refs) do
    if not nodes[ref.target] then
      result.errors[#result.errors + 1] = { line = ref.line, msg = "there is no section @" .. ref.target .. ". " .. haveSections(nodes) }
    end
  end
end

-- The same check as every story goes through. It knows no lines, so its words are translated.
function Reader:checkGraph()
  local S, errors = ns.Story, self.result.errors
  local _, verrs, vwarns = S.Validate(buildStory(self.result, "u:preview", "preview", 0))
  for _, m in ipairs(verrs) do
    local line, msg = plain(m, self.sectionLine)
    msg = S.Sanitize(msg)
    if line == 0 then self:err(0, msg) else errors[#errors + 1] = { line = line, msg = msg } end
  end
  for _, m in ipairs(vwarns) do
    if not m:find(S.LONG_TEXT) then -- said at the line already
      local line, msg = plain(m, self.sectionLine)
      self:warn(line, S.Sanitize(msg))
    end
  end
end

function Parse.Run(text)
  local reader = newReader()
  local result, max = reader.result, ns.Story.MAX_SOURCE_BYTES
  if type(text) ~= "string" then text = "" end
  if #text > max then
    reader:err(0, ("The story is too long (%d of %d)."):format(#text, max))
    return result
  end
  reader:read((text:gsub("^\239\187\191", ""):gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\t", " ")))
  reader:checkWhole()
  if #result.errors == 0 then reader:checkGraph() end
  return result
end

local STORY_LINES = { say = true, yell = true, emote = true, note = true, anim = true }

-- The line of the text where a line of the story is written: number src in that section, or the
-- question of the section when src is nil. nil when the text has no such line.
function Parse.LineOf(result, section, src)
  local current, count = "main", 0
  for _, it in ipairs(result.items) do
    if it.kind == "section" then
      current = it.text
    elseif current == section then
      if STORY_LINES[it.kind] then count = count + 1 end
      if src and count == src or not src and it.kind == "choice" then return it.line end
    end
  end
  return nil
end

-- Builds the playable story for a saved record; nil plus error strings when it does not parse.
function Parse.ToStory(record)
  if type(record) ~= "table" or type(record.id) ~= "string"
    or type(record.title) ~= "string" or type(record.source) ~= "string" then
    return nil, { "saved story is malformed" }
  end
  local result = Parse.Run(record.source)
  if #result.errors > 0 then return nil, Parse.FormatErrors(result) end
  return buildStory(result, record.id, record.title, record.modified, record.meta)
end

-- ===== Serializer: story graph -> import markup =====

-- Say lines that would be read as something else by Parse.Run get an explicit "say: ".
local function sayLine(text)
  if text:find("^[/%*#@%?%-%[]") or text:find("^[Ss][Aa][Yy]:") then
    return "say: " .. text
  end
  return text
end

local function serializeNode(out, node, ctx)
  for _, line in ipairs(node.lines or {}) do
    if line.kind == "say" then
      out[#out + 1] = sayLine(ns.Voice.Resolve(line, ctx))
    elseif line.kind == "yell" then
      out[#out + 1] = "/yell " .. ns.Voice.Resolve(line, ctx)
    elseif line.kind == "emote" then
      out[#out + 1] = "/e " .. ns.Voice.Resolve(line, ctx)
    elseif line.kind == "note" then
      out[#out + 1] = "# " .. line.text
    elseif line.kind == "anim" then
      out[#out + 1] = "/" .. ns.Story.AnimWord(line.token)
    end
  end
  if node.choice then
    out[#out + 1] = "? " .. node.choice.prompt
    for _, o in ipairs(node.choice.options) do
      out[#out + 1] = "-> " .. o.label .. " @" .. o.target
    end
  elseif node.next then
    out[#out + 1] = "-> @" .. node.next
  end
end

-- Returns import markup for a story; race/faction variants are frozen to ctx (nil = base text).
function Parse.Serialize(story, ctx)
  local out = {}
  local start = story.start or "main"
  if story.nodes[start] then serializeNode(out, story.nodes[start], ctx) end
  for _, name in ipairs(ns.Story.SortedNodeNames(story)) do
    if name ~= start then
      out[#out + 1] = ""
      out[#out + 1] = "@" .. name
      serializeNode(out, story.nodes[name], ctx)
    end
  end
  if type(story.background) == "table" and #story.background > 0 then
    out[#out + 1] = ""
    out[#out + 1] = "@background"
    for _, sec in ipairs(story.background) do
      out[#out + 1] = "## " .. tostring(sec.heading)
      for l in (tostring(sec.text) .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" then out[#out + 1] = l end
      end
    end
  end
  return table.concat(out, "\n") .. "\n"
end
