local _, ns = ...
local S = ns.Story

local function has(list, needle)
  for _, e in ipairs(list) do if e:find(needle, 1, true) then return true end end
  return false
end
local function mk(bg)
  return {
    id = "t:bg", schema = 1, rev = 1, title = "T", start = "main", background = bg,
    nodes = { main = { lines = { { kind = "say", text = "x" } } } },
  }
end
local function bad(bg, label)
  local ok, errs = S.Validate(mk(bg))
  T.eq(ok, false, label .. " rejected")
  T.ok(has(errs, "background"), label .. " error mentions background")
end

-- Validation: accepted shapes
T.ok(S.Validate(mk(nil)), "no background validates")
T.ok(S.Validate(mk({ { heading = "Names", text = "Line one\nLine two" } })), "newline in text allowed")

-- Validation: rejections
bad("text", "background not a table")
bad({}, "empty background")
local many = {}
for i = 1, S.BG_MAX_SECTIONS + 1 do many[i] = { heading = "H" .. i, text = "t" } end
bad(many, "too many sections")
bad({ "str" }, "section not a table")
bad({ { text = "t" } }, "missing heading")
bad({ { heading = "", text = "t" } }, "empty heading")
bad({ { heading = 5, text = "t" } }, "non-string heading")
bad({ { heading = ("h"):rep(65), text = "t" } }, "heading over 64 bytes")
bad({ { heading = "H" } }, "missing text")
bad({ { heading = "H", text = "" } }, "empty text")
bad({ { heading = "H", text = 5 } }, "non-string text")
bad({ { heading = "H", text = "a|cffff0000b" } }, "pipe in text")
bad({ { heading = "H|", text = "t" } }, "pipe in heading")
bad({ { heading = "H", text = "a\1b" } }, "control byte in text")
bad({ { heading = "H", text = ("x"):rep(S.BG_MAX_BYTES + 1) } }, "oversize total")

-- Starter story background
local st = ns.Library["b:starter"]
T.ok(st and st.background, "starter has background")
if st and st.background then
  T.ok(S.Validate(st), "starter validates")
  local want = { "Names", "Places", "Facts", "If asked...", "Sources" }
  T.eq(#st.background, #want, "starter section count")
  local total = 0
  for i, sec in ipairs(st.background) do
    T.eq(sec.heading, want[i], "starter heading " .. i)
    total = total + #sec.heading + #sec.text
    T.ok(not sec.text:find("[\128-\255]"), "ascii only " .. i)
  end
  T.ok(total < 2000, "starter background under 2000 bytes")
end
