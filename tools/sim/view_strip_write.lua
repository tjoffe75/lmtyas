-- The strip over Write: nothing of the page is under it.
ns.LibraryUI:DoTell("b:hogger")
ns.Player:JumpTo(5)
ns.Import:Open()
check("only Write is open", LMTYASImportFrame:IsVisible() and not LMTYASMainFrame:IsVisible())
check("the title is under the strip", ns.Import.titleBox:GetTop() <= ns.Strip.frame:GetBottom())
