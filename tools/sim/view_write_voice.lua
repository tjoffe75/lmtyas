-- A yell, a new animation and lines for one race, in the writing window.
SlashCmdList.LMTYAS("import")
paste("Come close, friends.\n[Dwarf] Come close, lads.\n[Night Elf, Tauren] The night is listening.\n/nod\n/yell To arms!\n*lowers the horn*\n[Orc] *beats a war drum*\nThen it was quiet.")
ns.Import.titleBox:SetText("The Horn")
check("no mistakes", #ns.Import.last.errors == 0 and #ns.Import.last.warnings == 0)
local help = LMTYASWriteHelpFrame
check("Help is open", help:IsVisible())
