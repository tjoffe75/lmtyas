-- The Settings page: every control works on the real settings.
SlashCmdList.LMTYAS("settings")
local c = ns.SettingsUI.controls
check("the page is open", LMTYASSettingsFrame:IsVisible())
c.opacity.less:Click()
check("opacity", ns.DB.ui.opacity == 0.9 and c.opacity.value:GetText() == "90%")
c.textSize.large:Click()
check("text size", ns.DB.ui.textSize == "large" and c.textSize.large.lmtyasOn)
c.pace[false]:Click()
check("off", ns.DB.ui.showPace == false and c.pace[false].lmtyasOn)
