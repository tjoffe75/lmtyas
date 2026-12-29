-- A choice at the least width.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
LMTYASMainFrame:SetSize(ns.UI.MIN_W, ns.UI.DEFAULT_H)
while not ns.Player:State().choice do ns.Player:Skip() end
check("a choice waits", ns.Player:State().choice ~= nil)
