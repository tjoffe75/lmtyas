-- Details in Write: the last field is what the story is about.
SlashCmdList.LMTYAS("new")
paste(LANTERN)
local I = ns.Import
I.titleBox:SetText("The Lantern")
I:SetDetailsOpen(true)
I.zoneBox:SetText("Duskwood")
I.aboutBox:SetText("A lantern that nobody lit, and the man who followed it.")
check("the About field shows", I.aboutBox:IsVisible())
check("the story starts below it", I.box:GetTop() < I.aboutBox:GetBottom())
