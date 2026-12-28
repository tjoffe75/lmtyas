saveTwo()
ns.CopyText:ShowAll()
check("the copy window is open", LMTYASCopyTextFrame:IsShown())
check("the copied text is left-aligned", ns.CopyText.box:GetEditBox():GetJustifyH() == "LEFT")
