-- Two windows on top of each other: the one in front hides the one behind, whatever the
-- opacity. The simulator keeps the order to itself, so the picture is the check.
ns.Style.SetOpacity(0.7)
ns.LibraryUI:Open()
ns.Import:Open()
LMTYASLibraryFrame:ClearAllPoints()
LMTYASLibraryFrame:SetPoint("CENTER", UIParent, "CENTER", -180, 40)
LMTYASImportFrame:ClearAllPoints()
LMTYASImportFrame:SetPoint("CENTER", UIParent, "CENTER", 60, -40)
ns.WriteHelp.Dock()
paste("Come close, friends.\n*pokes the fire*\n/bow")
check("both windows are open", LMTYASLibraryFrame:IsVisible() and LMTYASImportFrame:IsVisible())
