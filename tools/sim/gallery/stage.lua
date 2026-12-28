-- Put between prelude.lua and every picture in this folder by tools/gallery.py: an empty stage
-- with a warm glow and a caption, so that only the addon's own windows are in the picture.
UnitName = function() return "Aldren" end
GetBindingKey = function(action) if action == "LMTYAS_SEND_NEXT" then return "NUMPAD1" end end
if LMTYASWelcomeFrame then LMTYASWelcomeFrame:Hide() end

local stage = CreateFrame("Frame", "LMTStage", nil)
stage:SetAllPoints(WorldFrame)
stage:SetFrameStrata("BACKGROUND")
local function fill(layer, level, top, bottom, share)
  local t = stage:CreateTexture(nil, layer, nil, level)
  t:SetPoint("BOTTOMLEFT")
  t:SetPoint("BOTTOMRIGHT")
  t:SetHeight(1080 * share)
  t:SetColorTexture(1, 1, 1, 1)
  t:SetGradient("VERTICAL", CreateColor(unpack(bottom)), CreateColor(unpack(top)))
end
fill("BACKGROUND", 0, { 0.03, 0.04, 0.08, 1 }, { 0.07, 0.05, 0.06, 1 }, 1)
fill("BACKGROUND", 1, { 0.45, 0.17, 0.04, 0 }, { 0.45, 0.17, 0.04, 0.75 }, 0.6)

local function caption(big, small)
  local a = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  a:SetFont(GameFontNormal:GetFont(), 48, "")
  a:SetPoint("TOP", 0, -46)
  a:SetText(big)
  local b = stage:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  b:SetFont(GameFontNormal:GetFont(), 25, "")
  b:SetPoint("TOP", a, "BOTTOM", 0, -14)
  b:SetText(small)
end

-- x and y are from the middle of the picture, in stage units (the picture is 1920 x 1080).
local function place(frame, x, y, w, h, scale)
  frame:SetParent(stage)
  frame:SetFrameStrata("MEDIUM")
  frame:SetScale(scale)
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", stage, "CENTER", x / scale, y / scale)
  if w then frame:SetSize(w, h) end
  frame:Show()
end

C_ChatInfo.PerformEmote = function(token) sent[#sent + 1] = "ANIM " .. token return true end
local function tell(id, presses)
  ns.LibraryUI:DoTell(id)
  ns.UI:Show()
  for _ = 1, presses do
    LMTYAS_SendNext()
    -- In the game the teller's own chat line comes back and confirms that it was said.
    local kind, text = sent[#sent]:match("^(%u+) (.*)$")
    if kind ~= "ANIM" then ns.Player:ConfirmEcho(kind:lower(), text) end
    wait(4)
  end
end

results:SetParent(stage)
UIParent:Hide()
