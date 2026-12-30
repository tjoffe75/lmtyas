-- The minimap button, much enlarged, and beside it the icon alone as the AddOns list shows it.
local button = LMTYASMinimapButton
button:SetParent(UIParent)
button:SetScale(8)
button:ClearAllPoints()
button:SetPoint("CENTER", UIParent, "CENTER", -20, 0)
local alone = UIParent:CreateTexture(nil, "OVERLAY")
alone:SetTexture("Interface\\AddOns\\lmtyas\\Media\\icon")
alone:SetSize(128, 128)
alone:SetPoint("CENTER", UIParent, "CENTER", 120, 0)
check("the button is there", button:IsVisible())
