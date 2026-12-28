-- The simulator prints "Interface action failed because of an AddOn" here for any addon page.
SlashCmdList.LMTYAS("settings")
check("Settings is open", SettingsPanel:IsShown())
