-- The Details tab at the least size, on a new story: the hint ends above the buttons.
SlashCmdList.LMTYAS("new")
local I = ns.Import
LMTYASImportFrame:SetSize(620, 530)
I:SetDetailsOpen(true)
check("the title ends before the tabs", I.titleBox:GetRight() < I.previewButton:GetLeft())
check("the tabs end inside the window", I.detailsButton:GetRight() < LMTYASImportFrame:GetRight())
check("the fields are wide enough", I.aboutBox:GetWidth() > 200)
