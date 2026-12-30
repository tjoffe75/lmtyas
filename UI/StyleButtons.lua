local _, ns = ...
local Style = ns.Style
local C = Style.C

-- Buttons, tabs, menus and the small signs drawn with lines.

local function vgradient(tex, bottom, top, bottomA, topA)
  tex:SetColorTexture(1, 1, 1, 1)
  tex:SetGradient("VERTICAL",
    CreateColor(bottom[1], bottom[2], bottom[3], bottomA or 1),
    CreateColor(top[1], top[2], top[3], topA or 1))
end

-- One pixel on each side of a button.
local function outline(btn)
  local edges = {}
  local function edge(p1, p2, horizontal)
    local t = btn:CreateTexture(nil, "BORDER")
    t:SetPoint(p1, btn, p1, 0, 0)
    t:SetPoint(p2, btn, p2, 0, 0)
    if horizontal then t:SetHeight(1) else t:SetWidth(1) end
    edges[#edges + 1] = t
  end
  edge("TOPLEFT", "TOPRIGHT", true)
  edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
  edge("TOPLEFT", "BOTTOMLEFT", false)
  edge("TOPRIGHT", "BOTTOMRIGHT", false)
  return edges
end

-- Fill and outline of a button, painted again whenever its state changes.
local function paintedButton(btn, ember)
  local over = false
  local fill = btn:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints(btn)
  local edges = outline(btn)
  local hover = btn:CreateTexture(nil, "HIGHLIGHT")
  hover:SetAllPoints(btn)
  hover:SetColorTexture(1, 0.75, 0.4, 0.08)

  local function paint()
    local enabled = not btn.IsEnabled or btn:IsEnabled() ~= false
    local filled = ember and enabled
    vgradient(fill, filled and C.primaryBottom or C.button, filled and C.primaryTop or C.button)
    local c = not enabled and C.edgeSubtle or ember and C.primaryBorder or C.edge
    if btn.lmtyasOn then c = C.ember end
    if over and enabled then c = C.gold end
    for _, t in ipairs(edges) do t:SetColorTexture(c[1], c[2], c[3], 1) end
  end

  -- The ember look means "this is public": rehearsal takes it off the Send button.
  if ember then
    btn.lmtyasEmber = true
    function btn.lmtyasSetEmber(on)
      ember = on and true or false
      btn.lmtyasEmber = ember
      paint()
    end
  end
  -- Lit: what the button stands for is there already.
  function btn.lmtyasSetOn(on)
    btn.lmtyasOn = on and true or false
    btn:SetNormalFontObject(on and GameFontNormal or GameFontHighlight)
    paint()
  end
  btn:HookScript("OnEnter", function() over = true paint() end)
  btn:HookScript("OnLeave", function() over = false paint() end)
  btn:HookScript("OnDisable", paint)
  btn:HookScript("OnEnable", paint)
  paint()
end

-- kind: "primary" is filled, at most one per window; "normal" has a thin outline; "secondary" is
-- only its text.
function Style.Button(btn, kind)
  if btn.lmtyasStyled then return end
  btn.lmtyasStyled = true
  btn.lmtyasKind = kind
  local secondary = kind == "secondary"
  -- White on a button: gold is for titles and for what is chosen.
  btn:SetNormalFontObject(secondary and Style.fonts.secondary or GameFontHighlight)
  btn:SetHighlightFontObject(GameFontHighlight)
  btn:SetDisabledFontObject(GameFontDisable)
  if not btn:GetFontString() then
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("CENTER")
    btn:SetFontString(fs)
  end
  btn:SetPushedTextOffset(0, -1)
  if not secondary then paintedButton(btn, kind == "primary") end
end

-- A tab: text with a count after it, gold and underlined when it is the chosen one. big: for the
-- pages of the main window.
function Style.Tab(parent, big)
  local onFont, offFont = big and Style.fonts.title or GameFontNormal, big and Style.fonts.place or Style.fonts.secondary
  local b = CreateFrame("Button", nil, parent)
  Style.Button(b, "secondary")
  local line = Style.Strip(b, "OVERLAY", C.ember)
  line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
  line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
  line:SetHeight(2)
  function b.Set(_, label, count, on)
    b.on = on
    b:SetNormalFontObject(on and onFont or offFont)
    b:SetHighlightFontObject(onFont)
    b:SetText(count > 0 and label .. " " .. Style.DIM_CODE .. count .. "|r" or label)
    b:SetWidth(math.ceil(b:GetFontString():GetStringWidth()))
    line:SetShown(on)
  end
  return b
end

-- pad: what is added to the width of the text, both sides together.
function Style.FitButton(btn, minW, pad)
  local fs = btn.GetFontString and btn:GetFontString()
  local w = fs and fs.GetStringWidth and fs:GetStringWidth() or 0
  btn:SetWidth(math.max(minW or 0, math.ceil(w or 0) + (pad or btn.lmtyasKind == "secondary" and 14 or 24)))
end

-- A button with a text, as wide as that text needs. opts = { height = 22, minW, pad, onClick }, or
-- width for one that keeps its width whatever it says.
function Style.TextButton(parent, kind, text, opts)
  opts = opts or {}
  local b = CreateFrame("Button", nil, parent)
  Style.Button(b, kind)
  b:SetHeight(opts.height or 22)
  b:SetText(text)
  if opts.width then b:SetWidth(opts.width) else Style.FitButton(b, opts.minW, opts.pad) end
  if opts.onClick then b:SetScript("OnClick", opts.onClick) end
  return b
end

-- Small signs drawn with lines, as the grip is: { x1, y1, x2, y2 } from the bottom left of 18 x 18.
Style.GLYPH = 18
local GLYPHS = {
  up = { { 5, 7, 9, 12 }, { 9, 12, 13, 7 } },
  down = { { 5, 11, 9, 6 }, { 9, 6, 13, 11 } },
  right = { { 7, 13, 12, 9 }, { 12, 9, 7, 5 } }, left = { { 11, 13, 6, 9 }, { 6, 9, 11, 5 } },
  plus = { { 4, 9, 14, 9 }, { 9, 4, 9, 14 } },
  minus = { { 4, 9, 14, 9 } },
  close = { { 5, 5, 13, 13 }, { 5, 13, 13, 5 } },
  more = { { 2, 9, 4, 9 }, { 8, 9, 10, 9 }, { 14, 9, 16, 9 } },
  tick = { { 4, 9, 7, 5 }, { 7, 5, 14, 13 } },
}

function Style.Glyph(frame, kind)
  local c = Style.MUTED_COLOR
  local lines = {}
  for i, p in ipairs(GLYPHS[kind]) do
    local l = frame:CreateLine(nil, "OVERLAY")
    l:SetThickness(2)
    l:SetColorTexture(c.r, c.g, c.b, 1)
    l:SetStartPoint("BOTTOMLEFT", frame, p[1], p[2])
    l:SetEndPoint("BOTTOMLEFT", frame, p[3], p[4])
    lines[i] = l
  end
  return lines
end

-- Blizzard's own favourite star: gold when on, hollow and muted when not.
function Style.StarIcon(icon, on)
  Style.SetIcon(icon, on and "auctionhouse-icon-favorite" or "auctionhouse-icon-favorite-off",
    "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
  icon:SetDesaturated(not on)
  if on then icon:SetVertexColor(1, 1, 1) end
end

-- A small borderless button for a row. kind "star" is Blizzard's own art and has SetOn(bool).
function Style.GlyphButton(parent, kind)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(Style.GLYPH, Style.GLYPH)
  b:RegisterForClicks("LeftButtonUp")
  Style.HoverWash(b)
  if kind == "star" then
    b.Icon = b:CreateTexture(nil, "ARTWORK")
    b.Icon:SetSize(14, 14)
    b.Icon:SetPoint("CENTER")
    function b.SetOn(_, on)
      b.on = on
      Style.StarIcon(b.Icon, on)
    end
  else
    Style.Glyph(b, kind)
  end
  b:HookScript("OnDisable", function() b:SetAlpha(0.35) end)
  b:HookScript("OnEnable", function() b:SetAlpha(1) end)
  return b
end

function Style.Grip(btn)
  local function stroke(x1, y1, x2, y2)
    local l = btn:CreateLine(nil, "OVERLAY")
    l:SetThickness(2)
    l:SetColorTexture(C.grip[1], C.grip[2], C.grip[3], 1)
    l:SetStartPoint("BOTTOMLEFT", btn, x1, y1)
    l:SetEndPoint("BOTTOMLEFT", btn, x2, y2)
    return l
  end
  local lines = { stroke(3, 2, 14, 13), stroke(9, 2, 14, 7) }
  btn:HookScript("OnEnter", function()
    for _, l in ipairs(lines) do l:SetColorTexture(C.gold[1], C.gold[2], C.gold[3], 1) end
  end)
  btn:HookScript("OnLeave", function()
    for _, l in ipairs(lines) do l:SetColorTexture(C.grip[1], C.grip[2], C.grip[3], 1) end
  end)
end

-- A button that opens a menu beside itself: above it when `up`, else below. The menu closes on a
-- choice, Escape, a click elsewhere or a second click. generator(owner, root) runs once at load and
-- at every opening; leave it out and call SetupMenu later when it needs code defined further down.
function Style.MenuButton(parent, kind, up, generator)
  local btn = CreateFrame("DropdownButton", nil, parent)
  Style.Button(btn, kind)
  if up then
    btn:SetMenuAnchor(AnchorUtil.CreateAnchor("BOTTOMLEFT", btn, "TOPLEFT", 0, 2))
  else
    btn:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPLEFT", btn, "BOTTOMLEFT", 0, -2))
  end
  if generator then btn:SetupMenu(generator) end
  -- The button's own tooltip would cover the menu.
  btn:HookScript("OnMouseDown", function() GameTooltip:Hide() end)
  return btn
end

-- Shows a Blizzard atlas in the muted label colour, or a plain texture when the client lacks it.
function Style.SetIcon(texture, atlas, fallback)
  if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
    texture:SetAtlas(atlas)
  else
    texture:SetTexture(fallback)
  end
  texture:SetDesaturated(true)
  local c = Style.MUTED_COLOR
  texture:SetVertexColor(c.r, c.g, c.b)
end
