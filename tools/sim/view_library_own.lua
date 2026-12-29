-- One of the teller's own stories: Delete is beside More.
saveTwo()
local L = ns.LibraryUI
L:Open()
local _, id = own("The Lantern of Åsa")
L:Select(id)
check("an own story has Delete", L.removeButton:GetText() == "Delete" and L.removeButton:IsVisible())
check("the buttons do not meet", L.removeButton:GetRight() < L.tellButton:GetLeft())
