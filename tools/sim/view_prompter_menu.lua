-- The menu in the prompter, with the way to Write.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
ns.Player:JumpTo(6)
ns.UI.menuButton:OpenMenu()
check("the menu is open", ns.UI.menuButton:IsMenuOpen())
