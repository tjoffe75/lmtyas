local _, ns = ...
local Style = ns.Style
local C = Style.C
local GOLD = NORMAL_FONT_COLOR

-- Fields to write in, dropdowns, lists and scroll bars.

-- Template children are only used when they really are widgets (so nil is allowed).
local function isObject(x)
  local t = type(x)
  return t == "table" or t == "userdata"
end

-- Four 1 px strips just inside the frame edge; returns them for recolouring.
local function innerRing(frame, c, layer)
  local list = {}
  local function add(p1, p2, horizontal)
    local t = Style.Strip(frame, layer, c, 1, 1)
    t:SetPoint(p1, frame, p1, 0, 0)
    t:SetPoint(p2, frame, p2, 0, 0)
    if horizontal then t:SetHeight(1) else t:SetWidth(1) end
    list[#list + 1] = t
  end
  add("TOPLEFT", "TOPRIGHT", true)
  add("BOTTOMLEFT", "BOTTOMRIGHT", true)
  add("TOPLEFT", "BOTTOMLEFT", false)
  add("TOPRIGHT", "BOTTOMRIGHT", false)
  return list
end

local function recolour(list, r, g, b)
  for _, t in ipairs(list) do t:SetColorTexture(r, g, b, 1) end
end

function Style.InputFill(frame)
  if frame.lmtyasFill then return frame.lmtyasFill end
  local t = frame:CreateTexture(nil, "BACKGROUND")
  t:SetColorTexture(0, 0, 0, 0.55)
  t:SetAllPoints(frame)
  frame.lmtyasFill = t
  return t
end

-- An edit box takes its alignment from its font, and GameFontHighlight is centred.
Style.INPUT_FONT = "GameFontHighlightLeft"

-- A ScrollingEditBoxTemplate. It sets its font again from fontName each time it gets new text.
function Style.TextBox(box)
  Style.InputFill(box)
  box:GetEditBox().fontName = Style.INPUT_FONT
  box:SetFontObject(Style.INPUT_FONT)
end

function Style.Input(eb)
  if eb.lmtyasBorder then return end
  for _, k in ipairs({ "Left", "Middle", "Right" }) do
    local region = eb[k]
    if isObject(region) then region:Hide() end
  end
  Style.InputFill(eb)
  eb.lmtyasBorder = innerRing(eb, C.edge, "BORDER")
  eb:HookScript("OnEditFocusGained", function()
    recolour(eb.lmtyasBorder, GOLD.r, GOLD.g, GOLD.b)
  end)
  eb:HookScript("OnEditFocusLost", function()
    recolour(eb.lmtyasBorder, C.edge[1], C.edge[2], C.edge[3])
  end)
  eb:SetFontObject(Style.INPUT_FONT)
end

-- What a SearchBoxTemplate says while it is empty.
function Style.SearchHint(eb, text)
  if isObject(eb.Instructions) then eb.Instructions:SetText(text) end
end

-- Only the addon's own closed dropdown button is skinned; Menu popups stay stock (taint).
function Style.Dropdown(d)
  if d.lmtyasStyled then return end
  d.lmtyasStyled = true
  if isObject(d.Background) then d.Background:SetAlpha(0) end
  local fill = d:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints(d)
  fill:SetColorTexture(C.button[1], C.button[2], C.button[3], 1)
  local edges = innerRing(d, C.edge, "BORDER")
  d:HookScript("OnEnter", function() recolour(edges, GOLD.r, GOLD.g, GOLD.b) end)
  d:HookScript("OnLeave", function() recolour(edges, C.edge[1], C.edge[2], C.edge[3]) end)
end

-- A list gives a row its height only when the row comes into view, so those in view get theirs here.
function Style.FitRows(list, rowHeight)
  list:ForEachFrame(function(row, element) row:SetHeight(rowHeight(nil, element)) end)
  list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
end

function Style.ScrollThumb(bar)
  if bar.lmtyasStyled then return end
  local track = isObject(bar.Track) and bar.Track or nil
  local thumb = track and isObject(track.Thumb) and track.Thumb or nil
  if not track or not thumb then return end
  bar.lmtyasStyled = true
  for _, k in ipairs({ "Begin", "Middle", "End" }) do
    if isObject(thumb[k]) then thumb[k]:SetAlpha(0) end
    if isObject(track[k]) then track[k]:SetAlpha(0) end
  end

  -- A thin thumb alone: no track and no arrows.
  local t = Style.Strip(thumb, "ARTWORK", C.thumb)
  t:SetPoint("TOP", thumb, "TOP", 0, 0)
  t:SetPoint("BOTTOM", thumb, "BOTTOM", 0, 0)
  t:SetWidth(4)
  for _, k in ipairs({ "Back", "Forward" }) do
    if isObject(bar[k]) then
      bar[k]:SetAlpha(0)
      bar[k]:EnableMouse(false)
    end
  end
end

-- A scroll frame with the same thin bar as the lists, or the older template where the client lacks it.
function Style.ScrollFrame(parent)
  local ok, scroll = pcall(CreateFrame, "ScrollFrame", nil, parent, "ScrollFrameTemplate")
  if not ok or not scroll then scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate") end
  if isObject(scroll.ScrollBar) then Style.ScrollThumb(scroll.ScrollBar) end
  return scroll
end
