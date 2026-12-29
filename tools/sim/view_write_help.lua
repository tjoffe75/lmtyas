-- Help beside the writing window, with a real edit box: clicks write where they can stand.
SlashCmdList.LMTYAS("import")
local I, H = ns.Import, ns.WriteHelp
local eb = I.box:GetEditBox()
check("Help is open the first time", LMTYASWriteHelpFrame:IsVisible())
H.rows.speech.Button:Click()
H.rows.emote.Button:Click()
H.anims.POINT:Click()
H.rows.question.Button:Click()
H.rows.background.Button:Click()
I:Refresh()
check("the clicks made a story without mistakes", #I.last.errors == 0 and I.last.stats.choices == 1 and #I.last.background == 2)
check("the cursor is in the text", (eb:GetCursorPosition() or 0) > 0)
local bottom = 0
for _, row in pairs(H.rows) do bottom = math.max(bottom, row:GetHeight() or 0) end
check("the rows have their height", bottom > 60)
check("beside the window", LMTYASWriteHelpFrame:GetLeft() > LMTYASImportFrame:GetRight())
I.titleBox:SetText("The Drowned Bell")
