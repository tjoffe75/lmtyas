-- By mood, with the shelf of the story on the page closed: its name is gold.
saveTwo()
local L = ns.LibraryUI
L:Open("b:hogger")
ns.Shelves.SetBy("mood")
ns.Shelves.SetOpen("mood:eerie", true)
L:Refresh(true)
L:ToggleShelf(L.elements[1])
check("its shelf is marked", L.elements[1].chosen == true)
