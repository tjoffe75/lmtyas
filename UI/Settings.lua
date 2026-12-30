-- Native Esc > Options > AddOns category, and the settings themselves. Every setting applies at once. Never sends chat.
local _, ns = ...
local Copy = ns.Copy

local S = {}
ns.SettingsUI = S
S.settings = {} -- key -> setting, for the page in the main window (UI/SettingsPage.lua)

-- A share (0.70 to 1.00) as whole percent.
local function percent(v) return math.floor(v * 100 + 0.5) end

-- The dropdowns ask for their choices when they open. fill(container) adds them.
local function dropdown(setting, help, fill)
  Settings.CreateDropdown(S.category, setting, function()
    local container = Settings.CreateControlTextContainer()
    fill(container)
    return container:GetData()
  end, help)
end

local function addOpacity()
  local Style = ns.Style
  local setting = Settings.RegisterProxySetting(S.category, "LMTYAS_OPACITY", Settings.VarType.Number,
    Copy.opacityLabel, percent(Style.DEFAULT_OPACITY),
    function() return percent(Style.opacity) end,
    function(pct) Style.SetOpacity(type(pct) == "number" and pct / 100 or nil) end)
  S.settings.opacity = setting
  local options = Settings.CreateSliderOptions(percent(Style.MIN_OPACITY), percent(Style.MAX_OPACITY), 5)
  if MinimalSliderWithSteppersMixin then
    options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v) return v .. "%" end)
  end
  Settings.CreateSlider(S.category, setting, options, Copy.opacityHelp)
end

local function addTextSize()
  local setting = Settings.RegisterAddOnSetting(S.category, "LMTYAS_TEXTSIZE", "textSize", ns.DB.ui,
    Settings.VarType.String, Copy.textSizeLabel, "normal")
  S.settings.textSize = setting
  setting:SetValueChangedCallback(function(_, value) ns.Style.SetTextSize(value) end)
  dropdown(setting, Copy.textSizeHelp, function(container)
    container:Add("small", Copy.textSmall)
    container:Add("normal", Copy.textNormal)
    container:Add("large", Copy.textLarge)
  end)
end

-- One per character. The Library puts it to use when a telling is not disturbed by it.
local function addTellAs()
  local setting = Settings.RegisterProxySetting(S.category, "LMTYAS_TELLAS", Settings.VarType.String,
    Copy.tellAsLabel, Settings.CannotDefault,
    function() return ns.Voice.GetTellAs() end,
    function(v) ns.LibraryUI:SetTellAs(v) end)
  S.settings.tellAs = setting
  dropdown(setting, Copy.tellAsHelp, function(container)
    for _, o in ipairs(ns.Voice.TellAsOptions()) do container:Add(o.value, o.label) end
  end)
end

-- The same flag as /lmtyas minimap.
local function addMinimap()
  S.minimap = Settings.RegisterProxySetting(S.category, "LMTYAS_MINIMAP", Settings.VarType.Boolean,
    Copy.minimapLabel, Settings.CannotDefault,
    function() return ns.DB.minimap.hide ~= true end,
    function(shown)
      ns.DB.minimap.hide = not shown
      if ns.MinimapButton and ns.MinimapButton.SetHidden then ns.MinimapButton:SetHidden(not shown) end
    end)
  S.settings.minimap = S.minimap
  Settings.CreateCheckbox(S.category, S.minimap, Copy.minimapHelp)
end

-- On from the start, and the same for all characters.
local function addCheck(name, variable, key, label, help, apply)
  local setting = Settings.RegisterAddOnSetting(S.category, variable, key, ns.DB.ui,
    Settings.VarType.Boolean, label, true)
  S.settings[name] = setting
  setting:SetValueChangedCallback(apply)
  Settings.CreateCheckbox(S.category, setting, help)
end

-- The game's own Defaults button resets everything but Tell as and the minimap button, which are
-- registered with Settings.CannotDefault.
local function register()
  if S.category then return end
  if type(Settings) ~= "table" or not Settings.RegisterVerticalLayoutCategory then return end
  S.category, S.layout = Settings.RegisterVerticalLayoutCategory(Copy.title)
  addOpacity()
  addTextSize()
  addTellAs()
  addMinimap()
  addCheck("replies", "LMTYAS_REPLIES", "showReplies", Copy.repliesLabel, Copy.repliesHelp, ns.Replies.Activate)
  addCheck("emotes", "LMTYAS_EMOTES", "sendEmotes", Copy.emotesLabel, Copy.emotesHelp,
    function(_, on) ns.Player:SetEmotes(on) end)
  addCheck("pace", "LMTYAS_PACE", "showPace", Copy.paceLabel, Copy.paceHelp, ns.Pace.Apply)
  addCheck("offer", "LMTYAS_OFFER", "showOffer", Copy.offerLabel, Copy.offerHelp, ns.Offer.Apply)
  addCheck("escape", "LMTYAS_ESCAPE", "escapeCloses", Copy.escapeLabel, Copy.escapeHelp, ns.Window.ApplyEscape)
  -- Always goes through the question in ns.ResetAll.
  if S.layout and CreateSettingsButtonInitializer then
    S.layout:AddInitializer(CreateSettingsButtonInitializer(Copy.resetLabel, Copy.resetLabel,
      function() ns.ResetAll() end, Copy.resetHelp, false))
  end
  Settings.RegisterAddOnCategory(S.category)
end

ns.Events:On("DB_READY", register)
