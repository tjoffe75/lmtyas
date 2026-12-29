-- The line to say now is a yell: the row is red, and the button says so.
local ok, id = ns.Own.Save("The Horn", "Come close, friends.\n/yell To arms!\nThen it was quiet.")
check("saved", ok)
ns.LibraryUI:DoTell(id)
ns.UI:Show()
ns.Player:Skip()
check("the button says it is a yell", LMTYASSendButton:GetText() == ns.Copy.yellLabel)
