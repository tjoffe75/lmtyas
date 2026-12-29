-- The race buttons with nothing written yet: they can be clicked, and the help says what comes.
SlashCmdList.LMTYAS("new")
local I, H = ns.Import, ns.WriteHelp
paste("")
H.UpdateRaces()
check("clickable", H.races.Orc:IsEnabled())
H.races.Orc:Click()
check("an example to change", I.box:GetText():find("\n[Orc] ", 1, true) ~= nil)
I.box:GetEditBox():SetText("")
I:Refresh()
H.UpdateRaces()
local box = H.searchBox -- only this part of the help, for the picture
box:SetText("race")
box:GetScript("OnTextChanged")(box)
