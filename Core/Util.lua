local _, ns = ...

-- Small helpers that several files share. No state and no saved data. Files that use one keep a
-- local name for it: local trim = ns.Util.Trim
local Util = {}
ns.Util = Util

-- Asks in the client's own popup, in front of our windows: they share its strata.
function Util.Ask(...)
  local popup = StaticPopup_Show(...)
  if popup then popup:Raise() end
end

function Util.Trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- A real number: not nil, not text, not NaN and not infinite (saved data can be edited by hand).
function Util.Finite(v)
  return type(v) == "number" and v == v and math.abs(v) < math.huge
end

-- At most max bytes, never ending inside a letter of several bytes.
function Util.CutBytes(s, max)
  local cut = math.min(max, #s)
  while cut > 0 and (s:byte(cut + 1) or 0) >= 128 and s:byte(cut + 1) < 192 do cut = cut - 1 end
  return s:sub(1, cut)
end

-- "a, b ,, c" -> { "a", "b", "c" }
function Util.SplitList(text)
  local out = {}
  for word in (text or ""):gmatch("[^,]+") do
    word = Util.Trim(word)
    if word ~= "" then out[#out + 1] = word end
  end
  return out
end

function Util.Contains(list, value)
  for _, v in ipairs(list) do
    if v == value then return true end
  end
  return false
end

function Util.Capitalise(s)
  return (s:sub(1, 1):upper() .. s:sub(2))
end

-- Text as it is compared: trimmed, runs of space made one, lower case. The client may change
-- spacing in a chat echo, so a sent line and its echo are compared in this form.
function Util.MatchText(text)
  return (strtrim(tostring(text)):gsub("%s+", " "):lower())
end

-- Pairs of letters that stand next to each other -> how many, and the total. The signs of drunken
-- speech are taken out first: "sh" for "s", and a hiccup.
local function letterPairs(text)
  text = Util.MatchText(text):gsub("%.%.%.hic!", ""):gsub("[%s%p]", ""):gsub("sh", "s")
  local count = {}
  for i = 1, #text - 1 do
    local pair = text:sub(i, i + 1)
    count[pair] = (count[pair] or 0) + 1
  end
  return count, math.max(0, #text - 1)
end

-- True when b is a with some letters changed, as when the client slurs the words of a drunk
-- character. Other words are never alike, however few.
Util.ALIKE = 0.7
function Util.SoundsAlike(a, b)
  local pairsA, totalA = letterPairs(a)
  local pairsB, totalB = letterPairs(b)
  if totalA == 0 or totalB == 0 then return false end
  local shared = 0
  for pair, n in pairs(pairsA) do shared = shared + math.min(n, pairsB[pair] or 0) end
  return 2 * shared / (totalA + totalB) >= Util.ALIKE
end

-- A Forever character is called "First Surname". Returns the two parts; the surname may be nil.
function Util.PlayerNames()
  local first, surname = UnitName("player")
  return first, surname ~= "" and surname or nil
end

-- The name as chat shows it.
function Util.PlayerFullName()
  local first, surname = Util.PlayerNames()
  return surname and first .. " " .. surname or first
end

-- True for the teller's own chat line. Never call it with a secret value.
function Util.IsOwnLine(playerName, guid)
  if guid ~= nil and guid ~= "" then return guid == UnitGUID("player") end
  local me, surname = Util.PlayerNames()
  if type(playerName) ~= "string" or not me or playerName:sub(1, #me) ~= me then return false end
  local rest = playerName:sub(#me + 1)
  if rest == "" then return true end
  if not surname then return rest:sub(1, 1) == "-" end
  local after = rest:sub(#surname + 2, #surname + 2)
  return rest:find("^[ %-]") ~= nil and rest:sub(2, #surname + 1) == surname and (after == "" or after == "-")
end

-- Chat text from other players as plain words: a link keeps the text it shows; colours, textures
-- and control bytes go.
function Util.PlainChat(text)
  text = text:gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|K.-|k", "")
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:|]*:", ""):gsub("|r", ""):gsub("|n", " ")
  return Util.Trim((text:gsub("[|%z\1-\31\127]", "")))
end

-- c = { r, g, b }
function Util.SetColor(fontString, c)
  fontString:SetTextColor(c.r, c.g, c.b)
end

-- Copies tables at every level; a table that is reached twice is copied once.
function Util.DeepCopy(v, seen)
  if type(v) ~= "table" then return v end
  seen = seen or {}
  if seen[v] then return seen[v] end
  local out = {}
  seen[v] = out
  for k, x in pairs(v) do out[Util.DeepCopy(k, seen)] = Util.DeepCopy(x, seen) end
  return out
end
