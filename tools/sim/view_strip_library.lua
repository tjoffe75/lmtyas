-- Back to the Library in the middle of a story: it takes the prompter's place, with the strip.
ns.LibraryUI:DoTell("b:hogger")
ns.Player:JumpTo(5)
local top = LMTYASMainFrame:GetTop()
ns.UI.libraryButton:Click()
check("only the Library is open", LMTYASLibraryFrame:IsVisible() and not LMTYASMainFrame:IsVisible())
check("in the same place", math.abs(LMTYASLibraryFrame:GetTop() - top) < 1)
check("the strip is there", ns.Strip.frame:IsVisible())
