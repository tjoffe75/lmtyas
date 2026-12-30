-- The shelves at the least size: one open, and room for the names of every view.
saveTwo()
local L = ns.LibraryUI
LMTYASLibraryFrame:SetSize(620, 530)
LMTYASLibraryFrame:GetScript("OnSizeChanged")(LMTYASLibraryFrame) -- else only in the next frame
L:Open("b:naralex")
check("the views have room", L.viewTabs.title:GetRight() < L.left:GetRight())
check("the views are between the search and the list",
  L.searchBox:GetBottom() >= L.views:GetTop() and L.views:GetBottom() >= L.list:GetTop())
local open = 0
for _, e in ipairs(L.elements) do open = open + (e.shelf and e.open and 1 or 0) end
check("one shelf is open", open == 1)
