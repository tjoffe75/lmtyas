local _, ns = ...

-- Puts a piece of the story language into a text that is being written (pure Lua, no WoW API).
-- It goes where it works: on its own line, never after a question or a jump, and never inside the
-- background sheet. Positions are byte offsets, as the client's edit boxes count them.
local Write = {}
ns.Write = Write

local ENDING = "ending"

local function split(text)
  local lines = {}
  for line in (text .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = line end
  return lines
end

local function blank(line) return line == nil or line:find("^%s*$") ~= nil end
local function header(line) return line and line:match("^%s*@([%w_%-]+)%s*$") end

local function sectionNames(lines)
  local names = {}
  for _, line in ipairs(lines) do
    local name = header(line)
    if name then names[name:lower()] = true end
  end
  return names
end

local function unused(names, base)
  local n = 1
  while names[base .. n] do n = n + 1 end
  names[base .. n] = true
  return base .. n
end

-- The part of the story the cursor is in: at = its line, first and last = the part's lines,
-- ending = the line where it asks a question or jumps, filled = the last line with text.
local function part(lines, cursor)
  local at, seen = #lines, 0
  for i, line in ipairs(lines) do
    seen = seen + #line + 1
    if cursor < seen then at = i break end
  end
  local first = at
  while first > 1 and not header(lines[first]) do first = first - 1 end
  local name = header(lines[first])
  if name and name:lower() == "background" then
    -- The sheet is no part of the telling: write before it.
    if first == 1 then table.insert(lines, 1, "") first = 2 end
    at, first = first - 1, first - 1
    while first > 1 and not header(lines[first]) do first = first - 1 end
    name = header(lines[first])
  end
  local last = at
  while last < #lines and not header(lines[last + 1]) do last = last + 1 end
  local ending
  local filled = first - 1
  for i = first, last do
    if not ending and (lines[i]:find("^%s*%?") or lines[i]:find("^%s*%->")) then ending = i end
    if not blank(lines[i]) then filled = i end
  end
  return { at = at, first = first, last = last, ending = ending, filled = filled, name = name and name:lower() }
end

-- Puts new lines in front of line i and returns the text with the span of `mark` in the first of
-- them, so that the teller can type over the example at once.
local function put(lines, i, new, mark)
  for k = #new, 1, -1 do table.insert(lines, i, new[k]) end
  local before = 0
  for k = 1, i - 1 do before = before + #lines[k] + 1 end
  local s, e = new[1]:find(mark or new[1], 1, true)
  if not s then s, e = 1, #new[1] end
  return table.concat(lines, "\n"), before + s - 1, before + e
end

-- New parts go last, but before the background sheet.
local function addParts(lines, parts)
  local i = #lines + 1
  for k, line in ipairs(lines) do
    local name = header(line)
    if name and name:lower() == "background" then i = k break end
  end
  local tail = {}
  while lines[i] do tail[#tail + 1] = table.remove(lines, i) end
  while #lines > 0 and blank(lines[#lines]) do lines[#lines] = nil end
  local at
  for _, p in ipairs(parts) do
    if #lines > 0 then lines[#lines + 1] = "" end
    at = at or #lines + 1
    for _, line in ipairs(p) do lines[#lines + 1] = line end
  end
  if #tail > 0 then lines[#lines + 1] = "" end
  for _, line in ipairs(tail) do lines[#lines + 1] = line end
  return at
end

local function offset(lines, i)
  local before = 0
  for k = 1, i - 1 do before = before + #lines[k] + 1 end
  return before
end

-- The last of the [Race] lines that belong to the line at i, or nil when it has none.
local function lastVariant(lines, i)
  local last
  i = i + 1
  while lines[i] and (blank(lines[i]) or ns.Parse.Variant(lines[i])) do
    if not blank(lines[i]) then last = i end
    i = i + 1
  end
  return last
end

local function addLine(lines, cursor, new, mark)
  local p = part(lines, cursor)
  local i = p.at + 1
  if p.ending and i > p.ending then
    i = p.ending
  elseif lastVariant(lines, p.at) then
    i = lastVariant(lines, p.at) + 1
  elseif blank(lines[p.at]) then
    i = p.at
    if not header(lines[i + 1]) then table.remove(lines, i) end -- an empty line above a part stays
  end
  return put(lines, i, { new }, mark)
end

-- A question or a jump is the last thing in a part. nil: this part already has one.
local function finish(lines, p, new, mark)
  if p.filled < p.first and p.last == p.first and p.first == 1 and #lines == 1 then table.remove(lines, 1) end
  return put(lines, math.max(p.filled, p.first - 1) + 1, new, mark)
end

local DO = {}

function DO.speech(lines, cursor, T) return addLine(lines, cursor, T.speech) end
function DO.emote(lines, cursor, T) return addLine(lines, cursor, "*" .. T.emote .. "*", T.emote) end
function DO.yell(lines, cursor, T) return addLine(lines, cursor, "/yell " .. T.yell, T.yell) end
function DO.note(lines, cursor, T) return addLine(lines, cursor, "# " .. T.note, T.note) end
function DO.exact(lines, cursor, T) return addLine(lines, cursor, "say: " .. T.exact, T.exact) end

function DO.anim(lines, cursor, _, token)
  local text, _, e = addLine(lines, cursor, "/" .. ns.Story.AnimWord(token))
  return text, e, e -- nothing to type over
end

-- Under the line at the cursor, for a race that has none there yet.
function DO.race(lines, cursor, T)
  local p = part(lines, cursor)
  local i = p.at
  if p.ending and i >= p.ending then i = p.ending - 1 end
  while i >= p.first and (blank(lines[i]) or ns.Parse.Variant(lines[i])) do i = i - 1 end
  local item = i >= p.first and ns.Parse.Run(lines[i]).items[1]
  if not item or not ns.Story.IsSpoken(item.kind) or item.parts > 1 then return nil, "needsLine" end
  local last, used = lastVariant(lines, i) or i, {}
  for k = i + 1, last do
    for _, key in ipairs(ns.Parse.Variant(lines[k]) or {}) do used[key] = true end
  end
  for _, key in ipairs({ "Dwarf", "Horde", "Alliance", unpack(ns.Voice.RACES) }) do
    if not used[key] then
      return put(lines, last + 1, { "[" .. ns.Voice.FormatSuits({ key }) .. "] " .. T.race }, T.race)
    end
  end
  return nil, "hasAll"
end

function DO.question(lines, cursor, T)
  local p = part(lines, cursor)
  if p.ending then return nil, "ended" end
  local names = sectionNames(lines)
  local a, b = unused(names, "answer"), unused(names, "answer")
  local _, s, e = finish(lines, p, { "? " .. T.question, "-> " .. T.first .. " @" .. a, "-> " .. T.second .. " @" .. b }, T.question)
  addParts(lines, { { "@" .. a, T.fill }, { "@" .. b, T.fill } })
  return table.concat(lines, "\n"), s, e
end

function DO.section(lines, _, T)
  local name = unused(sectionNames(lines), "part")
  local at = addParts(lines, { { "@" .. name, T.fill } })
  local s = offset(lines, at) + 1
  return table.concat(lines, "\n"), s, s + #name
end

-- Jumps to the ending, which is made when there is none.
function DO.jump(lines, cursor, T)
  local p = part(lines, cursor)
  if p.ending then return nil, "ended" end
  if p.name == ENDING then return nil, "isEnding" end
  local target = "@" .. ENDING
  local _, s, e = finish(lines, p, { "-> " .. target }, ENDING)
  if not sectionNames(lines)[ENDING] then addParts(lines, { { target, T.ending } }) end
  return table.concat(lines, "\n"), s, e
end

function DO.background(lines, _, T)
  if sectionNames(lines).background then return nil, "hasBackground" end
  while #lines > 0 and blank(lines[#lines]) do lines[#lines] = nil end
  if #lines > 0 then lines[#lines + 1] = "" end
  for _, line in ipairs({ "@background", "## " .. T.names, T.namesFill, "## " .. T.places, T.placesFill }) do
    lines[#lines + 1] = line
  end
  local s = offset(lines, #lines - 2)
  return table.concat(lines, "\n"), s, s + #T.namesFill
end

-- what: a key of DO; token: the animation. Returns the new text and the span to mark, or nil and
-- a key of Copy.writeRefused.
function Write.Apply(text, cursor, what, token)
  return DO[what](split(text), math.max(0, math.min(cursor or #text, #text)), ns.Copy.writeText, token)
end
