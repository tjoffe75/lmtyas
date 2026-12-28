-- Native Esc > Options > AddOns category: background opacity and text size.
-- Both route through ns.Style, which validates and applies live. Never sends chat.
local _, ns = ...

local S = {}
ns.SettingsUI = S

local CATEGORY_NAME = "Let Me Tell You A Story"

local function register()
  if S.category then return end
  if type(Settings) ~= "table" or not Settings.RegisterVerticalLayoutCategory then return end

  S.category, S.layout = Settings.RegisterVerticalLayoutCategory(CATEGORY_NAME)

  -- Opacity: integer percent proxy (70..100 step 5); stored as 0.70..1.00.
  local opacity = Settings.RegisterProxySetting(S.category, "LMTYAS_OPACITY", Settings.VarType.Number,
    "Background opacity", math.floor(ns.Style.DEFAULT_OPACITY * 100 + 0.5),
    function() return math.floor(ns.Style.opacity * 100 + 0.5) end,
    function(pct) ns.Style.SetOpacity(type(pct) == "number" and pct / 100 or nil) end)
  local sliderOptions = Settings.CreateSliderOptions(math.floor(ns.Style.MIN_OPACITY * 100 + 0.5), math.floor(ns.Style.MAX_OPACITY * 100 + 0.5), 5)
  if MinimalSliderWithSteppersMixin then
    sliderOptions:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v) return v .. "%" end)
  end
  Settings.CreateSlider(S.category, opacity, sliderOptions,
    "Changes the window background only. Text and buttons stay fully visible.")

  -- Text size: account-wide in LMTYAS_DB.ui. The native Defaults button resets opacity and text size only;
  -- Tell as and minimap use Settings.CannotDefault so Defaults never touches them.
  local textSize = Settings.RegisterAddOnSetting(S.category, "LMTYAS_TEXTSIZE", "textSize", ns.DB.ui,
    Settings.VarType.String, "Text size", "normal")
  textSize:SetValueChangedCallback(function(_, value) ns.Style.SetTextSize(value) end)
  Settings.CreateDropdown(S.category, textSize, function()
    local container = Settings.CreateControlTextContainer()
    container:Add("small", "Small")
    container:Add("normal", "Normal")
    container:Add("large", "Large")
    return container:GetData()
  end, "Size of the story lines in the prompter and the Background sheet.")

  -- Tell as: per character (LMTYAS_CharDB.tellAs) through the Library's deferred-apply path.
  local Copy = ns.Copy
  local tellAs = Settings.RegisterProxySetting(S.category, "LMTYAS_TELLAS", Settings.VarType.String,
    Copy.tellAsLabel, Settings.CannotDefault,
    function() return ns.Voice.GetTellAs() end,
    function(v) ns.LibraryUI:SetTellAs(v) end)
  Settings.CreateDropdown(S.category, tellAs, function()
    local container = Settings.CreateControlTextContainer()
    local ctx = ns.Voice.Context()
    for _, o in ipairs(ns.Voice.TellAsOptions()) do
      local label = o.label
      if o.value == "auto" then label = Copy.tellAsAuto:format(ns.Story.Sanitize(tostring(ctx.label or "?"))) end
      if o.value == "neutral" then label = Copy.tellAsNeutral end
      container:Add(o.value, label)
    end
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
    print("lmtyas: " .. ns.Copy.settingsCombat)
    return false
  end
  if S.category then
    local ok = pcall(function() Settings.OpenToCategory(S.category:GetID()) end)
    if ok then return true end
  end
  print("lmtyas: options are not available yet.")
  return false
end

ns.SlashHandlers.settings = function() S:Open() end
