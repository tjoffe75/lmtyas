local _, ns = ...

-- Shared "Campfire dark" look: palette, fonts, saved-value validation and the
-- chrome/button/glow builders every window uses. Colour textures and Blizzard
-- font objects only (no bundled media, no theme layer).
ns.Style = {}
local Style = ns.Style

-- Palette (0-1 floats) ---------------------------------------------------------
Style.C = {
  fill = { 0.047, 0.039, 0.031 },
  edgeInner = { 0.353, 0.267, 0.157 },
  edgeSubtle = { 0.227, 0.173, 0.110 },
  edgeOuter = { 0.290, 0.212, 0.125 },
  edgeGap = { 0.102, 0.071, 0.039 },
  hairline = { 0, 0, 0 },
  edgeHi = { 0.541, 0.416, 0.227 },
  cap = { 0.816, 0.659, 0.314 },
  titleTop = { 0.141, 0.098, 0.055 },
  titleBottom = { 0.055, 0.039, 0.024 },
  plaqueBorder = { 0.416, 0.314, 0.188 },
  plaqueTop = { 0.227, 0.157, 0.078 },
  plaqueBottom = { 0.102, 0.063, 0.031 },
  buttonTop = { 0.118, 0.090, 0.063 },
  buttonBottom = { 0.047, 0.035, 0.024 },
  ember = { 1.0, 0.478, 0.125 },
  primaryBorder = { 0.784, 0.580, 0.251 },
  grip = { 0.604, 0.471, 0.251 },
  gold = NORMAL_FONT_COLOR,
}
local C = Style.C

Style.NOTE_COLOR = { r = 0.725, g = 0.671, b = 0.549 }
Style.MUTED_COLOR = { r = 0.784, g = 0.749, b = 0.682 }
Style.BADGE_COLORS = {
  say = { r = 1, g = 1, b = 1 },
  emote = { r = 1, g = 0.5, b = 0.25 },
  anim = { r = 0.878, g = 0.690, b = 0.376 },
  choice = { r = NORMAL_FONT_COLOR.r, g = NORMAL_FONT_COLOR.g, b = NORMAL_FONT_COLOR.b },
  note = { r = GRAY_FONT_COLOR.r, g = GRAY_FONT_COLOR.g, b = GRAY_FONT_COLOR.b },
}

-- Validators (SavedVariables are user-editable) --------------------------------
local finite = ns.Util.Finite

Style.DEFAULT_OPACITY = 0.95
Style.MIN_OPACITY = 0.7
Style.MAX_OPACITY = 1
-- 04.2 gap closure raised the default, so older saved opacity is replaced once.
Style.OPACITY_REV = 2
Style.PRESETS = { small = 11, normal = 12, large = 14 }
Style.DEFAULT_TEXT_SIZE = "normal"

function Style.ValidateOpacity(v)
  if not finite(v) then return Style.DEFAULT_OPACITY end
  if v < Style.MIN_OPACITY then v = Style.MIN_OPACITY end
  if v > Style.MAX_OPACITY then v = Style.MAX_OPACITY end
  return math.floor(v * 20 + 0.5) / 20
end

function Style.ValidateTextSize(v)
  if type(v) == "string" and Style.PRESETS[v] then return v end
  return Style.DEFAULT_TEXT_SIZE
end

function Style.ValidateFlag(v)
  return v == true
end

-- Fonts ------------------------------------------------------------------------
local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"
local rowPath = GameFontHighlight and GameFontHighlight:GetFont() or FALLBACK_FONT
local badgePath = GameFontNormalSmall and GameFontNormalSmall:GetFont() or FALLBACK_FONT

Style.fonts = {
  row = CreateFont("LMTYASRowFont"),
  badge = CreateFont("LMTYASBadgeFont"),
  sheet = CreateFont("LMTYASSheetFont"),
  secondary = _G.CreateFont("LMTYASSecondaryFont"),
}
for _, fo in pairs(Style.fonts) do
  fo:SetShadowColor(0, 0, 0, 1)
  fo:SetShadowOffset(1, -1)
end
Style.fonts.sheet:SetJustifyH("LEFT")
-- Muted label for the quieter "secondary" button kind (#c8bfae).
if _G.GameFontNormal then Style.fonts.secondary:CopyFontObject(_G.GameFontNormal) end
ns.Util.SetColor(Style.fonts.secondary, Style.MUTED_COLOR)

local function applyFonts(size)
  Style.fonts.row:SetFont(rowPath, size, "")
  Style.fonts.row:SetSpacing(0.45 * size)
  Style.fonts.badge:SetFont(badgePath, size - 2, "")
  Style.fonts.sheet:SetFont(rowPath, size - 1, "")
  Style.fonts.sheet:SetSpacing(0.45 * (size - 1))
end
applyFonts(Style.PRESETS.normal)

-- State and setters ------------------------------------------------------------
Style.opacity = Style.DEFAULT_OPACITY
Style.textSize = Style.DEFAULT_TEXT_SIZE
Style.fills = {}
Style.sheetBoxes = {}

local function saveSetting(key, value)
  if ns.DB and type(ns.DB.ui) == "table" then ns.DB.ui[key] = value end
end

function Style.SetOpacity(v)
  Style.opacity = Style.ValidateOpacity(v)
  saveSetting("opacity", Style.opacity)
  local f = C.fill
  for _, bg in ipairs(Style.fills) do
    bg:SetColorTexture(f[1], f[2], f[3], Style.opacity)
  end
  return Style.opacity
end

function Style.SetTextSize(key)
  key = Style.ValidateTextSize(key)
  Style.textSize = key
  saveSetting("textSize", key)
  local size = Style.PRESETS[key]
  applyFonts(size)
  if ns.UI then
    ns.UI.BADGE_W = 4 * size
    if ns.UI.measure then ns.UI.measure:SetFontObject(Style.fonts.row) end
  end
  for _, box in ipairs(Style.sheetBoxes) do box:SetFontObject(Style.fonts.sheet) end
  if ns.UI and ns.UI.list then
    ns.UI:RelayoutRows()
    ns.UI:Relayout()
  end
  return key
end

function Style.BindSheetFont(editBox)
  editBox:SetFontObject(Style.fonts.sheet)
  for _, b in ipairs(Style.sheetBoxes) do
    if b == editBox then return end
  end
  Style.sheetBoxes[#Style.sheetBoxes + 1] = editBox
end

-- Runs before UI_Window's Restore listener (registration order).
ns.Events:On("DB_READY", function()
  local ui = ns.DB and ns.DB.ui
  if type(ui) ~= "table" then return end
  if ui.opacityRev ~= Style.OPACITY_REV then ui.opacity = nil; ui.opacityRev = Style.OPACITY_REV end
  Style.SetOpacity(ui.opacity)
  Style.SetTextSize(ui.textSize)
  ui.libraryFiltersOpen = Style.ValidateFlag(ui.libraryFiltersOpen)
end)

-- Builders ---------------------------------------------------------------------
local function strip(frame, layer, c, a, sub)
  local t = frame:CreateTexture(nil, layer, nil, sub or 0)
  t:SetColorTexture(c[1], c[2], c[3], a or 1)
  return t
end

-- Four strips occupying the band [outset - thickness, outset] measured outward from the frame edge.
local function ring(frame, outset, thickness, c, layer)
  local o = outset
  local top = strip(frame, layer, c)
  top:SetPoint("TOPLEFT", frame, "TOPLEFT", -o, o)
  top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", o, o)
  top:SetHeight(thickness)
  local bottom = strip(frame, layer, c)
  bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -o, -o)
  bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", o, -o)
  bottom:SetHeight(thickness)
  local left = strip(frame, layer, c)
  left:SetPoint("TOPLEFT", frame, "TOPLEFT", -o, o)
  left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -o, -o)
  left:SetWidth(thickness)
  local right = strip(frame, layer, c)
  right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", o, o)
  right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", o, -o)
  right:SetWidth(thickness)
end

local function vgradient(tex, bottom, top, bottomA, topA)
  tex:SetColorTexture(1, 1, 1, 1)
  tex:SetGradient("VERTICAL",
    CreateColor(bottom[1], bottom[2], bottom[3], bottomA or 1),
    CreateColor(top[1], top[2], top[3], topA or 1))
end

function Style.Glow(parent)
  local g = parent:CreateTexture(nil, "BACKGROUND")
  g:SetAllPoints(parent)
  -- White base: SetGradient is a colour filter, an ember base would darken the fade.
  g:SetColorTexture(1, 1, 1, 1)
  g:SetGradient("HORIZONTAL",
    CreateColor(C.ember[1], C.ember[2], C.ember[3], 0.28),
    CreateColor(C.ember[1], C.ember[2], C.ember[3], 0))
  return g
end

function Style.HoverWash(button)
  local t = button:CreateTexture(nil, "HIGHLIGHT")
  t:SetAllPoints(button)
  t:SetColorTexture(1, 1, 1, 0.06)
  return t
end

local function closeFallback(frame)
  local b = CreateFrame("Button", nil, frame)
  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(b)
  bg:SetColorTexture(1, 0.1, 0.1, 1)
  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  fs:SetPoint("CENTER")
  fs:SetText("x")
  b:SetScript("OnClick", function() frame:Hide() end)
  return b
end

-- Centered title width budget: per side, 18 px plaque padding plus the 20 px close button at 4 px
-- and a 4 px gap, so the plaque stays inside the frame and clear of the close button.
Style.TITLE_SIDE = 46

-- Long titles (story titles run up to Story.TITLE_MAX bytes) truncate with an ellipsis.
function Style.FitTitle(frame)
  local text = frame.TitleText
  if not text then return end
  text:SetWidth(0)
  local max = (frame:GetWidth() or 0) - 2 * Style.TITLE_SIDE
  local w = text:GetStringWidth() or 0
  if max > 0 and w > max then text:SetWidth(max) end
end

-- Fill, metal edge and corner caps, without a title bar.
function Style.Panel(frame)
  frame.Bg = frame:CreateTexture(nil, "BACKGROUND")
  frame.Bg:SetAllPoints(frame)
  frame.Bg:SetColorTexture(C.fill[1], C.fill[2], C.fill[3], Style.opacity)
  Style.fills[#Style.fills + 1] = frame.Bg

  ring(frame, 0, 1, C.edgeInner, "BORDER")
  ring(frame, 2, 2, C.edgeGap, "BORDER")
  ring(frame, 3, 1, C.edgeOuter, "BORDER")
  ring(frame, 4, 1, C.hairline, "BORDER")

  -- Gold corner caps at the outer corners.
  for _, corner in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
    local dx = corner:find("LEFT") and -4 or 4
    local dy = corner:find("TOP") and 4 or -4
    local h = strip(frame, "ARTWORK", C.cap, 1, 2)
    h:SetSize(14, 2)
    h:SetPoint(corner, frame, corner, dx, dy)
    local v = strip(frame, "ARTWORK", C.cap, 1, 2)
    v:SetSize(2, 14)
    v:SetPoint(corner, frame, corner, dx, dy)
  end
end

-- Every lmtyas window is made here. WINDOW_SHOWN fires when one opens.
local windows = {}
function Style.AnyWindowVisible()
  for _, frame in ipairs(windows) do
    if frame:IsVisible() then return true end
  end
  return false
end

function Style.Window(frame, title)
  if frame.lmtyasStyled then return end
  Style.Panel(frame)
  windows[#windows + 1] = frame
  frame:HookScript("OnShow", function() ns.Events:Fire("WINDOW_SHOWN") end)

  -- Title bar.
  local bar = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
  bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
  bar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
  bar:SetHeight(28)
  vgradient(bar, C.titleBottom, C.titleTop)
  local barLine = strip(frame, "BACKGROUND", C.edgeHi, 1, 2)
  barLine:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
  barLine:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
  barLine:SetHeight(1)

  local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  frame.TitleText = text
  text:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
  text:SetShadowColor(0, 0, 0, 1)
  text:SetShadowOffset(1, -1)
  text:SetPoint("TOP", frame, "TOP", 0, -6)
  text:SetWordWrap(false)
  -- Callers set the title later through TitleText:SetText, so refit on every set and on resize.
  local setText = text.SetText
  text.SetText = function(self, s)
    setText(self, s)
    Style.FitTitle(frame)
  end
  frame:HookScript("OnSizeChanged", function() Style.FitTitle(frame) end)
  text:SetText(title or "")

  local pb = strip(frame, "ARTWORK", C.plaqueBorder, 1, 0)
  pb:SetPoint("TOPLEFT", text, "TOPLEFT", -18, 3)
  pb:SetPoint("BOTTOMRIGHT", text, "BOTTOMRIGHT", 18, -3)
  local pf = frame:CreateTexture(nil, "ARTWORK", nil, 1)
  pf:SetPoint("TOPLEFT", pb, "TOPLEFT", 1, -1)
  pf:SetPoint("BOTTOMRIGHT", pb, "BOTTOMRIGHT", -1, 1)
  vgradient(pf, C.plaqueBottom, C.plaqueTop)

  local ok, close = pcall(CreateFrame, "Button", nil, frame, "UIPanelCloseButton")
  if not ok or not close then close = closeFallback(frame) end
  close:SetSize(20, 20)
  close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
  frame.CloseButton = close

  frame.lmtyasStyled = true
end

local function brighten(c, k)
  return { math.min(c[1] * k, 1), math.min(c[2] * k, 1), math.min(c[3] * k, 1) }
end

function Style.Button(btn, kind)
  if btn.lmtyasStyled then return end
  btn.lmtyasStyled = true
  btn.lmtyasKind = kind

  local secondary = kind == "secondary"
  btn:SetNormalFontObject(secondary and Style.fonts.secondary or GameFontNormal)
  btn:SetHighlightFontObject(GameFontHighlight)
  btn:SetDisabledFontObject(GameFontDisable)
  if not btn:GetFontString() then
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("CENTER")
    btn:SetFontString(fs)
  end
  btn:SetPushedTextOffset(0, -1)

  local gradBottom, gradTop = C.buttonBottom, C.buttonTop
  if secondary then
    gradBottom, gradTop = brighten(C.buttonBottom, 0.7), brighten(C.buttonTop, 0.7)
  end
  local fill = btn:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints(btn)
  vgradient(fill, gradBottom, gradTop)

  local edgeColour = kind == "primary" and C.primaryBorder or (secondary and C.edgeInner or C.edgeHi)
  local hoverEdge = secondary and C.edgeHi or { 1, 0.82, 0 }
  local edges = {}
  local function edge(p1, p2, horizontal)
    local t = btn:CreateTexture(nil, "BORDER")
    t:SetColorTexture(edgeColour[1], edgeColour[2], edgeColour[3], 1)
    t:SetPoint(p1, btn, p1, 0, 0)
    t:SetPoint(p2, btn, p2, 0, 0)
    if horizontal then t:SetHeight(1) else t:SetWidth(1) end
    edges[#edges + 1] = t
  end
  edge("TOPLEFT", "TOPRIGHT", true)
  edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
  edge("TOPLEFT", "BOTTOMLEFT", false)
  edge("TOPRIGHT", "BOTTOMRIGHT", false)
  local function setEdges(r, g, b)
    for _, t in ipairs(edges) do t:SetColorTexture(r, g, b, 1) end
  end

  local inner
  if kind == "primary" then
    inner = btn:CreateTexture(nil, "BORDER", nil, 1)
    inner:SetAllPoints(btn)
    inner:SetColorTexture(1, 1, 1, 1)
    inner:SetGradient("VERTICAL",
      CreateColor(C.ember[1], C.ember[2], C.ember[3], 0.25),
      CreateColor(C.ember[1], C.ember[2], C.ember[3], 0))
  end

  local hover = btn:CreateTexture(nil, "BORDER", nil, 2)
  hover:SetAllPoints(btn)
  hover:SetColorTexture(1, 1, 1, 1)
  hover:SetGradient("VERTICAL", CreateColor(1, 0.627, 0.157, 0.35), CreateColor(1, 0.627, 0.157, 0))
  hover:Hide()

  local up, down = brighten(C.buttonTop, 1.15), brighten(C.buttonBottom, 1.15)
  local function disabled()
    return btn.IsEnabled and btn:IsEnabled() == false
  end
  local function restoreEdges()
    setEdges(edgeColour[1], edgeColour[2], edgeColour[3])
  end

  -- The ember look means "this is public": rehearsal takes it off the Send button (04.3).
  if inner then
    btn.lmtyasEmber = true
    function btn.lmtyasSetEmber(on)
      on = on and true or false
      if btn.lmtyasEmber == on then return end
      btn.lmtyasEmber = on
      inner:SetShown(on)
      edgeColour = on and C.primaryBorder or C.edgeHi
      if not disabled() then restoreEdges() end
    end
  end

  btn:HookScript("OnEnter", function()
    if disabled() then return end
    hover:Show()
    setEdges(hoverEdge[1], hoverEdge[2], hoverEdge[3])
  end)
  btn:HookScript("OnLeave", function()
    hover:Hide()
    if not disabled() then restoreEdges() end
  end)
  btn:HookScript("OnMouseDown", function()
    if disabled() then return end
    fill:SetColorTexture(1, 1, 1, 1)
    fill:SetGradient("VERTICAL",
      CreateColor(down[1], down[2], down[3], 1), CreateColor(up[1], up[2], up[3], 1))
  end)
  btn:HookScript("OnMouseUp", function()
    vgradient(fill, gradBottom, gradTop)
  end)
  local function applyDisabled()
    setEdges(0.35, 0.33, 0.30)
    hover:Hide()
    fill:SetDesaturated(true)
    fill:SetAlpha(0.5)
  end
  btn:HookScript("OnDisable", applyDisabled)
  btn:HookScript("OnEnable", function()
    restoreEdges()
    fill:SetDesaturated(false)
    fill:SetAlpha(1)
  end)
  if disabled() then applyDisabled() end
end

-- Tooltip on hover. titleFn/bodyFn are strings or functions evaluated at hover time (nil allowed).
-- Works while the frame is disabled; registers once per frame.
function Style.Tooltip(frame, titleFn, bodyFn, anchor)
  if frame.lmtyasTip then return end
  frame.lmtyasTip = true
  if frame.SetMotionScriptsWhileDisabled then frame:SetMotionScriptsWhileDisabled(true) end
  local function eval(v)
    if type(v) == "function" then return v() end
    return v
  end
  frame:HookScript("OnEnter", function(self)
    local title, body = eval(titleFn), eval(bodyFn)
    if not title and not body then return end
    GameTooltip:SetOwner(self, anchor or "ANCHOR_TOP")
    if title then GameTooltip:AddLine(title, 1, 0.82, 0) end
    if body then GameTooltip:AddLine(body, 1, 1, 1, true) end
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

function Style.FitButton(btn, minW)
  local fs = btn.GetFontString and btn:GetFontString()
  local w = fs and fs.GetStringWidth and fs:GetStringWidth() or 0
  btn:SetWidth(math.max(minW or 0, math.ceil(w or 0) + 24))
end

-- Small signs drawn with lines, as the grip is: { x1, y1, x2, y2 } from the bottom left of 18 x 18.
Style.GLYPH = 18
local GLYPHS = {
  up = { { 5, 7, 9, 12 }, { 9, 12, 13, 7 } },
  down = { { 5, 11, 9, 6 }, { 9, 6, 13, 11 } },
  plus = { { 4, 9, 14, 9 }, { 9, 4, 9, 14 } },
  minus = { { 4, 9, 14, 9 } },
  tick = { { 4, 9, 7, 5 }, { 7, 5, 14, 13 } },
}

function Style.Glyph(frame, kind)
  local c = Style.MUTED_COLOR
  for _, p in ipairs(GLYPHS[kind]) do
    local l = frame:CreateLine(nil, "OVERLAY")
    l:SetThickness(2)
    l:SetColorTexture(c.r, c.g, c.b, 1)
    l:SetStartPoint("BOTTOMLEFT", frame, p[1], p[2])
    l:SetEndPoint("BOTTOMLEFT", frame, p[3], p[4])
  end
end

-- A small borderless button for a row. kind "star" is Blizzard's own art and has SetOn(bool).
function Style.GlyphButton(parent, kind)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(Style.GLYPH, Style.GLYPH)
  b:RegisterForClicks("LeftButtonUp")
  local fill = b:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints(b)
  fill:SetColorTexture(C.buttonBottom[1], C.buttonBottom[2], C.buttonBottom[3], 0.9)
  Style.HoverWash(b)
  if kind == "star" then
    b.Icon = b:CreateTexture(nil, "ARTWORK")
    b.Icon:SetSize(14, 14)
    b.Icon:SetPoint("CENTER")
    function b.SetOn(_, on)
      b.on = on
      Style.SetIcon(b.Icon, on and "auctionhouse-icon-favorite" or "auctionhouse-icon-favorite-off",
        "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
      b.Icon:SetDesaturated(not on)
      if on then b.Icon:SetVertexColor(1, 1, 1) end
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
    for _, l in ipairs(lines) do l:SetColorTexture(C.cap[1], C.cap[2], C.cap[3], 1) end
  end)
  btn:HookScript("OnLeave", function()
    for _, l in ipairs(lines) do l:SetColorTexture(C.grip[1], C.grip[2], C.grip[3], 1) end
  end)
end

-- Inputs, dropdowns, scrollbars ---------------------------------------------------
-- Template children are only used when they really are widgets (nil-guarded, RESEARCH A5).
local function isObject(x)
  local t = type(x)
  return t == "table" or t == "userdata"
end

-- Four 1 px strips just inside the frame edge; returns them for recolouring.
local function innerRing(frame, c, layer)
  local list = {}
  local function add(p1, p2, horizontal)
    local t = strip(frame, layer, c, 1, 1)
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

function Style.InputFill(frame, outsetLeft)
  if frame.lmtyasFill then return frame.lmtyasFill end
  local t = frame:CreateTexture(nil, "BACKGROUND")
  t:SetColorTexture(0, 0, 0, 0.55)
  t:SetPoint("TOPLEFT", frame, "TOPLEFT", -(outsetLeft or 0), 0)
  t:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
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
  Style.InputFill(eb, 4)
  eb.lmtyasBorder = innerRing(eb, C.edgeHi, "BORDER")
  eb:HookScript("OnEditFocusGained", function()
    recolour(eb.lmtyasBorder, 1, 0.82, 0)
  end)
  eb:HookScript("OnEditFocusLost", function()
    recolour(eb.lmtyasBorder, C.edgeHi[1], C.edgeHi[2], C.edgeHi[3])
  end)
  eb:SetFontObject(Style.INPUT_FONT)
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

-- Only the addon's own closed dropdown button is skinned; Menu popups stay stock (taint).
function Style.Dropdown(d)
  if d.lmtyasStyled then return end
  d.lmtyasStyled = true
  if isObject(d.Background) then d.Background:SetAlpha(0) end
  local fill = d:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints(d)
  vgradient(fill, C.buttonBottom, C.buttonTop)
  local edges = innerRing(d, C.edgeHi, "BORDER")
  d:HookScript("OnEnter", function() recolour(edges, 1, 0.82, 0) end)
  d:HookScript("OnLeave", function() recolour(edges, C.edgeHi[1], C.edgeHi[2], C.edgeHi[3]) end)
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

  local lo, hi = CreateColor(0.541, 0.416, 0.227, 1), CreateColor(0.784, 0.627, 0.314, 1)
  local left = thumb:CreateTexture(nil, "ARTWORK")
  left:SetPoint("TOPLEFT", thumb, "TOPLEFT", 0, 0)
  left:SetPoint("BOTTOMRIGHT", thumb, "BOTTOM", 0, 0)
  left:SetColorTexture(1, 1, 1, 1)
  left:SetGradient("HORIZONTAL", lo, hi)
  local right = thumb:CreateTexture(nil, "ARTWORK")
  right:SetPoint("TOPLEFT", thumb, "TOP", 0, 0)
  right:SetPoint("BOTTOMRIGHT", thumb, "BOTTOMRIGHT", 0, 0)
  right:SetColorTexture(1, 1, 1, 1)
  right:SetGradient("HORIZONTAL", hi, lo)

  local back = track:CreateTexture(nil, "BACKGROUND")
  back:SetAllPoints(track)
  back:SetColorTexture(0.039, 0.031, 0.024, 1)
  local line = strip(track, "BACKGROUND", C.edgeSubtle, 1, 1)
  line:SetPoint("TOPLEFT", track, "TOPLEFT", 0, 0)
  line:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", 0, 0)
  line:SetWidth(1)
end
