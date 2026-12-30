for _, id in ipairs({ "b:hogger", "b:gnomeregan" }) do ns.Lists.AddTonight(id) end
for _, id in ipairs({ "b:stalvan", "b:darrowshire" }) do ns.Lists.ToggleFavourite(id) end
GetZoneText = function() return "Dun Morogh" end
place(LMTYASLibraryFrame, 0, -75, 760, 520, 1.6)
ns.Shelves.SetBy("dungeon")
ns.LibraryUI:Open()
ns.LibraryUI:Select("b:stockade")
caption("75 stories to begin with", "Funny, sad and eerie tales of Azeroth. Find one by region, dungeon, people or mood.")
check("the library is shown", LMTYASLibraryFrame:IsVisible())
