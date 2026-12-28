local _, ns = ...
local UI = ns.UI

-- The strip with the audience's latest replies, between the story and the buttons (04.6 SC-1). It
-- takes its height from the list, and gives way so that the current line always has room.
local R = {}
ns.Replies = R

R.LINE_H = 15
R.EXTRA_H = 3     -- the rule and the space under it
R.LIST_MIN = 60   -- the list is never made lower than this for the strip

local frame = CreateFrame("Frame", nil, UI.frame)
R.frame = frame
frame:SetPoint("BOTTOMLEFT", UI.frame, "BOTTOMLEFT", UI.PAD, UI.LIST_BOTTOM)
frame:SetPoint("BOTTOMRIGHT", UI.frame, "BOTTOMRIGHT", -UI.PAD, UI.LIST_BOTTOM)
frame:Hide()
do
  local rule = frame:CreateTexture(nil, "ARTWORK")
  local c = ns.Style.C.edgeSubtle
  rule:SetColorTexture(c[1], c[2], c[3], 1)
  rule:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
  rule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  rule:SetHeight(1)
end

local GOLD, WHITE = NORMAL_FONT_COLOR, HIGHLIGHT_FONT_COLOR
local MUTED = "|cffb3a792" -- Style.MUTED_COLOR

-- Lines from the bottom up: rows[1] is the lowest. Motion only, so that the window still drags.
R.rows = {}
for i = 1, ns.Audience.MAX do
  local row = CreateFrame("Frame", nil, frame)
  row:SetHeight(R.LINE_H)
  row:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, (i - 1) * R.LINE_H)
  row:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, (i - 1) * R.LINE_H)
  row:SetMouseClickEnabled(false)
  row:SetMouseMotionEnabled(true)
  row.Mark = row:CreateTexture(nil, "ARTWORK")
  row.Mark:SetColorTexture(GOLD.r, GOLD.g, GOLD.b, 1)
  row.Mark:SetSize(2, R.LINE_H - 3)
  row.Mark:SetPoint("LEFT", row, "LEFT", 0, 0)
  row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.Text:SetPoint("LEFT", row, "LEFT", 6, 0)
  row.Text:SetPoint("RIGHT", row, "RIGHT", -2, 0)
  row.Text:SetJustifyH("LEFT")
  row.Text:SetWordWrap(false)
  ns.Style.Tooltip(row, nil, function() return row.Text:IsTruncated() and row.plain or nil end)
  row:Hide()
  R.rows[i] = row
end

local function show(row, reply)
  local plain = reply.text
  if reply.name then plain = reply.name .. (reply.kind == "say" and ": " or " ") .. plain end
  row.plain = plain
  row.Mark:SetShown(reply.named)
  if reply.named then
    ns.Util.SetColor(row.Text, GOLD)
    row.Text:SetText(plain)
  elseif reply.kind == "say" then
    ns.Util.SetColor(row.Text, WHITE)
    row.Text:SetText(MUTED .. reply.name .. ":|r " .. reply.text)
  else
    ns.Util.SetColor(row.Text, ORANGE_FONT_COLOR)
    row.Text:SetText(plain)
  end
  row:Show()
end

local lines = 0 -- lines the strip has room for right now

function R:Update()
  local list = ns.Audience.List()
  if not UI.editingIndex then -- the edit box sits in a row: the list keeps its height until it is gone
    local fit = math.floor((UI:ListRoom() - self.LIST_MIN - self.EXTRA_H) / self.LINE_H)
    lines = math.max(0, math.min(#list, fit))
    frame:SetHeight(math.max(1, lines * self.LINE_H + self.EXTRA_H))
    frame:SetShown(lines > 0)
    UI:SetStripHeight(lines > 0 and lines * self.LINE_H + self.EXTRA_H or 0)
  end
  for i, row in ipairs(self.rows) do
    local reply = i <= lines and list[#list - i + 1]
    if reply then show(row, reply) else row:Hide() end
  end
end

local function update() R:Update() end
ns.Events:On("REPLIES_CHANGED", update)
ns.Events:On("EDIT_ENDED", update)
ns.Events:On("CURSOR_CHANGED", update) -- the rehearsal banner takes room too
UI.frame:HookScript("OnSizeChanged", update)

local function activate()
  ns.Audience.SetActive(UI:IsShown() and ns.DB.ui ~= nil and ns.DB.ui.showReplies == true)
end
UI.frame:HookScript("OnShow", activate)
UI.frame:HookScript("OnHide", activate)
R.Activate = activate

ns.Events:On("DB_READY", function()
  if type(ns.DB.ui.showReplies) ~= "boolean" then ns.DB.ui.showReplies = true end
  activate()
end)
