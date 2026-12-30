local _, ns = ...

-- Stories as text, to share or to keep outside the game:
--   [Story] title
--   [Zone] Westfall          one line for each filled detail
--   (an empty line)
--   the story as it was written
-- A backup is several of these after one another. The text is read as plain data and judged by
-- nobody here: Parse and Own decide what may be saved.
local Share = {}
ns.Share = Share

Share.PART_BYTES = 60000 -- a part of a backup; Import's box takes a little more

local trim = ns.Util.Trim
local Own = ns.Own
local START = "^%s*%[[Ss][Tt][Oo][Rr][Yy]%]"
-- A story line that looks like a start gets a backslash in front, and loses it on the way in.
local ESCAPED = "^(%s*)\\(\\*%[[Ss][Tt][Oo][Rr][Yy]%])"
local DETAILS = { "Zone", "Tone", "Faction", "Suits", "Tags", "About" }
local FIELD = { about = "summary" } -- a label in lower case -> the name of its field
for _, label in ipairs(DETAILS) do FIELD[label:lower()] = FIELD[label:lower()] or label:lower() end

-- Same line endings everywhere, and none of what Parse would remove anyway.
local function clean(text)
  text = text:gsub("^\239\187\191", ""):gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\t", " ")
  return (text:gsub("[|%z\1-\9\11-\31\127]", ""))
end

local function eachLine(text, fn)
  for line in (text .. "\n"):gmatch("(.-)\n") do fn(line) end
end

local function trimEnd(text)
  return text:match("^(.*%S)") or ""
end

-- The fields of a story as Import shows them.
function Share.Fields(meta)
  meta = type(meta) == "table" and meta or {}
  return {
    zone = table.concat(meta.zones or {}, ", "),
    tone = meta.tone,
    faction = meta.faction,
    suits = ns.Voice.FormatSuits(meta.suits),
    tags = table.concat(meta.tags or {}, ", "),
    summary = meta.summary or "",
  }
end

-- And back. Also returns the suits that are no race or faction, or nil when all are known.
function Share.Meta(fields)
  local suits, unknown = ns.Voice.ParseSuits(fields.suits or "")
  return {
    zones = ns.Util.SplitList(fields.zone),
    tone = fields.tone,
    faction = fields.faction,
    suits = suits,
    tags = ns.Util.SplitList(fields.tags),
    summary = fields.summary,
  }, #unknown > 0 and ns.Story.Sanitize(table.concat(unknown, ", ")) or nil
end

-- Everything below the title line.
local function body(source, meta)
  local out = {}
  local fields = Share.Fields(ns.Story.CleanMeta(meta))
  for _, label in ipairs(DETAILS) do
    local value = fields[FIELD[label:lower()]]
    if value and value ~= "" then out[#out + 1] = "[" .. label .. "] " .. value end
  end
  out[#out + 1] = ""
  eachLine(trimEnd(clean(source)), function(line)
    if line:gsub("^%s*\\*", ""):find(START) then line = line:gsub("^(%s*)", "%1\\", 1) end
    out[#out + 1] = line
  end)
  return table.concat(out, "\n")
end

function Share.Text(record)
  return "[Story] " .. trim(ns.Story.Sanitize(record.title)) .. "\n" .. body(record.source, record.meta)
end

-- Many stories as a list of texts. A story is never cut in two, so each part can be read alone.
function Share.Parts(records)
  local parts, bytes = {}, 0
  for _, record in ipairs(records) do
    local text = Share.Text(record)
    if #parts > 0 and bytes + 2 + #text <= Share.PART_BYTES then
      local part = parts[#parts]
      part[#part + 1] = text
      bytes = bytes + 2 + #text
    else
      parts[#parts + 1] = { text }
      bytes = #text
    end
  end
  for i, part in ipairs(parts) do parts[i] = table.concat(part, "\n\n") end
  return parts
end

-- The first line with something on it.
function Share.FirstLine(text)
  return trim(clean(text or ""):match("[^\n]*%S[^\n]*") or "")
end

-- Text -> { { title, source, fields, ready } ... }, or nil when it does not start with [Story].
-- ready: an empty line and some story text follow the details.
function Share.Read(text)
  if type(text) ~= "string" or not Share.FirstLine(text):find(START) then return nil end
  local stories, story, lines = {}, nil, nil
  local function finish()
    if not story then return end
    story.source = trimEnd(table.concat(lines, "\n"))
    story.ready = story.ready == true and story.source ~= ""
  end
  local inDetails = false
  eachLine(clean(text), function(line)
    if line:find(START) then
      finish()
      story, lines, inDetails = { title = trim((line:gsub(START, ""))), fields = {} }, {}, true
      stories[#stories + 1] = story
      return
    elseif not story then
      return -- empty lines before the first story
    end
    if inDetails then
      if not line:find("%S") then
        inDetails, story.ready = false, true
        return
      end
      local label, value = line:match("^%s*%[(%a+)%]%s*(.-)%s*$")
      if label then
        local field = FIELD[label:lower()]
        if field and value ~= "" then story.fields[field] = value end
        return
      end
      inDetails = false -- the empty line is missing
    end
    lines[#lines + 1] = (line:gsub(ESCAPED, "%1%2"))
  end)
  finish()
  for _, s in ipairs(stories) do
    -- Tone and faction are picked from a list, so only a value from that list is kept.
    local known = ns.Story.CleanMeta(s.fields) or {}
    s.fields.tone, s.fields.faction = known.tone, known.faction
  end
  return stories
end

-- True when title is base with a number after it, as Own.UniqueTitle makes it.
local function numbered(title, base)
  local suffix = title:match(" %(%d+%)$")
  return suffix ~= nil
    and Own.TitleKey(title) == Own.TitleKey(ns.Util.CutBytes(base, ns.Story.TITLE_MAX - #suffix) .. suffix)
end

-- The teller's own stories as they are compared, and the set of their title keys.
local function savedStories()
  local saved, taken = {}, {}
  for _, entry in ipairs(Own.List()) do
    local record = Own.Get(entry.id)
    local title = Own.TitleKey(record.title)
    taken[title] = true
    saved[#saved + 1] = { title = title, body = body(record.source, record.meta) }
  end
  return saved, taken
end

-- Marks what is here already: the same title, text and details. A story that was saved with a number
-- after its title counts too, unless that story is in this text itself.
local function markHere(plan, saved)
  for _, item in ipairs(plan) do
    for _, old in ipairs(saved) do
      if old.title == Own.TitleKey(item.title) and old.body == item.body then
        item.result, old.claimed = "here", true
      end
    end
  end
  for _, item in ipairs(plan) do
    for _, old in ipairs(saved) do
      if not item.result and not old.claimed and old.body == item.body and numbered(old.title, item.title) then
        item.result, old.claimed = "here", true
      end
    end
  end
end

local function savable(item)
  return item.title ~= "" and #item.title <= ns.Story.TITLE_MAX
    and ns.Parse.ToStory({ id = "u:0", title = item.title, source = item.source, modified = 0, meta = item.meta }) ~= nil
end

-- What saving these stories would do, worked out without changing anything. One entry for each
-- story, in the same order: { title, source, meta, result, saveAs }. result is "new", "renamed",
-- "here", "broken" or "full"; only the first two are saved, as saveAs.
-- cut: the text did not fit in the box, so the last story may lack its end.
function Share.Plan(stories, cut)
  local saved, taken = savedStories()
  local count = Own.Count()
  local plan = {}
  for i, story in ipairs(stories) do
    local meta = Share.Meta(story.fields)
    plan[i] = { title = trim(ns.Story.Sanitize(story.title)), source = story.source, meta = meta, body = body(story.source, meta) }
  end
  markHere(plan, saved)
  local seen = {}
  for i, item in ipairs(plan) do
    local same = Own.TitleKey(item.title) .. "\n" .. item.body
    if not item.result then
      if (cut and i == #plan) or not savable(item) then
        item.result = "broken"
      elseif seen[same] then
        item.result = "here"
      elseif count >= Own.MAX_STORIES then
        item.result = "full"
      else
        item.saveAs = Own.UniqueTitle(item.title, taken)
        item.result = item.saveAs == item.title and "new" or "renamed"
        taken[Own.TitleKey(item.saveAs)] = true
        count = count + 1
        seen[same] = true
      end
    end
    item.body = nil
  end
  return plan
end
