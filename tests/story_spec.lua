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
T.eq(#S.ANIM_TOKENS, 12, "12 anim tokens")
T.eq(S.ANIM_NAMES.BOW, "Bow", "anim name")

-- Validate negatives
local function bad(story, needle, label)
  local ok, errs = S.Validate(story)
  T.eq(ok, false, label .. " rejected")
  T.ok(has(errs, needle), label .. " error mentions " .. needle)
end
bad({ id = "a", schema = 1, title = "T", start = "main", nodes = {} }, "start", "missing start node")
bad(mk({ { kind = "yell", text = "x" } }), "kind", "unknown kind")
bad(mk({ { kind = "say" } }), "text", "say no text")
bad(mk({ { kind = "say", text = "" } }), "text", "say empty text")
bad(mk({ { kind = "emote", text = "waves |cffff0000red|r" } }), "|", "emote escape")
bad(mk({ { kind = "anim", token = "CHICKEN" } }), "token", "bad token")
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
local bs = mk({ { kind = "yell", text = "x" } }); bs.id = "t:bad"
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

return T.failures()
