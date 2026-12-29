local _, ns = ...

-- Markup parser (pure Lua, no WoW API): pasted text -> story graph + preview items +
-- line-numbered errors and warnings. See CONTEXT D-01..D-08, D-17 for the grammar.
local Parse = {}
ns.Parse = Parse

local OPTION = "^%->%s*(.-)%s*@([%w_%-]+)$"

local trim = ns.Util.Trim

local function buildStory(result, id, title, rev, rawMeta)
  local meta = { own = true }
  local clean = ns.Story.CleanMeta(rawMeta)
  if clean then
    for _, k in ipairs({ "zones", "tone", "faction", "tags", "suits" }) do meta[k] = clean[k] end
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

function Parse.Run(text)
  local S = ns.Story
  local result = {
    nodes = {}, start = "main", background = nil, items = {}, errors = {}, warnings = {},
    stats = { say = 0, yell = 0, emote = 0, note = 0, anim = 0, sections = 0, choices = 0 },
  }
  local nodes, items, stats = result.nodes, result.items, result.stats
  if type(text) ~= "string" then text = "" end

  local function err(line, msg)
    result.errors[#result.errors + 1] = { line = line, msg = msg }
    items[#items + 1] = { line = line, kind = "error", text = msg, bytes = 0, parts = 1 }
  end
  local function warn(line, msg)
    result.warnings[#result.warnings + 1] = { line = line, msg = msg }
  end
  local function add(line, kind, fields)
    fields.line, fields.kind = line, kind
    fields.bytes = fields.bytes or (fields.text and #fields.text or 0)
    fields.parts = fields.parts or 1
    items[#items + 1] = fields
  end

  if #text > S.MAX_SOURCE_BYTES then
    err(0, ("The story is too long (%d bytes; the limit is %d)."):format(#text, S.MAX_SOURCE_BYTES))
    return result
  end

  text = text:gsub("^\239\187\191", ""):gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\t", " ")

  -- Sanitized, trimmed copy of user text; warns once per line when something was removed.
  local function clean(n, raw)
    local c = S.Sanitize(raw)
    if c ~= raw then warn(n, "removed | or control characters") end
    return trim(c)
  end

  nodes.main = { lines = {} }
  local sectionLine = { main = 0 }
  local node, mode = nodes.main, "lines" -- mode: lines | choice | closed
  local nodeCount, tooMany = 1, false
  local mainImplicit = true
  local choiceNode, choiceLine
  local inBg, bgSeen, bgCur = false, false, nil
  local bgLines = {}
  local refs = {} -- every place that points at a section
  local base -- the line with text just above, which a [Race] line can stand in for

  local function closeChoice()
    if choiceNode then
      local n = #choiceNode.choice.options
      if n < 2 or n > S.MAX_OPTIONS then
        err(choiceLine, ("a choice needs 2-%d options (found %d)"):format(S.MAX_OPTIONS, n))
      end
      choiceNode = nil
    end
  end

  local function speech(n, kind, raw)
    local t = clean(n, raw)
    if t == "" then
      err(n, kind == "say" and "say: needs text" or "an emote needs text")
      return
    end
    local parts = #S.Split(t, S.MAX_BYTES)
    base = { kind = kind, text = t }
    node.lines[#node.lines + 1] = base
    if parts > 1 then
      warn(n, ("%d bytes: will be sent as %d messages (%d max each)"):format(#t, parts, S.MAX_BYTES))
    end
    stats[kind] = stats[kind] + 1
    add(n, kind, { text = t, parts = math.max(parts, 1) })
  end

  local function variant(n, over, keys, raw, unknown)
    if #unknown > 0 then
      return err(n, "there is no race called " .. S.Sanitize(unknown[1]):sub(1, 30) .. ". Use " .. ns.Voice.FormatSuits(ns.Voice.RACES) .. ", Alliance or Horde.")
    elseif not over then
      return err(n, "put this right under the line it is told instead of")
    end
    base = over -- more can follow, also after a mistake
    local kind, inner = told(raw)
    if kind and kind ~= over.kind then
      return err(n, "the line above is " .. KIND_WORDS[over.kind] .. ", so this one must be too")
    end
    local t = clean(n, inner or raw)
    if t == "" then
      return err(n, "write what is told instead after the ]")
    elseif #t > S.MAX_BYTES then
      return err(n, ("%d bytes: a line for one race can have %d"):format(#t, S.MAX_BYTES))
    elseif #S.Split(over.text, S.MAX_BYTES) > 1 then
      return err(n, "the line above is too long to be told in another way. Make two lines of it.")
    end
    over.variants = over.variants or {}
    for _, key in ipairs(keys) do
      if over.variants[key] then
        return err(n, "there is already a line for " .. ns.Voice.FormatSuits({ key }) .. " here")
      end
      over.variants[key] = t
    end
    local who = ns.Voice.FormatSuits(keys)
    add(n, "variant", { text = who .. ": " .. t, who = who, keys = keys, bytes = #t })
  end

  local function handle(n, line)
    local over = base
    base = nil
    -- (a) section headers
    if line:sub(1, 1) == "@" then
      closeChoice()
      inBg = false
      local name = line:match("^@([%w_%-]+)$")
      if not name then
        err(n, "'@...' is not a valid section name (letters, digits, - and _ only)")
        node, mode = { lines = {} }, "lines"
        return
      end
      name = name:lower()
      if name == "background" then
        if bgSeen then err(n, "section '@background' appears twice") end
        bgSeen, inBg, bgCur = true, true, nil
        result.background = result.background or {}
        add(n, "section", { text = "background" })
        return
      end
      local existing = nodes[name]
      if existing then
        if name == "main" and mainImplicit and isEmptyNode(existing) then
          mainImplicit = false
          node = existing
        else
          err(n, "section '@" .. name .. "' appears twice")
          node = { lines = {} }
        end
      elseif nodeCount >= S.MAX_NODES then
        if not tooMany then
          err(n, ("too many sections (max %d)"):format(S.MAX_NODES))
          tooMany = true
        end
        node = { lines = {} }
      else
        node = { lines = {} }
        nodes[name] = node
        nodeCount = nodeCount + 1
        sectionLine[name] = n
      end
      mode = "lines"
      add(n, "section", { text = name })
      return
    end

    -- (b) background sheet
    if inBg then
      local h = line:match("^##%s*(.-)$")
      if h ~= nil then
        h = clean(n, h)
        if h == "" then
          err(n, "a '##' heading needs a name")
          bgCur = { text = "" }
        elseif #h > ns.Story.BG_HEADING_MAX then
          err(n, "heading is over " .. ns.Story.BG_HEADING_MAX .. " bytes")
          bgCur = { text = "" }
        else
          bgCur = { heading = h, text = "" }
          bgLines[bgCur] = n
          result.background[#result.background + 1] = bgCur
          add(n, "heading", { text = h })
        end
      else
        local t = clean(n, line)
        if not bgCur then
          err(n, "text in @background must come after a '## heading'")
        elseif t ~= "" then
          bgCur.text = bgCur.text == "" and t or (bgCur.text .. "\n" .. t)
          add(n, "body", { text = t })
        end
      end
      return
    end

    -- (c) options of an open choice
    if mode == "choice" then
      local label, target = line:match(OPTION)
      if label and label ~= "" then
        local l = clean(n, label)
        if l == "" then
          err(n, "an option needs a label")
        elseif #l > S.LABEL_MAX then
          err(n, ("option label is %d bytes (max %d)"):format(#l, S.LABEL_MAX))
        else
          local opts = choiceNode.choice.options
          opts[#opts + 1] = { label = l, target = target:lower() }
          refs[#refs + 1] = { line = n, target = target:lower() }
          add(n, "option", { label = l, target = target:lower() })
        end
        return
      elseif line:sub(1, 2) == "->" then
        err(n, "options look like '-> Label @section'")
        return
      end
      closeChoice()
      mode = "closed"
    end
    if mode == "closed" then
      err(n, "unreachable: it comes after a question or a jump. Move it up, or start a new @section.")
      return
    end

    -- (d) a line for one race or faction, told instead of the one above
    local keys, forText, unknown = Parse.Variant(line)
    if keys then return variant(n, over, keys, forText, unknown) end
    if line:find("^%[[^%]]+%]") then
      warn(n, "said out loud, brackets and all. For one race only, write a name in them, such as [Dwarf] or [Horde].")
    end

    -- (e) say, yell and emote
    local kind, words = told(line)
    if kind then return speech(n, kind, words) end
    local low = line:lower()
    if low == "/s" or low == "/y" or low == "/yell" or low == "/e" or low == "/me" then
      err(n, line .. " needs text after it")
      return
    end

    -- (f) note
    local noteText = line:match("^#%s*(.*)$")
    if noteText then
      local t = clean(n, noteText)
      if t == "" then
        warn(n, "empty note was ignored")
      else
        node.lines[#node.lines + 1] = { kind = "note", text = t }
        stats.note = stats.note + 1
        add(n, "note", { text = t })
      end
      return
    end

    -- (g) choice prompt
    local prompt = line:match("^%?%s*(.*)$")
    if prompt then
      local p = clean(n, prompt)
      if p == "" then
        err(n, "a '?' choice needs a prompt")
      elseif #p > S.PROMPT_MAX then
        err(n, ("choice prompt is %d bytes (max %d)"):format(#p, S.PROMPT_MAX))
      end
      node.choice = { prompt = p, options = {} }
      mode, choiceNode, choiceLine = "choice", node, n
      stats.choices = stats.choices + 1
      add(n, "choice", { text = p })
      return
    end

    -- (h) goto / stray option
    if line:sub(1, 2) == "->" then
      local label, target = line:match(OPTION)
      if label == nil then
        err(n, "'->' lines look like '-> @section' or '-> Label @section'")
      elseif label == "" then
        node.next = target:lower()
        refs[#refs + 1] = { line = n, target = target:lower() }
        mode = "closed"
        add(n, "goto", { target = target:lower() })
      else
        err(n, "stray option: '-> Label @section' must follow a '? prompt' line")
      end
      return
    end

    -- (i) animations and other slash lines
    if line:sub(1, 1) == "/" then
      local word = line:match("^/(%a+)$")
      local token = word and S.AnimToken(word)
      if token then
        node.lines[#node.lines + 1] = { kind = "anim", token = token }
        stats.anim = stats.anim + 1
        add(n, "anim", { token = token })
      elseif word then
        err(n, "/" .. S.Sanitize(word):sub(1, 30) .. " is not a storyteller animation. " .. ANIM_HELP)
      else
        local w = S.Sanitize(line:match("^/(%S*)") or ""):sub(1, 30)
        err(n, "/" .. w .. " does not work here. Write the words alone to say them, or *stars around them* for an emote.")
      end
      return
    end

    -- (j) plain say
    if line:sub(1, 1) == "*" then
      warn(n, "said out loud, star and all. Put a * at the end too to make it an emote.")
    end
    speech(n, "say", line)
  end

  local lineNo, content = 0, 0
  for raw in (text .. "\n"):gmatch("(.-)\n") do
    lineNo = lineNo + 1
    local line = trim(raw)
    if line ~= "" then
      content = content + 1
      if content > S.MAX_LINES then
        err(lineNo, ("too many lines (max %d)"):format(S.MAX_LINES))
        break
      end
      handle(lineNo, line)
    end
  end
  closeChoice()

  if bgSeen then
    local bg = result.background or {}
    if #bg == 0 then
      err(0, "@background needs at least one '## heading'")
      result.background = nil
    else
      for _, sec in ipairs(bg) do
        if sec.text == "" then
          err(bgLines[sec] or 0, "background section '" .. sec.heading .. "' has no text")
        end
      end
    end
  end

  for _, name in ipairs(S.SortedNodeNames({ nodes = nodes })) do
    if isEmptyNode(nodes[name]) then
      warn(sectionLine[name] or 0, "section '@" .. name .. "' is empty and ends the story")
    end
  end
  stats.sections = nodeCount

  for _, ref in ipairs(refs) do
    if not nodes[ref.target] then
      result.errors[#result.errors + 1] = { line = ref.line, msg = "there is no section @" .. ref.target .. ". " .. haveSections(nodes) }
    end
  end

  if #result.errors == 0 then
    local _, verrs, vwarns = S.Validate(buildStory(result, "u:preview", "preview", 0))
    for _, m in ipairs(verrs) do
      local line, msg = plain(m, sectionLine)
      if line == 0 then err(0, S.Sanitize(msg)) else result.errors[#result.errors + 1] = { line = line, msg = S.Sanitize(msg) } end
    end
    for _, m in ipairs(vwarns) do
      if not m:find("text is %d+ bytes %(over") then
        local line, msg = plain(m, sectionLine)
        warn(line, S.Sanitize(msg))
      end
    end
  end
  return result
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

-- ===== Serializer (D-21..D-23): story graph -> import markup =====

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

-- The metadata fields of a story (cleaned); used to fill the import fields.
function Parse.MetaFields(meta)
  return ns.Story.CleanMeta(meta)
end
