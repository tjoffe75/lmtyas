-- The same story as an orc tells it.
local ok, id = ns.Own.Save("The Horn", "Come close, friends.\n[Dwarf] Come close, lads.\n[Night Elf, Tauren] The night is listening.\n/nod\n/yell To arms!\n*lowers the horn*\n[Orc] *beats a war drum*\nThen it was quiet.")
check("saved", ok)
ns.Voice.SetTellAs("Orc")
ns.LibraryUI:DoTell(id)
ns.UI:Show()
local rows = ns.Player:State().rows
check("told by an orc", #rows == 5 and rows[4].text == "beats a war drum")
check("the yell is a yell", rows[3].kind == "yell")
