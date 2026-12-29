-- The race buttons in Help: lit for those that have their own version of the line at the cursor.
SlashCmdList.LMTYAS("new")
local I, H = ns.Import, ns.WriteHelp
paste("Come close, friends.\n[Dwarf] Come close, lads.\n/yell To arms!\nThen it was quiet.")
I.titleBox:SetText("The Horn")
I.box:GetEditBox():SetCursorPosition(3)
H.UpdateRaces()
H.races.Human:Click()
check("a copy to change", I.box:GetText():find("\n[Human] Come close, friends.\n", 1, true) ~= nil)
check("both are lit", H.races.Human.lmtyasOn and H.races.Dwarf.lmtyasOn and not H.races.Orc.lmtyasOn)
check("no mistakes", #I.last.errors == 0)
local scroll = H.races.Dwarf:GetParent():GetParent():GetParent()
scroll:SetVerticalScroll(math.min(scroll:GetVerticalScrollRange(), 370))
