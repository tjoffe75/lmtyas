-- The Settings page at the least size: the long texts wrap and the list scrolls.
ns.Main.Open("settings")
LMTYASSettingsFrame:SetSize(620, 530)
check("the page is open", LMTYASSettingsFrame:IsVisible())
