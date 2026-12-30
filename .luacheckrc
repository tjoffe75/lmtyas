std = "lua51"
self = false
max_line_length = false
-- More ways through a function than this cannot be kept in mind: give its parts names of their own.
max_cyclomatic_complexity = 15
exclude_files = {".venv/**", "tools/**", "dist/**", "tests/wowstub.lua", ".release/**"}

globals = {
  "LMTYAS_DB",
  "LMTYAS_CharDB",
  "SLASH_LMTYAS1",
  "BINDING_HEADER_LMTYAS",
  "BINDING_NAME_LMTYAS_TOGGLE",
  "BINDING_NAME_LMTYAS_SEND_NEXT",
  "BINDING_NAME_LMTYAS_PROBE_A",
  "BINDING_NAME_LMTYAS_PROBE_B",
  "BINDING_NAME_LMTYAS_PROBE_C",
  "BINDING_NAME_LMTYAS_PREV",
  "BINDING_NAME_LMTYAS_SKIP",
  "BINDING_NAME_LMTYAS_RESTART",
  "LMTYAS_Prev",
  "LMTYAS_Skip",
  "LMTYAS_Restart",
  "LMTYAS_Choose",
  "LMTYAS_ToggleRehearsal",
  "BINDING_NAME_LMTYAS_CHOOSE_1",
  "BINDING_NAME_LMTYAS_CHOOSE_2",
  "BINDING_NAME_LMTYAS_CHOOSE_3",
  "BINDING_NAME_LMTYAS_CHOOSE_4",
  "BINDING_NAME_LMTYAS_CHOOSE_5",
  "BINDING_NAME_LMTYAS_CHOOSE_6",
  "BINDING_NAME_LMTYAS_CHOOSE_7",
  "BINDING_NAME_LMTYAS_CHOOSE_8",
  "BINDING_NAME_LMTYAS_CHOOSE_9",
  "StaticPopupDialogs",
  "LMTYAS_Toggle",
  "LMTYAS_SendNext",
  "LMTYAS_ProbeKey",
  "LMTYAS_OnAddonCompartmentClick",
  "LMTYAS_OnAddonCompartmentEnter",
  "LMTYAS_OnAddonCompartmentLeave",
  "LMTYASMainFrame",
  "LMTYASSendButton",
  "LMTYASProbeFrame",
  "LMTYASProbeDumpFrame",
  "LMTYASMinimapButton",
  "SlashCmdList",
  "UISpecialFrames",
}

read_globals = {
  "CreateFrame", "UIParent", "GameTooltip",
  "C_ChatInfo", "C_Timer", "C_SocialRestrictions", "C_RestrictedActions",
  "C_UnitAuras", "UnitPosition", "IsPlayerMoving",
  "GetTime", "GetBuildInfo", "GetZoneText", "GetSubZoneText",
  "UnitName", "UnitGUID", "UnitRace", "UnitFactionGroup", "UnitExists", "InCombatLockdown",
  "IsInInstance", "IsInGroup", "IsIndoors", "IsResting", "issecretvalue",
  "newproxy", "strtrim", "tinsert", "date", "time",
  "NORMAL_FONT_COLOR", "HIGHLIGHT_FONT_COLOR", "RED_FONT_COLOR", "GRAY_FONT_COLOR",
  "CreateScrollBoxListLinearView", "CreateDataProvider", "ScrollUtil", "ScrollBoxConstants",
  "ORANGE_FONT_COLOR", "StaticPopup_Show", "YES", "NO",
  "AnchorUtil", "C_Texture",
  "Minimap", "GetCursorPosition", "geterrorhandler", "Enum",
  "GetBindingKey", "GetBindingText", "SettingsPanel", "Settings",
  "ReloadUI", "CreateSettingsButtonInitializer",
  "Settings", "CreateColor", "CreateFont", "GameFontNormal", "GameFontNormalSmall", "GameFontHighlight", "GameFontDisable", "MinimalSliderWithSteppersMixin",
}

files["tests/**"] = {
  max_cyclomatic_complexity = false, -- a test file is one long list of checks
  read_globals = { "WowStub", "T" },
  globals = { "WowStub", "T", "LMTYAS_DB", "LMTYAS_CharDB", "StaticPopupDialogs", "C_ChatInfo", "C_RestrictedActions", "Enum", "Settings", "issecretvalue", "GetZoneText", "C_UnitAuras", "UnitPosition", "IsPlayerMoving", "LMTYASSheetFrame", "LMTYASSettingsFrame", "LMTYASLibrarySheetFrame", "LMTYASLibraryFrame", "LMTYASImportFrame", "LMTYASWelcomeFrame" },
}

files["Dev/**"] = { max_cyclomatic_complexity = false } -- measuring tools for the developer, never shipped
