local addonName, ns = ...

-- 1. ADDON_LOADED init and PRE hook
LMTYAS_DB = nil
local order = {}
local seenMarker, seenSchema, preCount = "unset", "unset", 0
ns.Events:On("ADDON_LOADED_PRE", function()
  preCount = preCount + 1
  order[#order + 1] = "PRE"
  seenMarker = LMTYAS_DB and LMTYAS_DB.marker
  seenSchema = LMTYAS_DB and LMTYAS_DB.schema
end)
ns.Events:On("DB_READY", function() order[#order + 1] = "READY" end)

WowStub.Fire("ADDON_LOADED", "Blizzard_X")
T.eq(LMTYAS_DB, nil, "other addon does not init DB")
T.eq(preCount, 0, "PRE not fired for other addon")

LMTYAS_DB = { marker = "m1" }
WowStub.Fire("ADDON_LOADED", addonName)
T.eq(seenMarker, "m1", "PRE sees restored marker")
T.eq(seenSchema, nil, "PRE sees no schema yet")
T.eq(preCount, 1, "PRE fires once")
T.eq(order[1], "PRE", "PRE first")
T.eq(order[2], "READY", "READY second")
T.eq(LMTYAS_DB.schema, 1, "schema set to 1")
T.eq(LMTYAS_DB.marker, "m1", "existing data kept")

-- 2. DB:Init cases (untrusted SavedVariables)
LMTYAS_DB = { schema = 1, extra = "x" }
ns.DB:Init()
T.eq(LMTYAS_DB.extra, "x", "extra kept")
T.eq(LMTYAS_DB.schema, 1, "schema kept")
LMTYAS_DB = "garbage"
ns.DB:Init()
T.eq(type(LMTYAS_DB), "table", "garbage replaced")
T.eq(LMTYAS_DB.schema, 1, "garbage gets schema 1")
LMTYAS_DB = { schema = "bad" }
ns.DB:Init()
T.eq(LMTYAS_DB.schema, 1, "non-number schema reset")
LMTYAS_DB = { schema = 2, extra = "y" }
ns.DB:Init()
T.eq(LMTYAS_DB.schema, 2, "newer schema untouched")
T.eq(LMTYAS_DB.extra, "y", "newer data untouched")

-- 3. slash command
local slash = SlashCmdList["LMTYAS"]
T.eq(ns.LibraryUI.frame:IsShown(), false, "hidden at start")
slash("")
T.eq(ns.LibraryUI.frame:IsShown(), true, "slash shows")
slash("")
T.eq(ns.LibraryUI.frame:IsShown(), false, "slash hides")
slash("toggle")
T.eq(ns.LibraryUI.frame:IsShown(), true, "toggle shows")
slash("toggle")
T.eq(ns.LibraryUI.frame:IsShown(), false, "toggle hides")
WowStub.printed = {}
slash("nonsense")
T.eq(WowStub.printed[1], ns.Copy.unknownCommand, "unknown text")

-- WR-05: subcommand is case-insensitive, arguments keep their case
local got
ns.SlashHandlers.echoargs = function(rest) got = rest end
slash("EchoArgs u:MyStory")
T.eq(got, "u:MyStory", "slash args keep case")
ns.SlashHandlers.echoargs = nil

-- 4. compartment and binding entry points
LMTYAS_OnAddonCompartmentClick("lmtyas", "LeftButton")
T.eq(ns.LibraryUI.frame:IsShown(), true, "compartment shows")
LMTYAS_OnAddonCompartmentClick("lmtyas", "LeftButton")
T.eq(ns.LibraryUI.frame:IsShown(), false, "compartment hides")
LMTYAS_OnAddonCompartmentEnter("lmtyas", {})
T.eq(GameTooltip.lines[1], "Let Me Tell You A Story", "tooltip title")
T.eq(GameTooltip.lines[2], ns.Copy.tipCompartment, "tooltip line")
T.eq(GameTooltip.shown, true, "tooltip shown")
LMTYAS_OnAddonCompartmentLeave("lmtyas", {})
T.eq(GameTooltip.shown, false, "tooltip hidden")
T.eq(type(LMTYAS_Toggle), "function", "LMTYAS_Toggle global")
T.eq(BINDING_NAME_LMTYAS_TOGGLE, "Show / hide prompter", "binding name")

-- 5. nothing sent
T.eq(#WowStub.calls, 0, "no chat sent")

return T.failures()
