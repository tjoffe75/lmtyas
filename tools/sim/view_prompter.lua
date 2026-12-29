-- In the middle of a story: a long line that wraps, an animation and lines already told.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
ns.Player:JumpTo(6)
check("the prompter is open", LMTYASMainFrame:IsShown())
