-- What mistakes look like, in the smallest window, where the messages wrap.
SlashCmdList.LMTYAS("import")
LMTYASImportFrame:SetSize(620, 530)
ns.WriteHelp.Dock()
paste("Come close, friends.\n/moonwalk\n*pokes the fire\n? Which tale do you want?\n-> The drowned bell @bell\n-> The red fox @fxo\n\n@bell\nThey say a bell still rings.\n\n@fox\nA fox once outwitted a village.")
ns.Import.titleBox:SetText("Two Tales")
check("three things to fix or check", #ns.Import.last.errors == 2 and #ns.Import.last.warnings >= 1)
