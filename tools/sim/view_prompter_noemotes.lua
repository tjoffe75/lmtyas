-- The emotes are left out, at the least size: they are grey, and their button has room beside the counter.
ns.LibraryUI:DoTell("b:hogger")
ns.UI:Show()
ns.Player:JumpTo(6)
LMTYASMainFrame:SetSize(ns.UI.MIN_W, ns.UI.MIN_H + 160)
LMTYASMainFrame:GetScript("OnSizeChanged")(LMTYASMainFrame) -- else only in the next frame
ns.UI.emotesButton:Click()
check("the emotes are left out", not ns.Player:SendsEmotes())
check("the button is beside the counter", ns.UI.emotesButton:GetRight() <= ns.UI.counterText:GetLeft())
check("the status has room", ns.UI.statusText:GetRight() > ns.UI.statusText:GetLeft() + 60)
