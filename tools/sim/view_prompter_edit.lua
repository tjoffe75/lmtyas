-- Editing the current line.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
ns.Player:JumpTo(6)
ns.UI:BeginEdit(6)
check("the edit box shows", ns.UI.editBox:IsVisible())
