-- Search in the help beside Write.
ns.Import:Open()
paste("Come close, friends.")
local function search(text)
  local box = ns.WriteHelp.searchBox
  box:SetText(text)
  box:GetScript("OnTextChanged")(box) -- else only in the next frame
end
search("dwarf")
check("only the races", ns.WriteHelp.races.Dwarf:IsVisible() and not ns.WriteHelp.rows.speech:IsVisible())
search("sleep")
check("the word is found", ns.WriteHelp.anims.SLEEP:IsVisible() and not ns.WriteHelp.anims.BOW:IsVisible())
