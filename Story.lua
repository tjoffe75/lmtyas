local _, ns = ...

-- Story data model (schema 1): a node graph; Phase 1 plays the linear lines of the start node.
local Story = {}
ns.Story = Story
ns.Library = ns.Library or {}
ns.DEFAULT_STORY_ID = "b:starter"

Story.SCHEMA = 1
Story.MAX_BYTES = 255
Story.KINDS = { say = true, emote = true, anim = true, note = true }

-- Whitelisted animation tokens (D-07) with friendly display names (D-08).
Story.ANIM_TOKENS = { "TALK", "BOW", "WAVE", "LAUGH", "POINT", "SIT", "STAND", "KNEEL", "CRY", "SHY", "SALUTE", "APPLAUD" }
Story.ANIM_NAMES = {
  TALK = "Talk", BOW = "Bow", WAVE = "Wave", LAUGH = "Laugh", POINT = "Point", SIT = "Sit",
  STAND = "Stand", KNEEL = "Kneel", CRY = "Cry", SHY = "Shy", SALUTE = "Salute", APPLAUD = "Applaud",
}

local BADGES = { say = "SAY", emote = "EMOTE", anim = "ANIM", note = "NOTE" }

local function isToken(token)
  for _, t in ipairs(Story.ANIM_TOKENS) do
    if t == token then return true end
  end
  return false
end

-- Removes "|" (FontString escape introducer) and control bytes.
function Story.Sanitize(text)
  return (tostring(text):gsub("[|%z\1-\31\127]", ""))
end

Story.BYTE_WARN = 200

-- Optional background sheet limits (D-14, T-02-10).
Story.BG_MAX_SECTIONS = 20
Story.BG_MAX_BYTES = 20000
local BG_HEADING_MAX = 64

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
      elseif #h > BG_HEADING_MAX then
        errors[#errors + 1] = where .. "heading over " .. BG_HEADING_MAX .. " bytes"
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

local SENDABLE = { say = true, emote = true, anim = true }
function Story.IsSendable(kind)
  return SENDABLE[kind] == true
end

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function isContinuation(b)
  return b ~= nil and b >= 0x80 and b <= 0xBF
end

-- Splits text into parts of at most max bytes (D-21). Sanitizes first, cuts on the last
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

function Story.Validate(story)
  local errors, warnings = {}, {}
  local function fail(msg) errors[#errors + 1] = msg; return false, errors, warnings end

  if type(story) ~= "table" then return fail("story is not a table") end
  if type(story.id) ~= "string" or story.id == "" then return fail("missing id") end
  if story.schema ~= Story.SCHEMA then return fail("unsupported schema " .. tostring(story.schema)) end
  if type(story.title) ~= "string" then return fail("missing title") end
  if type(story.start) ~= "string" then return fail("missing start") end
  local node = type(story.nodes) == "table" and story.nodes[story.start]
  if type(node) ~= "table" or type(node.lines) ~= "table" then
    return fail("start node '" .. story.start .. "' missing or has no lines")
  end

  for i, line in ipairs(node.lines) do
    local where = "line " .. i .. ": "
    if type(line) ~= "table" or not Story.KINDS[line.kind] then
      errors[#errors + 1] = where .. "unknown kind " .. tostring(type(line) == "table" and line.kind or line)
    elseif line.kind == "anim" then
      if not isToken(line.token) then
        errors[#errors + 1] = where .. "anim token not in whitelist: " .. tostring(line.token)
      end
      if line.text ~= nil then
        errors[#errors + 1] = where .. "anim line must not carry text"
      end
    else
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
  end

  if story.background ~= nil then validateBackground(story.background, errors) end

  local sendable = false
  for _, line in ipairs(node.lines) do
    if type(line) == "table" and Story.IsSendable(line.kind) then sendable = true; break end
  end
  if not sendable then
    errors[#errors + 1] = "story has no sendable line"
  end

  return #errors == 0, errors, warnings
end

function Story.Register(story)
  local ok, errors = Story.Validate(story)
  if not ok then
    local id = type(story) == "table" and tostring(story.id) or "?"
    print("lmtyas: story " .. id .. " was not loaded: " .. errors[1])
    return false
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

function Story.BadgeFor(kind)
  return BADGES[kind]
end

-- Flattens the start node into playlist rows: over-long say/emote lines become split rows
-- (one press each, D-21); notes are rows too (never sent). Text is sanitized (T-02-01).
function Story.BuildPlaylist(story)
  local rows = {}
  for src, line in ipairs(Story.LinearLines(story)) do
    if line.kind == "anim" then
      rows[#rows + 1] = { kind = "anim", token = line.token, src = src, part = 1, parts = 1, split = false, bytes = 0 }
    elseif line.kind == "note" then
      local text = Story.Sanitize(line.text or "")
      rows[#rows + 1] = { kind = "note", text = text, src = src, part = 1, parts = 1, split = false, bytes = #text }
    else
      local parts = Story.Split(line.text or "", Story.MAX_BYTES)
      for i, text in ipairs(parts) do
        rows[#rows + 1] = {
          kind = line.kind, text = text, src = src, part = i, parts = #parts,
          split = #parts > 1, bytes = #text,
        }
      end
    end
  end
  return rows
end

-- Byte counter level for a row: nil | "warn" | "split" | "over" plus a plain ASCII label (D-08).
function Story.ByteFlag(row, text)
  if row.kind ~= "say" and row.kind ~= "emote" then return nil end
  text = text or row.text or ""
  local n = #text
  if row.split then
    return "split", ("part %d/%d, %d bytes"):format(row.part, row.parts, n)
  elseif n > Story.MAX_BYTES then
    return "over", n .. " bytes"
  elseif n >= Story.BYTE_WARN then
    return "warn", n .. " bytes"
  end
  return nil
end

-- Display only: emotes are shown with the player's name (D-03); stored text never has it.
function Story.DisplayText(line, playerName, overrideText)
  local text = overrideText or line.text
  if line.kind == "emote" then
    return (playerName or "") .. " " .. text
  elseif line.kind == "anim" then
    return Story.ANIM_NAMES[line.token]
  end
  return text
end
