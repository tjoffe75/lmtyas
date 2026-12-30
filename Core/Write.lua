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

local function lineAt(lines, cursor)
  local seen = 0
  for i, line in ipairs(lines) do
    seen = seen + #line + 1
    if cursor < seen then return i end
  end
  return #lines
end

-- Where the part that holds line i begins, and its name. The main part has no name.
local function partStart(lines, i)
  while i > 1 and not header(lines[i]) do i = i - 1 end
  local name = header(lines[i])
  return i, name and name:lower()
end

-- The part of the story the cursor is in: at = its line, first and last = the part's lines,
-- ending = the line where it asks a question or jumps, filled = the last line with text.
local function part(lines, cursor)
  local at = lineAt(lines, cursor)
  local first, name = partStart(lines, at)
  if name == "background" then
    -- The sheet is no part of the telling: write before it.
    if first == 1 then table.insert(lines, 1, "") first = 2 end
    at = first - 1
    first, name = partStart(lines, at)
  end
  local last = at
  while last < #lines and not header(lines[last + 1]) do last = last + 1 end
  local ending
  local filled = first - 1
  for i = first, last do
    if not ending and (lines[i]:find("^%s*%?") or lines[i]:find("^%s*%->")) then ending = i end
    if not blank(lines[i]) then filled = i end
  end
  return { at = at, first = first, last = last, ending = ending, filled = filled, name = name }
end

-- Puts new lines in front of line i and returns the text with the span of `mark` in the first of
-- them, so that the teller can type over the example at once. from: where to look for it.
local function put(lines, i, new, mark, from)
  for k = #new, 1, -1 do table.insert(lines, i, new[k]) end
  local before = 0
  for k = 1, i - 1 do before = before + #lines[k] + 1 end
  local s, e = new[1]:find(mark or new[1], from or 1, true)
  if not s then s, e = from or 1, #new[1] end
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

-- The line that a race can tell in another way: the one at the cursor, else the nearest above it in
-- this part, else the nearest below. Returns its number, its text, and the number of the [Race] line
-- that each race already has. nil when this part has none; nil, "tooLong" when the cursor is at a
-- line that is sent in several messages, which cannot have versions.
local function raceLine(lines, cursor)
  local p = part(lines, cursor)
  local stop = p.ending and p.ending - 1 or p.last
  local function spoken(i)
    local item = ns.Parse.Run(lines[i]).items[1]
    return item and ns.Story.IsSpoken(item.kind) and item or nil
  end
  local i = math.min(p.at, stop)
  while i >= p.first and ns.Parse.Variant(lines[i]) do i = i - 1 end
  if i == p.at and spoken(i) and spoken(i).parts > 1 then return nil, "tooLong" end
  local function look(from, to, step)
    for k = from, to, step do
      if not ns.Parse.Variant(lines[k]) then
        local found = spoken(k)
        if found and found.parts <= 1 then return k, found end
      end
    end
  end
  local at, item = look(i, p.first, -1)
  if not at then at, item = look(math.max(i + 1, p.first), stop, 1) end
  if not at then return nil end
  i = at
  local used = {}
  for k = i + 1, lastVariant(lines, i) or i do
    for _, key in ipairs(ns.Parse.Variant(lines[k]) or {}) do used[key] = used[key] or k end
  end
  return i, item.text, used
end

function Write.RaceLine(text, cursor)
  local i, words, used = raceLine(split(text), math.max(0, math.min(cursor or #text, #text)))
  if not i then return nil, words end
  return words, used
end

-- A copy of the line for this race to change, under it. With one there already: marks that one.
-- With no line to copy it writes one first, so a click always gives something to change.
function DO.race(lines, cursor, T, key)
  local i, words, used = raceLine(lines, cursor)
  if not i then
    if words then return nil, words end
    local _, s = addLine(lines, cursor, T.speech)
    i, words, used = raceLine(lines, s)
  end
  local at = used[key]
  if at then
    local line = table.remove(lines, at)
    local from = line:find("]", 1, true) + 1
    return put(lines, at, { line }, line:match("^%s*(.-)%s*$", from), from)
  end
  local head = "[" .. ns.Voice.FormatSuits({ key }) .. "] "
  return put(lines, (lastVariant(lines, i) or i) + 1, { head .. ns.Util.Trim(lines[i]) }, words, #head + 1)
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

-- what: a key of DO; token: the animation or the race. Returns the new text and the span to mark, or nil and
-- a key of Copy.writeRefused.
function Write.Apply(text, cursor, what, token)
  return DO[what](split(text), math.max(0, math.min(cursor or #text, #text)), ns.Copy.writeText, token)
end
