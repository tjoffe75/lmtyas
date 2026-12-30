-- The shelves by dungeon at the least size: room for the names of every view, and rows that name the dungeon.
saveTwo()
local L = ns.LibraryUI
LMTYASLibraryFrame:SetSize(620, 530)
LMTYASLibraryFrame:GetScript("OnSizeChanged")(LMTYASLibraryFrame) -- else only in the next frame
ns.Shelves.SetBy("dungeon")
L:Open("b:defias")
check("the views have room", L.viewTabs.title:GetRight() < L.left:GetRight())
check("the first shelf is open", L.elements[1].open == true)
