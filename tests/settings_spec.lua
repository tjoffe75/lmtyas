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
T.eq(p.default, 95, "proxy default")
local sl = W.sliders[1]
T.eq(sl.options.minValue, 70, "slider min")
T.eq(sl.options.maxValue, 100, "slider max")
T.eq(sl.options.steps, 5, "slider step")
T.eq(sl.options._fmt.fn(80), "80%", "label formatter")
T.eq(sl.tooltip, "Changes the window background only. Text and buttons stay fully visible.", "slider tooltip")

T.eq(p.getValue(), 95, "getter default")
p.setValue(40)
T.eq(ns.DB.ui.opacity, 0.7, "setter 40 clamps")
T.ok(#ns.Style.fills > 0, "fills exist")
for _, bg in ipairs(ns.Style.fills) do T.eq(bg._tex.a, 0.7, "fill live") end
p.setValue(7)
T.eq(ns.DB.ui.opacity, 0.7, "setter 7 clamps")
p.setValue(100)
T.eq(ns.DB.ui.opacity, 1, "setter 100")
p.setValue(0 / 0)
T.eq(ns.DB.ui.opacity, 0.95, "setter nan")
p.setValue(75)
T.eq(p.getValue(), 75, "getter after 75")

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
T.eq(ns.UI.NUM_W, 28, "large number column")
T.eq(ns.DB.ui.textSize, "large", "large persisted")
a:SetValue("bogus")
T.eq(ns.DB.ui.textSize, "normal", "bogus corrected")
T.eq(ns.UI.NUM_W, 24, "normal number column")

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
T.eq(WowStub.printed[1], "lmtyas: options can't be opened in combat.", "combat fallback message")
WowStub.state.inCombat = false

-- Minimap right-click opens the options; left-click opens and closes the addon.
local mbtn = ns.MinimapButton.button
ns.UI:Hide()
local openedBefore, callsBefore2 = #W.opened, #WowStub.calls
WowStub.Click(mbtn, "RightButton")
T.eq(#W.opened, openedBefore + 1, "right-click opens settings")
T.eq(W.opened[#W.opened], "LMTYAS_CAT", "right-click category id")
T.ok(not ns.UI:IsShown(), "right-click does not toggle prompter")
WowStub.Click(mbtn)
T.ok(ns.LibraryUI.frame:IsShown(), "left-click opens the Library")
WowStub.Click(mbtn)
T.ok(not ns.LibraryUI.frame:IsShown(), "left-click closes it")
T.eq(#W.opened, openedBefore + 1, "left-click does not open settings")
WowStub.printed = {}
WowStub.state.inCombat = true
WowStub.Click(mbtn, "RightButton")
T.eq(#W.opened, openedBefore + 1, "right-click in combat refused")
T.eq(WowStub.printed[1], "lmtyas: options can't be opened in combat.", "right-click combat message")
T.eq(ns.SettingsUI:Open(), false, "Open false in combat")
WowStub.state.inCombat = false
T.eq(ns.SettingsUI:Open(), true, "Open true out of combat")
T.eq(#WowStub.calls, callsBefore2, "minimap sends no chat")
W.opened[#W.opened] = nil
W.opened[#W.opened] = nil

-- A failing OpenToCategory is caught and falls back to the message.
local realOpen = Settings.OpenToCategory
Settings.OpenToCategory = function() error("boom") end
WowStub.printed = {}
SlashCmdList["LMTYAS"]("settings")
T.eq(WowStub.printed[1], "lmtyas: options are not available yet.", "error fallback message")
Settings.OpenToCategory = realOpen

WowStub.printed = {}
SlashCmdList["LMTYAS"]("bogus")
T.eq(#WowStub.printed, 1, "unknown prints one line")
T.eq(WowStub.printed[1], ns.Copy.unknownCommand, "unknown command line")

-- Tell as and minimap controls
local tp, mp = W.proxies[2], W.proxies[3]
T.ok(tp ~= nil and mp ~= nil, "tell as and minimap proxies")
if not (tp and mp) then return T.failures() end
T.eq(tp.variable, "LMTYAS_TELLAS", "tellas variable")
T.eq(tp.default, nil, "tellas cannot default")
T.eq(mp.variable, "LMTYAS_MINIMAP", "minimap variable")
T.eq(mp.default, nil, "minimap cannot default")
T.eq(tp.getValue(), "auto", "tellas getter")
tp.setValue("neutral")
T.eq(LMTYAS_CharDB.tellAs, "neutral", "tellas setter")
T.eq(W.dropdowns[2].tooltip, ns.Copy.tellAsHelp, "tellas tooltip")
T.eq(W.checkboxes[1].tooltip, ns.Copy.minimapHelp, "minimap tooltip")
T.eq(mp.getValue(), true, "minimap shown")
mp.setValue(false)
T.eq(ns.DB.minimap.hide, true, "minimap hidden via setting")
SlashCmdList["LMTYAS"]("minimap")
T.eq(mp.notified, 1, "slash notifies setting")
T.eq(mp.getValue(), true, "slash shown again")

return T.failures()
