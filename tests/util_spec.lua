local _, ns = ...

-- Core/Util.lua: the small helpers that several files share (SC-6).
local U = ns.Util
T.ok(type(U) == "table", "ns.Util exists")
if type(U) ~= "table" then return T.failures() end

T.eq(U.Trim("  a  b \n"), "a  b", "Trim keeps inner spaces")
T.eq(U.Trim(""), "", "Trim: empty")
T.eq(U.Trim(" \t\n "), "", "Trim: only spaces")
T.eq(select("#", U.Trim(" a ")), 1, "Trim returns one value")

T.eq(U.Finite(0), true, "zero")
T.eq(U.Finite(-1.5), true, "negative")
T.eq(U.Finite(nil), false, "nil")
T.eq(U.Finite("1"), false, "text")
T.eq(U.Finite(0 / 0), false, "NaN")
T.eq(U.Finite(math.huge), false, "infinity")
T.eq(U.Finite(-math.huge), false, "minus infinity")

T.eq(U.Capitalise("eerie"), "Eerie", "Capitalise")
T.eq(U.Capitalise("night watch"), "Night watch", "only the first letter")
T.eq(U.Capitalise(""), "", "Capitalise: empty")

T.eq(U.MatchText("  Hello   THERE\n friend "), "hello there friend", "MatchText: case and space runs")
T.eq(U.MatchText(""), "", "MatchText: empty")
T.eq(U.MatchText(12), "12", "MatchText: number")
T.eq(select("#", U.MatchText(" a  b ")), 1, "MatchText returns one value")

local set
U.SetColor({ SetTextColor = function(_, ...) set = { ... } end }, { r = 0.1, g = 0.2, b = 0.3 })
T.ok(set[1] == 0.1 and set[2] == 0.2 and set[3] == 0.3 and #set == 3, "SetColor passes r, g, b")

local src = { a = { b = 1 }, list = { 1, 2 } }
src.self = src
local copy = U.DeepCopy(src)
T.ok(copy ~= src and copy.a ~= src.a and copy.list ~= src.list, "DeepCopy: new tables")
T.ok(copy.a.b == 1 and copy.list[2] == 2, "DeepCopy: same values")
T.eq(copy.self, copy, "DeepCopy: a loop points into the copy")
T.eq(U.DeepCopy("x"), "x", "DeepCopy: plain value")
T.eq(U.DeepCopy(nil), nil, "DeepCopy: nil")

return T.failures()
