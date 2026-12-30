local _, ns = ...
local Copy = ns.Copy
local Style, Main = ns.Style, ns.Main

-- The strip under the title bar of Library, Write and Settings while a story is being told: which
-- one, how far it has come, and the way back to it. It never sends anything.
local Strip = {}
ns.Strip = Strip

Strip.H = 34
local PAD, GAP = 14, 8

local frame = CreateFrame("Frame", nil, UIParent)
Strip.frame = frame
frame:SetHeight(Strip.H)
frame:Hide()
do
  local back = frame:CreateTexture(nil, "BACKGROUND")
  back:SetAllPoints(frame)
  local c = Style.C.banner
  back:SetColorTexture(c[1], c[2], c[3], 1)
  local rule = Style.Rule(frame)
  rule:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
  rule:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
end

-- Not in ember: that look is for what is heard in public.
Strip.button = Style.TextButton(frame, "normal", Copy.returnLabel,
  { height = 22, minW = 72, onClick = function() ns.UI:Show() end })
Strip.button:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
Style.Tooltip(Strip.button, Copy.returnLabel, Copy.tipReturnBody)

Strip.what = Style.Text(frame, Style.fonts.small, { wrap = false })
Strip.what:SetPoint("LEFT", frame, "LEFT", PAD, 0)
Strip.line = Style.Text(frame, Style.fonts.small, { wrap = false })
Strip.line:SetPoint("RIGHT", Strip.button, "LEFT", -PAD, 0)
Strip.title = Style.Text(frame, Style.fonts.item, { wrap = false, color = NORMAL_FONT_COLOR })
Strip.title:SetPoint("LEFT", Strip.what, "RIGHT", GAP, 0)
Strip.title:SetPoint("RIGHT", Strip.line, "LEFT", -GAP, 0)

-- The story that was last on the prompter. It has a way back also before its first line is said.
local opened
ns.UI.frame:HookScript("OnShow", function() opened = ns.Player:State().storyId end)

local function inProgress(state)
  if not state.storyId or state.finished then return false end
  return state.storyId == opened or ns.LibraryUI.Continues(state.storyId)
end

-- Puts the strip on a page, or takes it away when no story is being told.
local function place(page)
  local state = ns.Player:State()
  local on = inProgress(state)
  frame:SetShown(on)
  page.Head:SetHeight(Style.BAR_H + (on and Strip.H or 0))
  if not on then return end
  frame:SetParent(page)
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT", page, "TOPLEFT", 1, -Style.BAR_H - 1)
  frame:SetPoint("TOPRIGHT", page, "TOPRIGHT", -1, -Style.BAR_H - 1)
  Strip.what:SetText(state.rehearsing and Copy.stripRehearsing or Copy.stripTelling)
  Strip.title:SetText(ns.Story.Sanitize(state.title))
  Strip.line:SetText(Copy.stripLineFmt:format(state.pos, state.sendableTotal))
end

local function update()
  for _, page in pairs(Main.pages) do
    if page:IsShown() then place(page) end
  end
end
for _, page in pairs(Main.pages) do page:HookScript("OnShow", function() place(page) end) end
ns.Events:On("CURSOR_CHANGED", update)
ns.Events:On("LIBRARY_CHANGED", update)
