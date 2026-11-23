local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local W = WowStub.settings
T.eq(#W.categories, 1, "one category")
T.eq(W.categories[1] and W.categories[1].name, "Let Me Tell You A Story", "category name")
T.eq(W.registered[1], W.categories[1], "category registered")

local p = W.proxies[1]
T.ok(p ~= nil, "proxy exists")
if not p then return T.failures() end
T.eq(p.variable, "LMTYAS_OPACITY", "proxy variable")
T.eq(p.name, "Background opacity", "proxy name")
T.eq(p.varType, Settings.VarType.Number, "proxy type")
T.eq(p.default, 80, "proxy default")
local sl = W.sliders[1]
T.eq(sl.options.minValue, 40, "slider min")
T.eq(sl.options.maxValue, 100, "slider max")
T.eq(sl.options.steps, 5, "slider step")
T.eq(sl.options._fmt.fn(80), "80%", "label formatter")
T.eq(sl.tooltip, "Changes the window background only. Text and buttons stay fully visible.", "slider tooltip")

T.eq(p.getValue(), 80, "getter default")
p.setValue(40)
T.eq(ns.DB.ui.opacity, 0.4, "setter 40")
T.ok(#ns.Style.fills > 0, "fills exist")
for _, bg in ipairs(ns.Style.fills) do T.eq(bg._tex.a, 0.4, "fill live") end
p.setValue(7)
T.eq(ns.DB.ui.opacity, 0.4, "setter 7 clamps")
p.setValue(100)
T.eq(ns.DB.ui.opacity, 1, "setter 100")
p.setValue(0 / 0)
T.eq(ns.DB.ui.opacity, 0.8, "setter nan")
p.setValue(55)
T.eq(p.getValue(), 55, "getter after 55")

local a = W.addons[1]
T.ok(a ~= nil, "addon setting exists")
if not a then return T.failures() end
T.eq(a.variable, "LMTYAS_TEXTSIZE", "ts variable")
T.eq(a.key, "textSize", "ts key")
T.ok(a.tbl == ns.DB.ui, "ts table")
T.eq(a.varType, Settings.VarType.String, "ts type")
T.eq(a.name, "Text size", "ts name")
T.eq(a.default, "normal", "ts default")
local dd = W.dropdowns[1]
T.eq(dd.tooltip, "Size of the story lines in the prompter and the Background sheet.", "dd tooltip")
local opts = dd.optionsFn()
T.eq(#opts, 3, "three options")
T.eq(opts[1].value .. opts[1].label, "smallSmall", "opt 1")
T.eq(opts[2].value .. opts[2].label, "normalNormal", "opt 2")
T.eq(opts[3].value .. opts[3].label, "largeLarge", "opt 3")
a:SetValue("large")
T.eq(ns.UI.BADGE_W, 56, "large badge")
T.eq(ns.DB.ui.textSize, "large", "large persisted")
a:SetValue("bogus")
T.eq(ns.DB.ui.textSize, "normal", "bogus corrected")
T.eq(ns.UI.BADGE_W, 48, "normal badge")

-- Re-init registers no second category
ns.DB:Init()
T.eq(#W.categories, 1, "still one category")

-- Slash
local callsBefore = #WowStub.calls
SlashCmdList["LMTYAS"]("settings")
T.eq(#W.opened, 1, "opened once")
T.eq(W.opened[1], "LMTYAS_CAT", "opened id")
T.eq(#WowStub.calls, callsBefore, "no chat calls")

-- In combat the panel is not opened and the slash handler does not raise (WR-03).
WowStub.printed = {}
WowStub.state.inCombat = true
SlashCmdList["LMTYAS"]("settings")
T.eq(#W.opened, 1, "not opened in combat")
T.eq(WowStub.printed[1], "lmtyas: options are not available yet.", "combat fallback message")
WowStub.state.inCombat = false

-- A failing OpenToCategory is caught and falls back to the message.
local realOpen = Settings.OpenToCategory
Settings.OpenToCategory = function() error("boom") end
WowStub.printed = {}
SlashCmdList["LMTYAS"]("settings")
T.eq(WowStub.printed[1], "lmtyas: options are not available yet.", "error fallback message")
Settings.OpenToCategory = realOpen

WowStub.printed = {}
SlashCmdList["LMTYAS"]("bogus")
T.eq(WowStub.printed[1], "lmtyas: /lmtyas to open or close the window.", "help 1")
T.eq(WowStub.printed[2], "lmtyas: /lmtyas settings opens the options.", "help 2")

return T.failures()
