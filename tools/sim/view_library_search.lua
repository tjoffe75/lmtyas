-- A search: what is found in a title goes first, and what is found only in the words says so.
local L = ns.LibraryUI
ns.Shelves.SetBy("dungeon")
L:Open("b:defias")
L.searchBox:SetText("hammers")
L.searchBox:GetScript("OnTextChanged")(L.searchBox) -- else only in the next frame
check("the title found is on the page", L.selectedId == "b:three_hammers")
local last = L.elements[#L.elements]
check("the other comes last", last.id == "b:defias" and L.elements[#L.elements - 1].name == ns.Copy.shelfSaid)
