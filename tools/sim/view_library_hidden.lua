-- Hidden stories shown in the list, and the button that brings one back, at the least size.
saveTwo()
local L = ns.LibraryUI
LMTYASLibraryFrame:SetSize(620, 530)
LMTYASLibraryFrame:GetScript("OnSizeChanged")(LMTYASLibraryFrame) -- else only in the next frame
L:Open()
L:Select("b:hogger")
check("a bundled story has Hide", L.removeButton:GetText() == "Hide")
L:Remove("b:hogger")
L:Select("b:grom_cenarius")
L:Remove(L.selectedId)
L:Select("b:hogger")
check("Show again is on the page", L.removeButton:GetText() == "Show again")
check("the buttons do not meet", L.removeButton:GetRight() < L.tellButton:GetLeft())
