place(LMTYASMainFrame, -370, -70, 500, 430, 1.9)
tell("b:mirage_raceway", 5)
caption("Tell it line by line", "The whole story in front of you. One press says the next line, in character.")

-- What the lines above look like to the people around the fire, in the game's own chat colours.
local chat = CreateFrame("Frame", nil, stage)
chat:SetPoint("TOPLEFT", stage, "CENTER", 165, 290)
chat:SetSize(700, 700)
local head = chat:CreateFontString(nil, "OVERLAY", "GameFontNormal")
head:SetFont(GameFontNormal:GetFont(), 28, "")
head:SetPoint("TOPLEFT")
head:SetText("What your audience sees")
local above = head
for _, line in ipairs(sent) do
  local kind, text = line:match("^(%u+) (.*)$")
  local fs = chat:CreateFontString(nil, "OVERLAY", "ChatFontNormal")
  fs:SetFont(ChatFontNormal:GetFont(), 25, "")
  fs:SetWidth(690)
  fs:SetJustifyH("LEFT")
  fs:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -22)
  if kind == "EMOTE" or kind == "ANIM" then
    fs:SetTextColor(1, 0.5, 0.25)
    fs:SetText("Aldren " .. (kind == "ANIM" and text:lower() .. "s." or text))
  else
    fs:SetTextColor(1, 1, 1)
    fs:SetText("[Aldren] says: " .. text)
  end
  above = fs
end
check("five lines were sent", #sent == 5)
