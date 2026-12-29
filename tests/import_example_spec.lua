local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local src = ns.Copy.importExample
local r = ns.Parse.Run(src)
T.eq(#r.errors, 0, "example has 0 errors")
T.eq(#r.warnings, 0, "example has 0 warnings")
T.ok(r.stats.say > 0, "example uses say")
T.ok(r.stats.emote > 0, "example uses emote")
T.ok(r.stats.anim > 0, "example uses anim")
T.ok(r.stats.note > 0, "example uses notes")

local kinds = {}
for _, it in ipairs(r.items) do kinds[it.kind] = (kinds[it.kind] or 0) + 1 end
T.eq(kinds.choice, 1, "one choice")
T.eq(kinds.option, 2, "two options")
T.eq(kinds.section, 4, "three sections and the background")
T.eq(kinds["goto"], 2, "two gotos")

-- It promises everything in the help, and shows every animation.
T.ok(r.background and #r.background == 2, "a background sheet")
T.ok(src:find("\nsay: ", 1, true) ~= nil, "exact speech")
for _, token in ipairs(ns.Story.ANIM_TOKENS) do
  T.ok(src:find("/" .. token:lower(), 1, true) ~= nil, "names /" .. token:lower())
end

local over = 0
for line in (src .. "\n"):gmatch("(.-)\n") do
  if #line > ns.Story.MAX_BYTES then over = over + 1 end
end
T.eq(over, 0, "every line within MAX_BYTES")

return T.failures()
