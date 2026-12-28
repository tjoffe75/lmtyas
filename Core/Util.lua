local _, ns = ...

-- Small helpers that several files share. No state and no saved data. Files that use one keep a
-- local name for it: local trim = ns.Util.Trim
local Util = {}
ns.Util = Util

function Util.Trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- A real number: not nil, not text, not NaN and not infinite (saved data can be edited by hand).
function Util.Finite(v)
  return type(v) == "number" and v == v and math.abs(v) < math.huge
end

function Util.Capitalise(s)
  return (s:sub(1, 1):upper() .. s:sub(2))
end

-- Text as it is compared: trimmed, runs of space made one, lower case. The client may change
-- spacing in a chat echo, so a sent line and its echo are compared in this form.
function Util.MatchText(text)
  return (strtrim(tostring(text)):gsub("%s+", " "):lower())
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
