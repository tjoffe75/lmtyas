-- Native Esc > Options > AddOns category: background opacity and text size.
-- Both route through ns.Style, which validates and applies live. Never sends chat.
local _, ns = ...

local S = {}
ns.SettingsUI = S

local CATEGORY_NAME = "Let Me Tell You A Story"

local function register()
  if S.category then return end
  if type(Settings) ~= "table" or not Settings.RegisterVerticalLayoutCategory then return end

  S.category = Settings.RegisterVerticalLayoutCategory(CATEGORY_NAME)

  -- Opacity: integer percent proxy (40..100 step 5); stored as 0.40..1.00.
  local opacity = Settings.RegisterProxySetting(S.category, "LMTYAS_OPACITY", Settings.VarType.Number,
    "Background opacity", 80,
    function() return math.floor(ns.Style.opacity * 100 + 0.5) end,
    function(pct) ns.Style.SetOpacity(type(pct) == "number" and pct / 100 or nil) end)
  local sliderOptions = Settings.CreateSliderOptions(40, 100, 5)
  if MinimalSliderWithSteppersMixin then
    sliderOptions:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v) return v .. "%" end)
  end
  Settings.CreateSlider(S.category, opacity, sliderOptions,
    "Changes the window background only. Text and buttons stay fully visible.")

  -- Text size: account-wide in LMTYAS_DB.ui. The native Defaults button resets both settings.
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

  Settings.RegisterAddOnCategory(S.category)
end

ns.Events:On("DB_READY", register)

ns.SlashHandlers.settings = function()
  if S.category and not InCombatLockdown() then
    local ok = pcall(function() Settings.OpenToCategory(S.category:GetID()) end)
    if ok then return end
  end
  print("lmtyas: options are not available yet.")
end
