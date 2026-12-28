-- Native Esc > Options > AddOns category. Every setting applies at once. Never sends chat.
local _, ns = ...
local Copy = ns.Copy

local S = {}
ns.SettingsUI = S

local function register()
  if S.category then return end
  if type(Settings) ~= "table" or not Settings.RegisterVerticalLayoutCategory then return end

  S.category, S.layout = Settings.RegisterVerticalLayoutCategory(Copy.title)

  -- Opacity: integer percent proxy (70..100 step 5); stored as 0.70..1.00.
  local opacity = Settings.RegisterProxySetting(S.category, "LMTYAS_OPACITY", Settings.VarType.Number,
    Copy.opacityLabel, math.floor(ns.Style.DEFAULT_OPACITY * 100 + 0.5),
    function() return math.floor(ns.Style.opacity * 100 + 0.5) end,
    function(pct) ns.Style.SetOpacity(type(pct) == "number" and pct / 100 or nil) end)
  local sliderOptions = Settings.CreateSliderOptions(math.floor(ns.Style.MIN_OPACITY * 100 + 0.5), math.floor(ns.Style.MAX_OPACITY * 100 + 0.5), 5)
  if MinimalSliderWithSteppersMixin then
    sliderOptions:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v) return v .. "%" end)
  end
  Settings.CreateSlider(S.category, opacity, sliderOptions,
    Copy.opacityHelp)

  -- Text size: account-wide in LMTYAS_DB.ui. The native Defaults button resets opacity, text size
  -- and the three checkboxes at the end; Tell as and minimap use Settings.CannotDefault so Defaults never touches them.
  local textSize = Settings.RegisterAddOnSetting(S.category, "LMTYAS_TEXTSIZE", "textSize", ns.DB.ui,
    Settings.VarType.String, Copy.textSizeLabel, "normal")
  textSize:SetValueChangedCallback(function(_, value) ns.Style.SetTextSize(value) end)
  Settings.CreateDropdown(S.category, textSize, function()
    local container = Settings.CreateControlTextContainer()
    container:Add("small", Copy.textSmall)
    container:Add("normal", Copy.textNormal)
    container:Add("large", Copy.textLarge)
    return container:GetData()
  end, Copy.textSizeHelp)

  -- Tell as: per character (LMTYAS_CharDB.tellAs) through the Library's deferred-apply path.
  local tellAs = Settings.RegisterProxySetting(S.category, "LMTYAS_TELLAS", Settings.VarType.String,
    Copy.tellAsLabel, Settings.CannotDefault,
    function() return ns.Voice.GetTellAs() end,
    function(v) ns.LibraryUI:SetTellAs(v) end)
  Settings.CreateDropdown(S.category, tellAs, function()
    local container = Settings.CreateControlTextContainer()
    for _, o in ipairs(ns.Voice.TellAsOptions()) do container:Add(o.value, o.label) end
    return container:GetData()
  end, Copy.tellAsHelp)

  -- Minimap button: same hide flag and SetHidden path as /lmtyas minimap.
  S.minimap = Settings.RegisterProxySetting(S.category, "LMTYAS_MINIMAP", Settings.VarType.Boolean,
    Copy.minimapLabel, Settings.CannotDefault,
    function() return ns.DB.minimap.hide ~= true end,
    function(shown)
      ns.DB.minimap.hide = not shown
      if ns.MinimapButton and ns.MinimapButton.SetHidden then ns.MinimapButton:SetHidden(not shown) end
    end)
  Settings.CreateCheckbox(S.category, S.minimap, Copy.minimapHelp)

  -- What lmtyas shows by itself: account-wide in LMTYAS_DB.ui, on from the start.
  local function showCheck(variable, key, label, help, apply)
    local setting = Settings.RegisterAddOnSetting(S.category, variable, key, ns.DB.ui,
      Settings.VarType.Boolean, label, true)
    setting:SetValueChangedCallback(apply)
    Settings.CreateCheckbox(S.category, setting, help)
  end
  showCheck("LMTYAS_REPLIES", "showReplies", Copy.repliesLabel, Copy.repliesHelp, ns.Replies.Activate)
  showCheck("LMTYAS_PACE", "showPace", Copy.paceLabel, Copy.paceHelp, ns.Pace.Apply)
  showCheck("LMTYAS_OFFER", "showOffer", Copy.offerLabel, Copy.offerHelp, ns.Offer.Apply)

  -- Reset all data: the stock button row; always goes through the confirmation popup.
  if S.layout and CreateSettingsButtonInitializer then
    S.layout:AddInitializer(CreateSettingsButtonInitializer(Copy.resetLabel, Copy.resetLabel,
      function() ns.ResetAll() end, Copy.resetHelp, false))
  end

  Settings.RegisterAddOnCategory(S.category)
end

ns.Events:On("DB_READY", register)

-- Single settings opener, used by the slash command and the minimap right-click.
function S:Open()
  if InCombatLockdown() then
    ns.Print(Copy.settingsCombat)
    return false
  end
  if S.category then
    local ok = pcall(function() Settings.OpenToCategory(S.category:GetID()) end)
    if ok then return true end
  end
  ns.Print(Copy.settingsUnavailable)
  return false
end

ns.SlashHandlers.settings = function() S:Open() end
