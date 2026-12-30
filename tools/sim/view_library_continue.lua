-- The way back to a story in progress: it is selected, and the button reads Continue.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.Player:JumpTo(6)
ns.LibraryUI:Open()
ns.Main.Hide()
SlashCmdList["LMTYAS"]("")
check("the library is open", LMTYASLibraryFrame:IsShown() and not LMTYASMainFrame:IsShown())
check("the story in progress is selected", ns.LibraryUI.selectedId == "b:mirage_raceway")
check("the button reads Continue", ns.LibraryUI.tellButton:GetText() == "Continue")
