-- The window has been dragged to its least size in the middle of a story, and the button is still held:
-- every line keeps its text inside its own row.
ns.LibraryUI:DoTell("b:three_hammers")
ns.UI:Show()
ns.Player:JumpTo(6)
local function fits(name)
  local over, rows = 0, 0
  ns.UI.list:ForEachFrame(function(row)
    rows = rows + 1
    if row.Text:GetStringHeight() + ns.UI.ROW_PAD > row:GetHeight() + 0.5 then over = over + 1 end
  end)
  check(name .. ": " .. over .. " of " .. rows .. " lines too tall for their row", rows > 2 and over == 0)
end
fits("at the start")
LMTYASMainFrame:SetSize(ns.UI.MIN_W, ns.UI.MIN_H + 160)
LMTYASMainFrame:GetScript("OnSizeChanged")(LMTYASMainFrame) -- else only in the next frame
fits("while it is dragged")
