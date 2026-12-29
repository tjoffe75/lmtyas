-- Details in Write: the last field is what the story is about.
SlashCmdList.LMTYAS("new")
paste(LANTERN)
local I = ns.Import
I.titleBox:SetText("The Lantern")
I:SetDetailsOpen(true)
I.zoneBox:SetText("Duskwood")
I.aboutBox:SetText("A lantern that nobody lit, and the man who followed it.")
check("the About field shows", I.aboutBox:IsVisible())
check("the text has not moved", math.abs(I.box:GetTop() - I.details:GetTop()) < 1)
check("the fields are beside the text", I.aboutBox:GetLeft() > I.box:GetRight())
check("the preview is away", not I.preview:IsShown())
