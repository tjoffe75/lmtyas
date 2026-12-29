local _, ns = ...
local S = ns.Story

local function has(list, needle)
  for _, e in ipairs(list) do if e:find(needle, 1, true) then return true end end
  return false
end
local function mk(lines)
  return { id = "t:x", schema = 1, rev = 1, title = "T", start = "main", nodes = { main = { lines = lines } } }
end

-- Starter story
local st = ns.Library and ns.Library["b:starter"]
T.ok(st ~= nil, "starter registered")
T.eq(ns.DEFAULT_STORY_ID, "b:starter", "default story id")
if st then
  local ok, errs = S.Validate(st)
  T.ok(ok, "starter validates")
  T.eq(#errs, 0, "starter zero errors")
  local lines = S.LinearLines(st)
  T.ok(#lines >= 8 and #lines <= 12, "starter 8-12 lines")
  local seen = {}
  for _, l in ipairs(lines) do
    seen[l.kind] = true
    if l.text then
      T.ok(#l.text <= 255, "line within 255 bytes")
      T.ok(not l.text:find("|", 1, true), "no pipe")
      T.ok(not l.text:find("[%z\1-\31\127]"), "no control bytes")
    end
    if l.kind == "emote" then
      T.ok(not l.text:find("*", 1, true), "emote has no asterisk")
      T.ok(l.text:find("^%l") ~= nil, "emote starts lowercase")
    end
  end
  for _, k in ipairs({ "say", "emote", "anim", "note" }) do T.ok(seen[k], "starter has " .. k) end
end

-- Constants
T.eq(S.SCHEMA, 1, "schema const")
T.eq(S.MAX_BYTES, 255, "max bytes")
T.eq(#S.ANIM_TOKENS, 35, "35 anim tokens")
for _, token in ipairs(S.ANIM_TOKENS) do
  T.ok(S.ANIM_NAMES[token] ~= nil, "a name for " .. token)
  T.eq(S.AnimToken(S.AnimWord(token)), token, "its word leads back to " .. token)
end
T.eq(S.ANIM_NAMES.BOW, "Bow", "anim name")

-- Validate negatives
local function bad(story, needle, label)
  local ok, errs = S.Validate(story)
  T.eq(ok, false, label .. " rejected")
  T.ok(has(errs, needle), label .. " error mentions " .. needle)
end
bad({ id = "a", schema = 1, title = "T", start = "main", nodes = {} }, "start", "missing start node")
bad(mk({ { kind = "whisper", text = "x" } }), "kind", "unknown kind")
bad(mk({ { kind = "say" } }), "text", "say no text")
bad(mk({ { kind = "say", text = "" } }), "text", "say empty text")
bad(mk({ { kind = "emote", text = "waves |cffff0000red|r" } }), "|", "emote escape")
bad(mk({ { kind = "anim", token = "MOONWALK" } }), "token", "bad token")
bad(mk({ { kind = "anim", token = "bow" } }), "token", "lowercase token")
bad(mk({ { kind = "anim", token = "BOW", text = "x" } }), "text", "anim with text")
local s2 = mk({ { kind = "say", text = "x" } }); s2.schema = 2
bad(s2, "schema", "schema 2")
local s3 = mk({ { kind = "say", text = "x" } }); s3.id = nil
bad(s3, "id", "missing id")
bad(mk({ { kind = "say", text = "a\1b" } }), "control", "control byte")

-- Valid, with byte warning
local okv, errv, warnv = S.Validate(mk({ { kind = "say", text = ("\195\165"):rep(128) } }))
T.ok(okv, "256 byte say still valid")
T.eq(#errv, 0, "no errors")
T.eq(#warnv, 1, "one byte warning")
local _, _, w2 = S.Validate(mk({ { kind = "say", text = ("a"):rep(255) } }))
T.eq(#w2, 0, "255 bytes no warning")

-- Register
local before = #WowStub.printed
local bs = mk({ { kind = "whisper", text = "x" } }); bs.id = "t:bad"
T.eq(S.Register(bs), false, "register invalid false")
T.eq(ns.Library["t:bad"], nil, "invalid not stored")
local msg = WowStub.printed[before + 1]
T.ok(msg ~= nil and msg:find("lmtyas: story t:bad was not loaded:", 1, true) ~= nil, "register prints")
local gs = mk({ { kind = "say", text = "x" } }); gs.id = "t:good"
T.eq(S.Register(gs), true, "register valid")
T.eq(ns.Library["t:good"], gs, "valid stored")
ns.Library["t:good"] = nil

-- Helpers
T.eq(S.DisplayText({ kind = "emote", text = "throws a branch on the fire." }, "Tjoff"), "Tjoff throws a branch on the fire.", "emote display")
T.eq(S.DisplayText({ kind = "anim", token = "BOW" }), "Bow", "anim display")
T.eq(S.DisplayText({ kind = "say", text = "hi" }, "Tjoff"), "hi", "say display")
T.eq(S.DisplayText({ kind = "note", text = "pause" }, "Tjoff"), "pause", "note display")
T.eq(S.BadgeFor("note"), "NOTE", "badge note")
T.eq(S.BadgeFor("say"), "SAY", "badge say")
T.eq(S.BadgeFor("emote"), "EMOTE", "badge emote")
T.eq(S.BadgeFor("anim"), "ANIM", "badge anim")
T.eq(S.Sanitize("a|cffb\1c"), "acffbc", "sanitize")

-- ===== Split / BuildPlaylist / ByteFlag / sendable (02-01) =====
T.eq(S.BYTE_WARN, 200, "BYTE_WARN")
T.eq(S.IsSendable("say"), true, "say sendable")
T.eq(S.IsSendable("anim"), true, "anim sendable")
T.eq(S.IsSendable("note"), false, "note not sendable")
local sp = S.Split(("a"):rep(255), 255)
T.eq(#sp, 1, "255 bytes one part")
sp = S.Split(("word "):rep(60), 255)
T.ok(#sp >= 2, "300 bytes splits")
for i, part in ipairs(sp) do
  T.ok(#part <= 255 and #part > 0, "part size " .. i)
  T.ok(not part:find("^ ") and not part:find(" $"), "part trimmed " .. i)
end
T.eq(sp[1]:sub(-4), "word", "cut at space")
-- 2-byte char straddling byte 255
local two = ("a"):rep(254) .. "\195\165" .. ("b"):rep(10)
sp = S.Split(two, 255)
T.eq(#sp, 2, "2-byte split count")
T.eq(sp[1], ("a"):rep(254), "2-byte not cut inside")
T.eq(sp[2], "\195\165" .. ("b"):rep(10), "2-byte second part")
-- 4-byte char straddling byte 255
local four = ("a"):rep(253) .. "\240\159\148\165" .. ("b"):rep(10)
sp = S.Split(four, 255)
T.eq(sp[1], ("a"):rep(253), "4-byte not cut inside")
T.eq(sp[2]:sub(1, 4), "\240\159\148\165", "4-byte intact in part 2")
-- 300-byte token without spaces
sp = S.Split(("x"):rep(300), 255)
T.eq(#sp, 2, "token hard cut")
T.eq(#sp[1] + #sp[2], 300, "token no loss")
-- sanitize before measuring
sp = S.Split("a|b\1c", 255)
T.eq(sp[1], "abc", "split sanitizes")

local pl = S.BuildPlaylist(mk({
  { kind = "note", text = "n" },
  { kind = "say", text = ("word "):rep(60) },
  { kind = "anim", token = "BOW" },
  { kind = "say", text = "end" },
}))
T.eq(#pl, 5, "playlist rows")
local kinds, srcs = {}, {}
for i, r in ipairs(pl) do kinds[i] = r.kind; srcs[i] = r.src end
T.eq(table.concat(kinds, ","), "note,say,say,anim,say", "playlist kinds")
T.eq(table.concat(srcs, ","), "1,2,2,3,4", "playlist src")
T.eq(pl[2].split, true, "part 1 split")
T.eq(pl[3].split, true, "part 2 split")
T.eq(pl[2].part, 1, "part index")
T.eq(pl[3].parts, 2, "parts count")
T.ok(not pl[1].split and not pl[5].split, "unsplit rows")
T.eq(pl[4].token, "BOW", "anim token")
T.eq(pl[4].bytes, 0, "anim bytes 0")
T.eq(pl[5].bytes, 3, "bytes")

T.eq(S.ByteFlag({ kind = "say", text = ("a"):rep(199), bytes = 199 }), nil, "199 no flag")
local lv, lb = S.ByteFlag({ kind = "say", text = ("a"):rep(200), bytes = 200 })
T.eq(lv, "warn", "200 warn")
T.eq(lb, "200 bytes", "200 label")
lv, lb = S.ByteFlag({ kind = "say", text = ("a"):rep(240), bytes = 240, split = true, part = 1, parts = 2 })
T.eq(lv, "split", "split level")
T.eq(lb, "part 1/2, 240 bytes", "split label")
T.eq(S.ByteFlag({ kind = "anim", token = "BOW", bytes = 0 }), nil, "anim no flag")
T.eq(S.ByteFlag({ kind = "note", text = ("a"):rep(250), bytes = 250 }), nil, "note no flag")
T.eq(S.ByteFlag({ kind = "say", text = "x", bytes = 1 }, ("a"):rep(300)), "over", "override over")

bad(mk({}), "no sendable line", "empty lines")
bad(mk({ { kind = "note", text = "only" } }), "no sendable line", "all notes")
T.eq(S.DisplayText({ kind = "say", text = "hi" }, "Tjoff", "bye"), "bye", "override text")
T.eq(S.DisplayText({ kind = "emote", text = "hi" }, "Tjoff", "bye"), "Tjoff bye", "override emote")

return T.failures()
