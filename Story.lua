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

function Story.BadgeFor(kind)
  return BADGES[kind]
end

-- Display only: emotes are shown with the player's name (D-03); stored text never has it.
function Story.DisplayText(line, playerName)
  if line.kind == "emote" then
    return (playerName or "") .. " " .. line.text
  elseif line.kind == "anim" then
    return Story.ANIM_NAMES[line.token]
  end
  return line.text
end
