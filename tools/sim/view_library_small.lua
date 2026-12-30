if LMTYASWelcomeFrame then LMTYASWelcomeFrame:Hide() end
saveTwo()
local L = ns.LibraryUI
LMTYASLibraryFrame:SetSize(620, 520) -- the least size
LMTYASLibraryFrame:GetScript("OnSizeChanged")(LMTYASLibraryFrame) -- else only in the next frame
L:Open()

-- Every story has room on the page, also with one fact more and with the longest title there can be.
local least, which = 999, nil
local position = ns.Player.PositionOf
ns.Player.PositionOf = function() return { pos = 12 } end
ns.Own.Save(("Longest "):rep(7) .. "end", "a\nb")
L:Refresh(true)
for _, e in ipairs(L.filteredEntries) do
  L.selectedId = e.id
  L:UpdateButtons()
  local room = L.tonightButton:GetBottom() - L.tellButton:GetTop()
  if room < least then least, which = room, e.title end
end
ns.Player.PositionOf = position
report("least room " .. math.floor(least) .. " for " .. tostring(which))
check("every page ends above its buttons", least >= 0)

L.state.tone = "eerie"
L:Refresh(true)
check("Clear is between the search and Filter",
  L.searchBox:GetRight() < L.clearButton:GetLeft() and L.clearButton:GetRight() <= L.filterButton:GetLeft() + 1)
L:ClearFilters()

for _, id in ipairs({ "b:hogger", "b:mirage_raceway", "b:stalvan" }) do ns.Lists.AddTonight(id) end
ns.DB.charDb.tonight[1].told = true
ns.Lists.ToggleFavourite("b:stalvan")
L:SetTab("tonight")
L:Select("b:stalvan")
check("three stories tonight", #L.elements == 3)
