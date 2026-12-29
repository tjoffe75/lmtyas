-- The main window over the prompter: it hides what is behind it, whatever the opacity. The
-- simulator keeps the order to itself, so the picture is the check.
ns.Style.SetOpacity(0.7)
ns.LibraryUI:DoTell("b:hogger")
ns.LibraryUI:Open()
LMTYASLibraryFrame:ClearAllPoints()
LMTYASLibraryFrame:SetPoint("CENTER", UIParent, "CENTER", -120, 40)
check("both windows are open", LMTYASLibraryFrame:IsVisible() and LMTYASMainFrame:IsVisible())
