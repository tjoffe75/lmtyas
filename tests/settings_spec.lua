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
T.eq(sl.tooltip, ns.Copy.opacityHelp, "slider tooltip")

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

-- The Settings page: the slash command, the minimap button, also in combat
local page, control = LMTYASSettingsFrame, ns.SettingsUI.controls
local callsBefore = #WowStub.calls
SlashCmdList["LMTYAS"]("settings")
T.ok(page:IsShown(), "slash opens the page")
T.eq(#W.opened, 0, "not the game's own")
page:Hide()
local mbtn = ns.MinimapButton.button
ns.UI:Hide()
WowStub.state.inCombat = true
WowStub.Click(mbtn, "RightButton")
WowStub.state.inCombat = false
T.ok(page:IsShown() and not ns.UI:IsShown(), "right-click opens it, in combat too")
WowStub.Click(mbtn)
T.ok(not page:IsShown() and not ns.LibraryUI.frame:IsShown(), "left-click closes the window, whatever page")
WowStub.Click(mbtn)
T.ok(ns.LibraryUI.frame:IsShown(), "and opens it on the Library")
WowStub.Click(ns.Main.tabs.library.settings)
T.ok(page:IsShown() and not ns.LibraryUI.frame:IsShown(), "a tab changes the page")

-- It changes the same settings as the game's page, and shows what they are
T.eq(control.opacity.value:GetText(), "75%", "shows the opacity")
WowStub.Click(control.opacity.more)
T.eq(p.getValue(), 80, "plus")
for _ = 1, 9 do WowStub.Click(control.opacity.less) end
T.eq(p.getValue(), 70, "minus stops at the lowest")
T.eq(control.opacity.less:IsEnabled(), false, "and is grey")
p.setValue(75)
WowStub.Click(control.textSize.large)
T.eq(ns.DB.ui.textSize, "large", "text size")
T.ok(control.textSize.large.lmtyasOn and not control.textSize.normal.lmtyasOn, "the chosen one is lit")
WowStub.Click(control.textSize.normal)
for key, field in pairs({ replies = "showReplies", pace = "showPace", offer = "showOffer" }) do
  WowStub.Click(control[key][false])
  T.eq(ns.DB.ui[field], false, key .. " off")
  WowStub.Click(control[key][true])
  T.eq(ns.DB.ui[field], true, key .. " on")
end
local function escapes()
  local n = 0
  for _, name in ipairs(UISpecialFrames) do if name == "LMTYASMainFrame" then n = n + 1 end end
  return n
end
T.eq(escapes(), 1, "Escape closes the prompter from the start")
WowStub.Click(control.escape[false])
T.eq(escapes(), 0, "and leaves it open when the teller says so")
ns.DB:Init()
T.eq(escapes(), 0, "also after the next login")
WowStub.Click(control.escape[true])
T.eq(escapes(), 1, "and closes it again")
WowStub.Click(control.minimap[false])
T.eq(mbtn:IsShown(), false, "minimap button off")
SlashCmdList["LMTYAS"]("minimap")
T.ok(control.minimap[true].lmtyasOn, "the page follows the slash command")
WowStub.PickMenu(control.tellAs, "Troll")
T.eq(LMTYAS_CharDB.tellAs, "Troll", "Tell as")
T.eq(control.tellAs:GetText(), "Troll", "the button says who")
WowStub.PickMenu(control.tellAs, ns.Voice.TellAsOptions()[1].label)
WowStub.Click(control.keys)
T.eq(W.opened[1], Settings.KEYBINDINGS_CATEGORY_ID, "key bindings")
WowStub.Click(control.reset)
T.eq(WowStub.popupArgs[#WowStub.popupArgs].name, "LMTYAS_RESET", "reset asks first")
T.eq(#WowStub.calls, callsBefore, "nothing is sent")
W.proxies[3].notified = nil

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
