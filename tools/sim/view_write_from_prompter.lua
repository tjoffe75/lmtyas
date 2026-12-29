-- Make my own copy, from the prompter: Write opens at the line the teller is on.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
ns.Player:JumpTo(6)
local want = ns.Player:State().line.text
ns.LibraryUI:Duplicate("b:mirage_raceway", ns.Player:Place())
local I = ns.Import
local before = I.box:GetText():sub(1, I.box:GetEditBox():GetCursorPosition())
check("Write is open", I.frame:IsShown())
check("at the same line", before:match("[^\n]*$"):find(want, 1, true) ~= nil)
check("the prompter keeps its story", ns.Player:State().storyId == "b:mirage_raceway")
