local _, ns = ...
local Story = ns.Story
local trim = ns.Util.Trim

-- Whether a story is right: its shape, its lines and choices, its background sheet and what it is
-- about. Errors keep it out of the Library, warnings do not.

-- Optional background sheet limits.
Story.BG_MAX_SECTIONS = 20
Story.BG_MAX_BYTES = 20000
Story.BG_HEADING_MAX = 64

-- Validates story.background = { { heading, text }, ... }; appends "background: ..." errors.
local function validateBackground(bg, errors)
  local function err(msg) errors[#errors + 1] = "background: " .. msg end
  if type(bg) ~= "table" then return err("must be a table") end
  if #bg == 0 then return err("has no sections") end
  if #bg > Story.BG_MAX_SECTIONS then
    err("has " .. #bg .. " sections (max " .. Story.BG_MAX_SECTIONS .. ")")
  end
  local total = 0
  for i, sec in ipairs(bg) do
    local where = "background section " .. i .. ": "
    if type(sec) ~= "table" then
      errors[#errors + 1] = where .. "must be a table"
    else
      local h, t = sec.heading, sec.text
      if type(h) ~= "string" or h == "" then
        errors[#errors + 1] = where .. "needs a non-empty heading"
      elseif #h > Story.BG_HEADING_MAX then
        errors[#errors + 1] = where .. "heading over " .. Story.BG_HEADING_MAX .. " bytes"
      elseif h:find("[|%z\1-\31\127]") then
        errors[#errors + 1] = where .. "heading contains '|' or control byte"
      else
        total = total + #h
      end
      if type(t) ~= "string" or t == "" then
        errors[#errors + 1] = where .. "needs non-empty text"
      elseif t:find("|", 1, true) then
        errors[#errors + 1] = where .. "text contains '|' escape character"
      elseif t:find("[%z\1-\9\11-\31\127]") then
        errors[#errors + 1] = where .. "text contains control byte"
      else
        total = total + #t
      end
    end
  end
  if total > Story.BG_MAX_BYTES then
    err("is " .. total .. " bytes (max " .. Story.BG_MAX_BYTES .. ")")
  end
end

local BAD_BYTES = "[|%z\1-\31\127]"

local function badText(s, max)
  return type(s) ~= "string" or s == "" or #s > max or s:find(BAD_BYTES) ~= nil
end

-- What the warning for a line that must be split looks like. The parser has its own words for it.
Story.LONG_TEXT = "text is %d+ bytes %(over"

local function validateVariants(line, where, errors)
  if not Story.IsSpoken(line.kind) then
    errors[#errors + 1] = where .. "variants only allowed on say/yell/emote lines"
    return
  elseif type(line.variants) ~= "table" then
    errors[#errors + 1] = where .. "variants must be a table"
    return
  end
  -- Every voice must resolve to the same number of chat rows as the base text, or a
  -- saved row index would land on a different line after a voice change.
  local text = line.text
  local whole = type(text) == "string" and text ~= "" and not text:find(BAD_BYTES)
  local parts = whole and #Story.Split(text, Story.MAX_BYTES)
  local found = {}
  for key, v in pairs(line.variants) do
    if type(key) ~= "string" or not (ns.Voice and ns.Voice.IsVariantKey(key)) then
      found[#found + 1] = where .. "unknown variant key " .. Story.Sanitize(tostring(key))
    elseif badText(v, Story.MAX_BYTES) then
      found[#found + 1] = where .. "variant '" .. key .. "' must be 1-" .. Story.MAX_BYTES .. " bytes without '|' or control bytes"
    elseif parts and #Story.Split(v, Story.MAX_BYTES) ~= parts then
      found[#found + 1] = where .. "variant '" .. key .. "' splits into a different number of rows than the base text"
    end
  end
  table.sort(found)
  for _, e in ipairs(found) do errors[#errors + 1] = e end
end

-- What is said or done in words: shown as it is, so it may hold nothing the client would read as code.
local function validateText(line, where, errors, warnings)
  local text = line.text
  if type(text) ~= "string" or text == "" then
    errors[#errors + 1] = where .. line.kind .. " needs non-empty text"
  elseif text:find("|", 1, true) then
    errors[#errors + 1] = where .. "text contains '|' escape character"
  elseif text:find("[%z\1-\31\127]") then
    errors[#errors + 1] = where .. "text contains control byte"
  elseif #text > Story.MAX_BYTES then
    warnings[#warnings + 1] = where .. "text is " .. #text .. " bytes (over " .. Story.MAX_BYTES .. ")"
  end
end

local function validateLines(lines, errors, warnings, prefix)
  for i, line in ipairs(lines) do
    local where = prefix .. "line " .. i .. ": "
    if type(line) ~= "table" or not Story.KINDS[line.kind] then
      errors[#errors + 1] = where .. "unknown kind " .. tostring(type(line) == "table" and line.kind or line)
    elseif line.kind == "anim" then
      if not Story.IsAnimToken(line.token) then
        errors[#errors + 1] = where .. "anim token not in whitelist: " .. tostring(line.token)
      end
      if line.text ~= nil then
        errors[#errors + 1] = where .. "anim line must not carry text"
      end
    else
      validateText(line, where, errors, warnings)
    end
    if type(line) == "table" and line.variants ~= nil then validateVariants(line, where, errors) end
  end
end

Story.TONES = { "eerie", "tragic", "heroic", "humorous", "mythic" }
Story.TONE_SET = {}
for _, t in ipairs(Story.TONES) do Story.TONE_SET[t] = true end
Story.FACTIONS = { "Alliance", "Horde", "Neutral" }
Story.FACTION_SET = {}
for _, f in ipairs(Story.FACTIONS) do Story.FACTION_SET[f] = true end
Story.META_LIMITS = { zones = 4, tags = 8, suits = 6, str = 40, summary = 200, author = 40 }

local function validSuit(k)
  return type(k) == "string" and ns.Voice ~= nil and ns.Voice.IsSuitsKey(k)
end

-- Not given, or one of the words in the set.
local function noneOrIn(set, v)
  return v == nil or (type(v) == "string" and set[v] == true)
end

local function validateMetaList(key, list, e)
  local L = Story.META_LIMITS
  if type(list) ~= "table" then return e(key .. " must be a list") end
  local n = 0
  for _ in pairs(list) do n = n + 1 end
  if n > L[key] or #list ~= n then return e(key .. " must be a list of at most " .. L[key] .. " entries") end
  for _, v in ipairs(list) do
    if badText(v, L.str) then
      e(key .. " entries must be 1-" .. L.str .. " bytes without '|' or control bytes")
    elseif key == "suits" and not validSuit(v) then
      e("unknown suits entry " .. Story.Sanitize(v))
    end
  end
end

-- Validates a story.meta table. Unknown keys (starter, own, lang...) are ignored.
function Story.ValidateMeta(meta, errors)
  local L = Story.META_LIMITS
  if type(meta) ~= "table" then
    errors[#errors + 1] = "meta: must be a table"
    return
  end
  local function e(msg) errors[#errors + 1] = "meta: " .. msg end
  if not noneOrIn(Story.TONE_SET, meta.tone) then
    e("tone must be one of " .. table.concat(Story.TONES, ", "))
  end
  if not noneOrIn(Story.FACTION_SET, meta.faction) then
    e("faction must be one of " .. table.concat(Story.FACTIONS, ", "))
  end
  if meta.author ~= nil and badText(meta.author, L.author) then
    e("author must be 1-" .. L.author .. " bytes without '|' or control bytes")
  end
  if meta.summary ~= nil and badText(meta.summary, L.summary) then
    e("summary must be 1-" .. L.summary .. " bytes without '|' or control bytes")
  end
  if meta.lang ~= nil and type(meta.lang) ~= "string" then e("lang must be a string") end
  for _, key in ipairs({ "zones", "tags", "suits" }) do
    if meta[key] ~= nil then validateMetaList(key, meta[key], e) end
  end
end

-- Cleans untrusted metadata (own stories): drops bad entries, never errors.
-- Returns { zones, tone, faction, tags, suits, summary } with only the non-empty fields, or nil.
function Story.CleanMeta(raw)
  if type(raw) ~= "table" then return nil end
  local L = Story.META_LIMITS
  local out, any = {}, false
  local function strings(list, max, fold, accept)
    local res, seen = {}, {}
    if type(list) ~= "table" then return res end
    for _, v in ipairs(list) do
      if #res >= max then break end
      if type(v) == "string" then
        v = trim(v)
        if fold then v = v:lower() end
        if not badText(v, L.str) and not seen[v] and (not accept or accept(v)) then
          seen[v] = true
          res[#res + 1] = v
        end
      end
    end
    return res
  end
  local zones = strings(raw.zones, L.zones)
  if #zones > 0 then out.zones = zones; any = true end
  local tags = strings(raw.tags, L.tags, true)
  if #tags > 0 then out.tags = tags; any = true end
  local suits = strings(raw.suits, L.suits, false, validSuit)
  if #suits > 0 then out.suits = suits; any = true end
  if type(raw.tone) == "string" then
    local t = trim(raw.tone):lower()
    if Story.TONE_SET[t] then out.tone = t; any = true end
  end
  if type(raw.faction) == "string" then
    local f = trim(raw.faction):lower()
    for _, canon in ipairs(Story.FACTIONS) do
      if canon:lower() == f then out.faction = canon; any = true end
    end
  end
  if type(raw.summary) == "string" then
    local s = trim(ns.Util.CutBytes(trim(Story.Sanitize(raw.summary)), L.summary))
    if s ~= "" then out.summary = s; any = true end
  end
  if not any then return nil end
  return out
end

local function validateChoice(choice, where, nodes, errors)
  if type(choice) ~= "table" then
    errors[#errors + 1] = where .. "choice must be a table"
    return
  end
  if badText(choice.prompt, Story.PROMPT_MAX) then
    errors[#errors + 1] = where .. "choice prompt must be 1-" .. Story.PROMPT_MAX .. " bytes without '|' or control bytes"
  end
  local opts = choice.options
  if type(opts) ~= "table" or #opts < 2 or #opts > Story.MAX_OPTIONS then
    errors[#errors + 1] = where .. "choice needs 2-" .. Story.MAX_OPTIONS .. " options"
    return
  end
  for k, opt in ipairs(opts) do
    local ow = where .. "option " .. k .. ": "
    if type(opt) ~= "table" then
      errors[#errors + 1] = ow .. "must be a table"
    else
      if badText(opt.label, Story.LABEL_MAX) then
        errors[#errors + 1] = ow .. "label must be 1-" .. Story.LABEL_MAX .. " bytes without '|' or control bytes"
      end
      if type(opt.target) ~= "string" or type(nodes[opt.target]) ~= "table" then
        errors[#errors + 1] = ow .. "points at missing section '" .. Story.Sanitize(tostring(opt.target)) .. "'"
      end
    end
  end
end

-- What must be right before the rest can be looked at at all. Returns what is wrong, or nil.
local function validateShape(story)
  if type(story) ~= "table" then return "story is not a table" end
  if type(story.id) ~= "string" or story.id == "" then return "missing id" end
  if story.schema ~= Story.SCHEMA then return "unsupported schema " .. tostring(story.schema) end
  if type(story.title) ~= "string" then return "missing title" end
  if type(story.start) ~= "string" then return "missing start" end
  local node = type(story.nodes) == "table" and story.nodes[story.start]
  if type(node) ~= "table" or type(node.lines) ~= "table" then
    return "start node '" .. story.start .. "' missing or has no lines"
  end
end

local function validateNode(story, name, errors, warnings)
  local nodes = story.nodes
  local n, where = nodes[name], "section '" .. name .. "' "
  if type(n) ~= "table" or type(n.lines) ~= "table" then
    errors[#errors + 1] = where .. "missing or has no lines"
    return
  end
  validateLines(n.lines, errors, warnings, name == story.start and "" or where)
  if n.choice ~= nil and n.next ~= nil then
    errors[#errors + 1] = where .. "has both a choice and a goto"
  end
  if n.choice ~= nil then validateChoice(n.choice, where, nodes, errors) end
  if n.next ~= nil and (type(n.next) ~= "string" or type(nodes[n.next]) ~= "table") then
    errors[#errors + 1] = where .. "goto points at missing section '" .. Story.Sanitize(tostring(n.next)) .. "'"
  end
end

-- Circles of gotos alone never end. Circles through a choice are allowed.
local function validateCycles(nodes, names, errors)
  local done = {}
  for _, name in ipairs(names) do
    local onPath, cur = {}, name
    while type(cur) == "string" and not done[cur] and type(nodes[cur]) == "table" do
      if onPath[cur] then
        errors[#errors + 1] = "gotos form a cycle at section '" .. cur .. "'"
        break
      end
      onPath[cur] = true
      if nodes[cur].choice ~= nil then break end
      cur = nodes[cur].next
    end
    for k in pairs(onPath) do done[k] = true end
  end
end

-- The sections that can be reached from the start: { [name] = true }.
local function reachable(story)
  local nodes = story.nodes
  local reached, queue = { [story.start] = true }, { story.start }
  local function visit(t)
    if type(t) == "string" and type(nodes[t]) == "table" and not reached[t] then
      reached[t] = true
      queue[#queue + 1] = t
    end
  end
  local i = 1
  while queue[i] do
    local n = nodes[queue[i]]
    i = i + 1
    if type(n.choice) == "table" and type(n.choice.options) == "table" then
      for _, opt in ipairs(n.choice.options) do
        if type(opt) == "table" then visit(opt.target) end
      end
    end
    visit(n.next)
  end
  return reached
end

-- Something to say, nothing out of reach, and one common end when branches are meant to meet.
local function validateReach(story, names, errors, warnings)
  local reached = reachable(story)
  local sendable, anyNext, terminals = false, false, {}
  for _, name in ipairs(names) do
    local n = story.nodes[name]
    local ok = type(n) == "table" and type(n.lines) == "table"
    if ok and not reached[name] then
      warnings[#warnings + 1] = "section '" .. name .. "' is unreachable"
    elseif ok then
      for _, line in ipairs(n.lines) do
        if type(line) == "table" and Story.IsSendable(line.kind) then sendable = true; break end
      end
      if n.next ~= nil then anyNext = true end
      if n.choice == nil and n.next == nil then terminals[#terminals + 1] = name end
    end
  end
  if not sendable then errors[#errors + 1] = "story has no sendable line" end
  if anyNext then
    for i = 2, #terminals do
      warnings[#warnings + 1] = "section '" .. terminals[i] .. "' ends without rejoining"
    end
  end
end

-- Returns true or false, the errors and the warnings.
function Story.Validate(story)
  local broken = validateShape(story)
  if broken then return false, { broken }, {} end
  local errors, warnings = {}, {}
  for k in pairs(story.nodes) do
    if type(k) ~= "string" then
      errors[#errors + 1] = "section name must be a string: " .. tostring(k)
    end
  end
  local names = Story.SortedNodeNames(story)
  if #names > Story.MAX_NODES then
    errors[#errors + 1] = "too many sections (" .. #names .. ", max " .. Story.MAX_NODES .. ")"
  end
  for _, name in ipairs(names) do validateNode(story, name, errors, warnings) end
  if story.background ~= nil then validateBackground(story.background, errors) end
  if story.meta ~= nil then Story.ValidateMeta(story.meta, errors) end
  validateCycles(story.nodes, names, errors)
  validateReach(story, names, errors, warnings)
  return #errors == 0, errors, warnings
end
