-- The game's own options page still has the settings.
-- The simulator prints "Interface action failed because of an AddOn" here for any addon page.
Settings.OpenToCategory(ns.SettingsUI.category:GetID())
check("the options are open", SettingsPanel:IsShown())
