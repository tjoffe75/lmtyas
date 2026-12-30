-- The Send key while the Library is up: the story comes back, and nothing is said.
ns.LibraryUI:DoTell("b:hogger")
ns.Player:JumpTo(5)
local pos = ns.Player:State().pos
ns.LibraryUI:Open()
LMTYAS_SendNext()
check("only the prompter is open", LMTYASMainFrame:IsVisible() and not LMTYASLibraryFrame:IsVisible())
check("on the same line", ns.Player:State().pos == pos)
