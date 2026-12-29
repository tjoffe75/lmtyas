-- Rehearsal at the least size: the banner, its button and the first lines.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
LMTYASMainFrame:SetSize(ns.UI.MIN_W, ns.UI.MIN_H)
ns.Player.StartRehearsal()
check("the banner shows", ns.UI.rehearsalBanner:IsVisible())
check("its text ends before the button", ns.UI.bannerText:GetRight() <= ns.UI.endButton:GetLeft())
