-- Minimal WoW API stub for offline tests. Frames only record, never draw.
WowStub = { calls = {}, pendingTimers = {}, timerDelays = {}, timersForbidden = false, printed = {}, errors = {}, frames = {}, namedFrames = {} }
WowStub.state = {
  lockdown = false, inCombat = false, targetExists = false,
  playerName = "Tjoff", secret = false, inInstance = false, inGroup = false, emoteReturn = false, blockSends = false, restricted = false,
  race = nil, raceName = nil, faction = nil,
}

local frameMT = {}
frameMT.__index = function(_, k)
  local m = rawget(frameMT, k)
  if m then return m end
  -- Template child regions (e.g. TitleText) are properties, not methods.
  if k == "TitleText" or k:find("^[a-z_]") then return nil end
  return function() end
end

-- As in the client, SetScript removes the hooks that were there.
function frameMT.SetScript(self, name, fn) self._scripts[name] = fn; self._hooks[name] = nil end
function frameMT.GetScript(self, name) return self._scripts[name] end
function frameMT.HookScript(self, name, fn)
  self._hooks[name] = self._hooks[name] or {}
  table.insert(self._hooks[name], fn)
end
local function runScript(self, name)
  local fn = self._scripts[name]
  if fn then fn(self) end
  for _, h in ipairs(self._hooks[name] or {}) do h(self) end
end
function WowStub.Enter(f) runScript(f, "OnEnter") end
function WowStub.Leave(f) runScript(f, "OnLeave") end
function frameMT.Show(self)
  local was = self._shown
  self._shown = true
  if not was then runScript(self, "OnShow") end
end
function frameMT.Hide(self)
  local was = self._shown
  self._shown = false
  if was then runScript(self, "OnHide") end
end
function frameMT.ClearAllPoints(self) self._points = {} end
function frameMT.SetPoint(self, point, a, b, c, d)
  local rel, relPoint, x, y
  if type(a) == "number" or a == nil then
    rel, relPoint, x, y = UIParent, point, a or 0, b or 0
  elseif type(b) == "string" then
    rel, relPoint, x, y = a, b, c or 0, d or 0
  else
    rel, relPoint, x, y = a, point, b or 0, c or 0
  end
  self._points = rawget(self, "_points") or {}
  table.insert(self._points, { point, rel, relPoint, x, y })
end
function frameMT.GetPoint(self, i)
  local p = (rawget(self, "_points") or {})[i or 1]
  if not p then return nil end
  return p[1], p[2], p[3], p[4], p[5]
end
function frameMT.SetDontSavePosition(self, v) self._dontSavePosition = v end
function frameMT.StartSizing(self, corner) self._sizing = corner end
function frameMT.SetResizeBounds(self, minW, minH, maxW, maxH) self._bounds = { minW, minH, maxW, maxH } end
function frameMT.GetEffectiveScale() return 1 end
function frameMT.GetCenter() return 100, 100 end
function frameMT.IsShown(self) return self._shown end
function frameMT.IsVisible(self)
  local parent = rawget(self, "_parent")
  return self._shown and (parent == nil or parent:IsVisible())
end
function frameMT.RegisterUnitEvent(self, e, unit) self._events[e] = unit end
function frameMT.RegisterEvent(self, e) self._events[e] = true end
function frameMT.UnregisterEvent(self, e) self._events[e] = nil end
function frameMT.SetText(self, s)
  self._text = s
  -- A button writes its text into its own font string.
  local fs = rawget(self, "_fontString")
  if fs then fs._text = s end
end
function frameMT.SetFontString(self, fs) self._fontString = fs end
function frameMT.GetFontString(self) return rawget(self, "_fontString") end
function frameMT.SetShown(self, v) if v then self:Show() else self:Hide() end end
function frameMT.GetText(self) return self._text end
function frameMT.SetEnabled(self, v) self._enabled = v and true or false end
function frameMT.IsEnabled(self) return self._enabled end
function frameMT.Enable(self) self._enabled = true end
function frameMT.Disable(self) self._enabled = false end
function frameMT.SetDataProvider(self, dp, retain) self._dp = dp; self._retained = retain == true end
function frameMT.SetChecked(self, v) self._checked = v and true or false end
function frameMT.GetChecked(self) return rawget(self, "_checked") == true end
function frameMT.ScrollToElementDataIndex(self, i, align) self._scrollTo = { index = i, align = align } end
-- The rows in view are those a spec puts in list._rows, made by WowStub.InitRows.
function frameMT.ForEachFrame(self, fn)
  for i, row in ipairs(rawget(self, "_rows") or {}) do
    if fn(row, self._dp.elements[i]) then return end
  end
end
-- Which rows are on screen is not laid out here: a spec says so with list._inView.
function frameMT.FindFrameByPredicate(self) if rawget(self, "_inView") ~= false then return self end end
function frameMT.GetStringHeight() return 14 end
-- 7 px per character is on the wide side for the 12 px button font.
function frameMT.GetStringWidth(self) return #tostring(rawget(self, "_text") or "") * 7 end
function frameMT.GetWidth(self) return rawget(self, "_w") or 400 end
function frameMT.GetHeight(self) return rawget(self, "_h") or 300 end
function frameMT.SetSize(self, w, h) self._w, self._h = w, h end
function frameMT.SetWidth(self, w) self._w = w end
function frameMT.SetHeight(self, h) self._h = h end
function frameMT.SetTextColor(self, r, g, b) self._color = { r = r, g = g, b = b } end
function frameMT.SetAlpha(self, a) self._alpha = a end
function frameMT.FullUpdate(self) self._full = (rawget(self, "_full") or 0) + 1 end
function frameMT.ReinitializeFrames(self) self._reinit = (rawget(self, "_reinit") or 0) + 1 end

local function newFrame()
  local f = setmetatable({ _scripts = {}, _hooks = {}, _events = {}, _shown = true, _enabled = true }, frameMT)
  table.insert(WowStub.frames, f)
  return f
end
function frameMT.CreateFontString() return newFrame() end
function frameMT.CreateTexture() return newFrame() end
function frameMT.CreateLine() return newFrame() end
function frameMT.SetColorTexture(self, r, g, b, a) self._tex = { r = r, g = g, b = b, a = a } end
function frameMT.SetGradient(self, orient, minColor, maxColor)
  self._gradient = { orient = orient, min = minColor, max = maxColor }
end
function frameMT.SetFontObject(self, fo) self._fontObject = fo end
function frameMT.SetJustifyH(self, side) self._justifyH = side end
function frameMT.SetFont(self, path, size, flags) self._font = { path, size, flags } end
function frameMT.GetFont(self)
  local f = rawget(self, "_font")
  if not f then return nil end
  return f[1], f[2], f[3]
end

function frameMT.GetFrameLevel() return 1 end
function frameMT.SetFrameStrata(self, s) self._strata = s end
function frameMT.GetFrameStrata(self) return rawget(self, "_strata") or "MEDIUM" end
function frameMT.SetToplevel(self, v) self._toplevel = v and true or false end
function frameMT.GetParent(self) return rawget(self, "_parent") end
function frameMT.SetParent(self, parent) self._parent = parent end
function frameMT.Raise(self) WowStub.raised = self end
function frameMT.IsToplevel(self) return rawget(self, "_toplevel") == true end
function frameMT.SetNormalFontObject(self, fo) self._normalFont = fo end
function frameMT.SetHighlightFontObject(self, fo) self._highlightFont = fo end
function frameMT.SetDisabledFontObject(self, fo) self._disabledFont = fo end

function frameMT.SetMaxBytes(self, n) self._maxBytes = n end

-- Menu root: records the elements a generator adds. pick() does what a click on the item would do.
local function menuRoot(items)
  local function add(list, text, a, b)
    local item = { text = text, enabled = true, fn = b or a }
    function item.SetEnabled(self, v) self.enabled = v and true or false end
    function item.SetTooltip(self, fn) self.tooltip = fn end
    function item.pick() if item.enabled and item.fn then item.fn() end end
    function item.tip()
      GameTooltip:SetOwner(item)
      if item.tooltip then item.tooltip(GameTooltip, item) end
      return GameTooltip.lines
    end
    item.items = {} -- a submenu
    local function addSub(_, ...) return add(item.items, ...) end
    item.CreateButton, item.CreateRadio, item.CreateCheckbox = addSub, addSub, addSub
    table.insert(list, item)
    return item
  end
  local function addTop(_, ...) return add(items, ...) end
  return { CreateButton = addTop, CreateRadio = addTop, CreateCheckbox = addTop }
end
-- Presses a DropdownButton and returns its menu items.
function WowStub.OpenMenu(button)
  if not button:IsEnabled() then return {} end
  runScript(button, "OnMouseDown")
  local items = {}
  button._menu(button, menuRoot(items))
  return items
end
-- Clicks the item with this label in the button's menu.
function WowStub.PickMenu(button, label)
  for _, item in ipairs(WowStub.OpenMenu(button)) do
    if item.text == label then return item.pick() end
  end
  error("no menu item " .. label)
end
AnchorUtil = { CreateAnchor = function(...) return { ... } end }
C_Texture = { GetAtlasInfo = function(name) return not WowStub.state.noAtlas and { name = name } or nil end }
function frameMT.SetAtlas(self, a) self._atlas = a end
function frameMT.SetTexture(self, t) self._texture = t end

function CreateFrame(kind, name, parent, template)
  local f = newFrame()
  f._parent = parent
  f.GetName = function() return name end
  if kind == "DropdownButton" then
    -- The client generates at once when the button is shown, also at load time.
    f.SetupMenu = function(self, fn) self._menu = fn; fn(self, menuRoot({})) end
    f.SetMenuAnchor = function(self, anchor) self._menuAnchor = anchor end
  end
  if template == "ScrollingEditBoxTemplate" then
    -- Mixin surface of Blizzard's ScrollingEditBoxTemplate that the addon touches.
    f._editBox = newFrame()
    f._callbacks = {}
    f.GetEditBox = function(self) return self._editBox end
    f.GetScrollBox = function() return newFrame() end
    f.RegisterCallback = function(self, event, fn, owner)
      self._callbacks[event] = { fn = fn, owner = owner }
    end
  end
  if name then
    _G[name] = f
    WowStub.namedFrames[name] = f
  end
  return f
end

-- Fires a ScrollingEditBoxTemplate callback the way the mixin does: fn(owner, ...).
function WowStub.FireCallback(frame, event, ...)
  local cb = frame._callbacks and frame._callbacks[event]
  if cb then cb.fn(cb.owner, ...) end
end

-- ScrollBox / DataProvider stubs: they record what the addon wires up, nothing is laid out.
function CreateDataProvider(tbl)
  return { elements = tbl, GetSize = function() return #tbl end }
end
function CreateScrollBoxListLinearView()
  local view = {}
  function view.SetElementInitializer(self, _, fn) self._init = fn end
  function view.SetElementExtentCalculator(self, fn) self._extent = fn end
  return view
end
ScrollUtil = {
  InitScrollBoxListWithScrollBar = function(box, _, view) box._view = view end,
  RegisterScrollBoxWithScrollBar = function(scrollBox, bar) scrollBox._bar = bar end,
}
ScrollBoxConstants = { UpdateImmediately = true, NoScrollInterpolation = true, RetainScrollPosition = true, AlignNearest = -1 }

-- Creates one fake row frame per element and runs the initializer on it.
function WowStub.InitRows(box)
  local out = {}
  for i, element in ipairs(box._dp.elements) do
    local row = newFrame()
    box._view._init(row, element)
    out[i] = row
  end
  return out
end

function WowStub.Extent(box, i)
  return box._view._extent(i, box._dp.elements[i])
end

StaticPopupDialogs = {}
WowStub.popups = {}
WowStub.popupArgs = {}
function StaticPopup_Show(name, text_arg1, _, data)
  table.insert(WowStub.popups, name)
  table.insert(WowStub.popupArgs, { name = name, text_arg1 = text_arg1, data = data })
  return newFrame()
end
YES = "Yes"
NO = "No"

UIParent = newFrame()
UIParent._w, UIParent._h = 1920, 1080
Minimap = newFrame()
Minimap._w, Minimap._h = 140, 140
WowStub.cursor = { x = 0, y = 0 }
function GetCursorPosition() return WowStub.cursor.x, WowStub.cursor.y end
UISpecialFrames = {}
SlashCmdList = {}

function WowStub.Fire(event, ...)
  for _, f in ipairs(WowStub.frames) do
    local wants = f._events[event] -- true, or the one unit it hears
    if wants and (wants == true or wants == ...) and f._scripts.OnEvent then
      f._scripts.OnEvent(f, event, ...)
    end
  end
end

function frameMT.RegisterForClicks(self, ...) self._clicks = { ... } end

function WowStub.Click(f, mouseButton)
  if type(f) == "string" then f = _G[f] end
  local h = f._scripts.OnClick
  if h then h(f, mouseButton or "LeftButton", false) end
end

C_ChatInfo = {
  SendChatMessage = function(...)
    if WowStub.state.blockSends then
      WowStub.Fire("ADDON_ACTION_BLOCKED", "lmtyas", "UNKNOWN()")
      return
    end
    table.insert(WowStub.calls, { fn = "SendChatMessage", args = { ... } })
  end,
  PerformEmote = function(...)
    table.insert(WowStub.calls, { fn = "PerformEmote", args = { ... } })
    return WowStub.state.emoteReturn
  end,
  InChatMessagingLockdown = function() return WowStub.state.lockdown end,
}

MinimalSliderWithSteppersMixin = { Label = { Right = "Right" } }
WowStub.reloads = 0
function ReloadUI() WowStub.reloads = WowStub.reloads + 1 end
function CreateSettingsButtonInitializer(name, text, click, tooltip, tags)
  return { name = name, text = text, click = click, tooltip = tooltip, tags = tags }
end
WowStub.settings = { initializers = {}, checkboxes = {}, categories = {}, registered = {}, proxies = {}, addons = {}, sliders = {}, dropdowns = {}, opened = {} }
Settings = {
  VarType = { Number = "number", String = "string", Boolean = "boolean" },
  RegisterVerticalLayoutCategory = function(name)
    local c = { name = name, GetID = function() return "LMTYAS_CAT" end }
    local layout = { AddInitializer = function(_, i) table.insert(WowStub.settings.initializers, i) end }
    table.insert(WowStub.settings.categories, c)
    return c, layout
  end,
  RegisterProxySetting = function(category, variable, varType, name, default, get, set)
    local s = { category = category, variable = variable, varType = varType, name = name, default = default,
      getValue = get, setValue = set }
    s.GetValue = function() return get() end
    s.NotifyUpdate = function(self) self.notified = (self.notified or 0) + 1 end
    s.SetValue = function(_, v) set(v) end
    table.insert(WowStub.settings.proxies, s)
    return s
  end,
  RegisterAddOnSetting = function(category, variable, key, tbl, varType, name, default)
    if tbl[key] == nil then tbl[key] = default end
    local s = { category = category, variable = variable, key = key, tbl = tbl, varType = varType, name = name,
      default = default }
    s.SetValueChangedCallback = function(self, fn) self._cb = fn end
    s.GetValue = function() return tbl[key] end
    s.SetValue = function(self, v)
      tbl[key] = v
      if self._cb then self._cb(self, v) end
    end
    table.insert(WowStub.settings.addons, s)
    return s
  end,
  CreateSliderOptions = function(min, max, step)
    return { minValue = min, maxValue = max, steps = step,
      SetLabelFormatter = function(self, pos, fn) self._fmt = { pos = pos, fn = fn } end }
  end,
  CreateSlider = function(category, setting, options, tooltip)
    table.insert(WowStub.settings.sliders, { setting = setting, options = options, tooltip = tooltip })
  end,
  CreateCheckbox = function(category, setting, tooltip)
    table.insert(WowStub.settings.checkboxes, { setting = setting, tooltip = tooltip })
  end,
  CreateDropdown = function(category, setting, optionsFn, tooltip)
    table.insert(WowStub.settings.dropdowns, { setting = setting, optionsFn = optionsFn, tooltip = tooltip })
  end,
  CreateControlTextContainer = function()
    return {
      _list = {},
      Add = function(self, value, label) table.insert(self._list, { value = value, label = label }) end,
      GetData = function(self) return self._list end,
    }
  end,
  RegisterAddOnCategory = function(category) table.insert(WowStub.settings.registered, category) end,
  KEYBINDINGS_CATEGORY_ID = 99,
  OpenToCategory = function(id, name)
    if WowStub.settings.openError then error("OpenToCategory failed") end
    table.insert(WowStub.settings.opened, id)
    table.insert(WowStub.settings.openedNames, name)
  end,
}
WowStub.settings.openedNames = {}
SettingsPanel = { Open = function() if WowStub.settings.panelError then error("Open failed") end end }
WowStub.bindings = {}
function GetBindingKey(action) return WowStub.bindings[action] end
-- The short form is a stand-in; the client's own abbreviations are checked in-game.
function GetBindingText(key, abbreviate)
  if not abbreviate then return key end
  return (key:gsub("CTRL%-", "c-"):gsub("SHIFT%-", "s-"):gsub("ALT%-", "a-"))
end

Enum = {
  AddOnRestrictionType = { Chat = 5 },
  AddOnRestrictionState = { Active = 2 },
}
C_RestrictedActions = {
  GetAddOnRestrictionState = function() return WowStub.state.restricted and 2 or 0 end,
}
function geterrorhandler()
  return function(err) table.insert(WowStub.errors, tostring(err)); return err end
end

local function guardTimer()
  if WowStub.timersForbidden then error("timer forbidden") end
end
C_Timer = {
  After = function(delay, fn)
    guardTimer(); table.insert(WowStub.pendingTimers, fn)
    table.insert(WowStub.timerDelays, delay)
  end,
  NewTimer = function(_, fn)
    guardTimer(); table.insert(WowStub.pendingTimers, fn); return {}
  end,
  NewTicker = function(_, fn)
    guardTimer(); table.insert(WowStub.pendingTimers, fn); return {}
  end,
}
function WowStub.RunTimers()
  local p = WowStub.pendingTimers
  WowStub.pendingTimers = {}
  WowStub.timerDelays = {}
  for _, fn in ipairs(p) do fn() end
end

GameTooltip = { lines = {} }
function GameTooltip:SetOwner(o, a) self.owner = o; self.anchor = a; self.lines = {} end
function GameTooltip:SetText(s) table.insert(self.lines, s) end
function GameTooltip:AddLine(s) table.insert(self.lines, s) end
function GameTooltip:Show() self.shown = true end
function GameTooltip:Hide() self.shown = false end

function UnitName() return WowStub.state.playerName, WowStub.state.surname end
function UnitRace(unit)
  if unit ~= "player" or WowStub.state.race == nil then return nil end
  return WowStub.state.raceName or WowStub.state.race, WowStub.state.race, 1
end
function UnitFactionGroup(unit)
  if unit ~= "player" then return nil end
  return WowStub.state.faction, WowStub.state.faction
end
function UnitGUID() return "Player-0000-00000000" end
function issecretvalue() return WowStub.state.secret == true end
-- Fires the player's own chat echo (payload order: text, name, ..., guid is the 12th value).
function WowStub.Echo(kind, text, guid)
  local event = kind == "say" and "CHAT_MSG_SAY" or "CHAT_MSG_EMOTE"
  WowStub.Fire(event, text, "Tjoff", "", "", "Tjoff", "", 0, 0, "", 0, 1, guid or UnitGUID())
end
function UnitExists() return WowStub.state.targetExists end
function InCombatLockdown() return WowStub.state.inCombat end
function IsInInstance() return WowStub.state.inInstance end
function IsInGroup() return WowStub.state.inGroup end
function GetBuildInfo() return "1.60.1", "70959", "Nov 2026", 16001 end
-- Effects on the player: state.auras = { [spellId] = name }. state.pos = { x, y, z, map }.
C_UnitAuras = {
  GetPlayerAuraBySpellID = function(id)
    local name = (WowStub.state.auras or {})[id]
    return name and { name = name, spellId = id } or nil
  end,
  GetAuraDataByIndex = function(_, i)
    local ids = {}
    for id in pairs(WowStub.state.auras or {}) do ids[#ids + 1] = id end
    table.sort(ids)
    return C_UnitAuras.GetPlayerAuraBySpellID(ids[i])
  end,
}
function UnitPosition() return unpack(WowStub.state.pos or {}) end
function IsPlayerMoving() return WowStub.state.moving == true end
function GetTime() return WowStub.now or 0 end
time = os.time
date = os.date
function GetZoneText() return WowStub.state.zone or "Stub Zone" end
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
tinsert = table.insert

WowStub.rawPrint = print
function print(...)
  local parts = {}
  for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
  table.insert(WowStub.printed, table.concat(parts, " "))
end

NORMAL_FONT_COLOR = { r = 1, g = 0.82, b = 0 }
HIGHLIGHT_FONT_COLOR = { r = 1, g = 1, b = 1 }
RED_FONT_COLOR = { r = 1, g = 0.1, b = 0.1 }
GRAY_FONT_COLOR = { r = 0.5, g = 0.5, b = 0.5 }
ORANGE_FONT_COLOR = { r = 1, g = 0.5, b = 0.25 }
DISABLED_FONT_COLOR = { r = 0.5, g = 0.5, b = 0.5 }
function CreateColor(r, g, b, a) return { r = r, g = g, b = b, a = a } end
function CreateFont(name)
  local f = newFrame()
  if name then _G[name] = f end
  return f
end
for fontName, size in pairs({
  GameFontHighlight = 12, GameFontNormal = 12, GameFontDisable = 12,
  GameFontNormalLarge = 16, GameFontNormalSmall = 10, GameFontHighlightSmall = 10, GameFontDisableSmall = 10,
}) do
  CreateFont(fontName):SetFont("Fonts\FRIZQT__.TTF", size, "")
end

T = { _fail = 0 }
function T.eq(a, b, label)
  if a ~= b then
    T._fail = T._fail + 1
    WowStub.rawPrint(("FAIL: %s (expected %s got %s)"):format(tostring(label), tostring(b), tostring(a)))
  end
end
function T.ok(c, label)
  if not c then
    T._fail = T._fail + 1
    WowStub.rawPrint(("FAIL: %s (expected truthy got %s)"):format(tostring(label), tostring(c)))
  end
end
function T.failures() return T._fail end
