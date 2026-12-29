-- Write is dragged to its least size with long lines in the preview, and the button is still held:
-- every line keeps its text inside its own row.
paste(("The lantern swung low over the black water and nobody dared to speak. "):rep(3) .. "\n" .. LANTERN
  .. "\n" .. ("Far off a bell rang once, and then the fog took the sound away. "):rep(3))
local function fits(name)
  local over, rows = 0, 0
  ns.Import.preview:ForEachFrame(function(row)
    rows = rows + 1
    if row.Text:GetStringHeight() + 4 > row:GetHeight() + 0.5 then over = over + 1 end
  end)
  check(name .. ": " .. over .. " of " .. rows .. " lines too tall for their row", rows > 2 and over == 0)
end
LMTYASImportFrame:SetSize(900, 520)
LMTYASImportFrame:GetScript("OnSizeChanged")(LMTYASImportFrame) -- else only in the next frame
fits("wide")
LMTYASImportFrame:SetSize(620, 520)
LMTYASImportFrame:GetScript("OnSizeChanged")(LMTYASImportFrame)
fits("while it is dragged")
