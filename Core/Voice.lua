local _, ns = ...

-- Storyteller voice: race/faction variants of bundled lines, and the per-character
-- "Tell as" setting. Resolution happens when a story loads, never while it is told (D-04).
local Voice = {}
ns.Voice = Voice

-- "Skyborne" is an assumed token (A1); an unknown client token only costs the race variant.
Voice.RACES = { "Human", "Dwarf", "NightElf", "Gnome", "Orc", "Scourge", "Tauren", "Troll", "Skyborne" }
Voice.RACE_SET = {}
for _, r in ipairs(Voice.RACES) do Voice.RACE_SET[r] = true end

-- Skyborne is absent on purpose: it takes the player's own faction.
Voice.RACE_FACTION = {
  Human = "Alliance", Dwarf = "Alliance", NightElf = "Alliance", Gnome = "Alliance",
  Orc = "Horde", Scourge = "Horde", Tauren = "Horde", Troll = "Horde",
}

Voice.RACE_NAMES = {
  Human = "Human", Dwarf = "Dwarf", NightElf = "Night Elf", Gnome = "Gnome",
  Orc = "Orc", Scourge = "Undead", Tauren = "Tauren", Troll = "Troll", Skyborne = "Skyborne",
}

local FACTION_KEYS = { Alliance = true, Horde = true }

function Voice.IsVariantKey(k)
  return type(k) == "string" and (Voice.RACE_SET[k] == true or FACTION_KEYS[k] == true)
end

Voice.IsSuitsKey = Voice.IsVariantKey

-- Race variant first, then Alliance/Horde variant, then the neutral base text (D-02, D-03).
function Voice.Resolve(line, ctx)
  local v = line and line.variants
  if type(ctx) ~= "table" or type(v) ~= "table" then return line and line.text end
  if ctx.race and type(v[ctx.race]) == "string" then return v[ctx.race] end
  if ctx.faction and type(v[ctx.faction]) == "string" then return v[ctx.faction] end
  return line.text
end

local function validTellAs(value)
  return value == "auto" or value == "neutral" or (type(value) == "string" and Voice.RACE_SET[value] == true)
end

function Voice.GetTellAs()
  local cdb = ns.DB and ns.DB.charDb
  local v = cdb and cdb.tellAs
  if validTellAs(v) then return v end
  return "auto"
end

local function ownFaction()
  local f = UnitFactionGroup and UnitFactionGroup("player")
  if FACTION_KEYS[f] then return f end
  return nil
end

function Voice.Context()
  local mode = Voice.GetTellAs()
  if mode == "neutral" then return { mode = "neutral" } end
  if mode == "auto" then
    local name, token = nil, nil
    if UnitRace then name, token = UnitRace("player") end
    local race = Voice.RACE_SET[token] and token or nil
    local label = type(name) == "string" and ns.Story.Sanitize(name) or nil
    if label == "" then label = nil end
    return { mode = "auto", race = race, faction = ownFaction(), label = label }
  end
  return {
    mode = "race", race = mode,
    faction = Voice.RACE_FACTION[mode] or ownFaction(),
    label = Voice.RACE_NAMES[mode],
  }
end

-- The keys a line can be written for, by name: the two sides first, then the races A to Z.
function Voice.VariantKeys()
  local races = { unpack(Voice.RACES) }
  table.sort(races, function(a, b) return Voice.RACE_NAMES[a] < Voice.RACE_NAMES[b] end)
  return { "Alliance", "Horde", unpack(races) }
end

-- Returns "reloaded" | "deferred" | "saved" | "invalid".
function Voice.SetTellAs(value)
  if not validTellAs(value) then return "invalid" end
  local cdb = ns.DB and ns.DB.charDb
  if not cdb then return "invalid" end
  cdb.tellAs = value
  ns.Events:Fire("VOICE_CHANGED")
  local P = ns.Player
  if not P or not P.State().storyId then return "saved" end
  -- Mid-story a reload would clear overrides; the new voice applies at the next load.
  if P.IsMidStory() then return "deferred" end
  P.Reload()
  return "reloaded"
end

function Voice.TellAsOptions()
  local race = ns.Story.Sanitize(tostring(Voice.Context().label or "?"))
  local out = { { value = "auto", label = ns.Copy.tellAsAuto:format(race) } }
  for _, r in ipairs(Voice.RACES) do
    out[#out + 1] = { value = r, label = Voice.RACE_NAMES[r] }
  end
  out[#out + 1] = { value = "neutral", label = ns.Copy.tellAsNeutral }
  return out
end

local function canonicalSuit(word)
  local w = word:lower()
  if w == "alliance" then return "Alliance" end
  if w == "horde" then return "Horde" end
  for _, r in ipairs(Voice.RACES) do
    if r:lower() == w or Voice.RACE_NAMES[r]:lower() == w then return r end
  end
  return nil
end

-- The races and factions a line can be written for, as they are written: "Night Elf" -> "NightElf".
Voice.canonical = canonicalSuit

-- "Human, horde, Murloc" -> { "Human", "Horde" }, { "Murloc" }
function Voice.ParseSuits(text)
  local list, unknown, seen = {}, {}, {}
  local cap = ns.Story.META_LIMITS and ns.Story.META_LIMITS.suits or 6
  if type(text) ~= "string" then return list, unknown end
  for word in text:gmatch("[^,]+") do
    word = word:match("^%s*(.-)%s*$")
    if word ~= "" then
      local key = canonicalSuit(word)
      if not key then
        unknown[#unknown + 1] = word
      elseif not seen[key] and #list < cap then
        seen[key] = true
        list[#list + 1] = key
      end
    end
  end
  return list, unknown
end

function Voice.FormatSuits(list)
  local out = {}
  for _, k in ipairs(list or {}) do out[#out + 1] = Voice.RACE_NAMES[k] or k end
  return table.concat(out, ", ")
end
