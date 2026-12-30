local _, ns = ...

-- Shared "Campfire dark" look: palette, fonts, saved-value validation and the builders every window
-- uses. Calm on purpose: one thin edge, one filled button per window, and ember only for what is chosen. Colour textures and Blizzard
-- font objects only (no bundled media, no theme layer).
ns.Style = {}
local Style = ns.Style

-- Palette (0-1 floats) ---------------------------------------------------------
Style.C = {
  fill = { 0.059, 0.047, 0.039 },
  edge = { 0.353, 0.267, 0.157 },
  edgeSubtle = { 0.200, 0.157, 0.106 }, -- lines inside a window
  outline = { 0, 0, 0 },
  banner = { 0.141, 0.102, 0.063 }, -- behind the words that say this is a rehearsal
  button = { 0.102, 0.080, 0.059 },
  primaryTop = { 0.639, 0.290, 0.086 },
  primaryBottom = { 0.467, 0.188, 0.047 },
  primaryBorder = { 0.784, 0.471, 0.220 },
  ember = { 1.0, 0.478, 0.125 },
  thumb = { 0.420, 0.325, 0.188 },
  grip = { 0.420, 0.325, 0.188 },
  gold = { NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b },
}
local C = Style.C

Style.NOTE_COLOR = { r = 0.725, g = 0.671, b = 0.549 }
Style.MUTED_COLOR = { r = 0.702, g = 0.655, b = 0.573 } -- #b3a792
Style.DIM_COLOR = { r = 0.561, g = 0.514, b = 0.439 } -- #8f8370, for labels and counts
local GOLD = NORMAL_FONT_COLOR
-- The same colours for a part of a text.
local function code(c)
  local function byte(v) return math.floor(v * 255 + 0.5) end
  return ("|cff%02x%02x%02x"):format(byte(c.r), byte(c.g), byte(c.b))
end
Style.DIM_CODE, Style.MUTED_CODE, Style.GOLD_CODE = code(Style.DIM_COLOR), code(Style.MUTED_COLOR), code(GOLD)
Style.NOTE_CODE = code(Style.NOTE_COLOR)
Style.BADGE_COLORS = {
  say = { r = 0.702, g = 0.655, b = 0.573 }, -- quiet: most lines are spoken
  yell = { r = 1, g = 0.36, b = 0.33 },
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
-- The default was raised once, so older saved opacity is replaced once.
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

-- Fonts ------------------------------------------------------------------------
local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"
local rowPath = GameFontHighlight and GameFontHighlight:GetFont() or FALLBACK_FONT
local badgePath = GameFontNormalSmall and GameFontNormalSmall:GetFont() or FALLBACK_FONT

Style.fonts = {
  row = CreateFont("LMTYASRowFont"),
  current = CreateFont("LMTYASCurrentFont"), -- the line to say now
  badge = CreateFont("LMTYASBadgeFont"),
  sheet = CreateFont("LMTYASSheetFont"),
  secondary = _G.CreateFont("LMTYASSecondaryFont"),
  title = CreateFont("LMTYASTitleFont"), -- window titles
  heading = CreateFont("LMTYASHeadingFont"), -- the title of the chosen story
  item = CreateFont("LMTYASItemFont"), -- a story in a list
  small = CreateFont("LMTYASSmallFont"), -- the line under it, and facts
  place = CreateFont("LMTYASPlaceFont"), -- a page of the main window that is not open
}
for _, fo in pairs(Style.fonts) do
  fo:SetShadowColor(0, 0, 0, 1)
  fo:SetShadowOffset(1, -1)
end
Style.fonts.sheet:SetJustifyH("LEFT")
-- Muted label for the text-only "secondary" button kind.
if _G.GameFontNormal then Style.fonts.secondary:CopyFontObject(_G.GameFontNormal) end
ns.Util.SetColor(Style.fonts.secondary, Style.MUTED_COLOR)
Style.fonts.title:SetFont(rowPath, 14, "")
Style.fonts.place:SetFont(rowPath, 14, "")
Style.fonts.heading:SetFont(rowPath, 20, "")
Style.fonts.item:SetFont(rowPath, 13, "")
Style.fonts.small:SetFont(rowPath, 11, "")
ns.Util.SetColor(Style.fonts.title, NORMAL_FONT_COLOR)
ns.Util.SetColor(Style.fonts.place, Style.MUTED_COLOR)
ns.Util.SetColor(Style.fonts.heading, NORMAL_FONT_COLOR)
ns.Util.SetColor(Style.fonts.item, HIGHLIGHT_FONT_COLOR)
ns.Util.SetColor(Style.fonts.small, Style.MUTED_COLOR)

local function applyFonts(size)
  Style.fonts.row:SetFont(rowPath, size, "")
  -- Tight inside a line: the space between two lines must be clearly larger.
  Style.fonts.row:SetSpacing(0.2 * size)
  Style.fonts.current:SetFont(rowPath, size + 2, "")
  Style.fonts.current:SetSpacing(0.2 * (size + 2))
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
  if ns.UI then ns.UI.NUM_W = 2 * size end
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
  ui.libraryFiltersOpen = nil -- the filters are a menu since beta5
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

-- Marks the current line and every chosen row: an ember bar and a faint fade. Shown and hidden as one.
function Style.Glow(parent)
  local g = parent:CreateTexture(nil, "BACKGROUND")
  g:SetAllPoints(parent)
  -- White base: SetGradient is a colour filter, an ember base would darken the fade.
  g:SetColorTexture(1, 1, 1, 1)
  g:SetGradient("HORIZONTAL",
    CreateColor(C.ember[1], C.ember[2], C.ember[3], 0.19),
    CreateColor(C.ember[1], C.ember[2], C.ember[3], 0))
  local bar = strip(parent, "BORDER", C.ember)
  bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
  bar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
  bar:SetWidth(2)
  g.Bar = bar
  local show, hide = g.Show, g.Hide
  function g.Show(self) show(self) bar:Show() end
  function g.Hide(self) hide(self) bar:Hide() end
  function g.SetShown(self, on) if on then self:Show() else self:Hide() end end
  return g
end

function Style.HoverWash(button)
  local t = button:CreateTexture(nil, "HIGHLIGHT")
  t:SetAllPoints(button)
  t:SetColorTexture(1, 1, 1, 0.04)
  return t
end

-- A thin line across a window, or down it when `down`. The caller anchors it.
function Style.Rule(parent, down)
  local t = strip(parent, "ARTWORK", C.edgeSubtle)
  if down then t:SetWidth(1) else t:SetHeight(1) end
  return t
end

Style.BAR_H = 32 -- the title bar
Style.TITLE_X = 14
Style.TITLE_SIDE = 40 -- kept free on the right for the close button

-- Long titles (story titles run up to Story.TITLE_MAX bytes) truncate with an ellipsis.
function Style.FitTitle(frame)
  local text = frame.TitleText
  if not text then return end
  text:SetWidth(0)
  local max = (frame:GetWidth() or 0) - Style.TITLE_X - Style.TITLE_SIDE
  local w = text:GetStringWidth() or 0
  if max > 0 and w > max then text:SetWidth(max) end
end

-- Fill and a thin edge, without a title bar. Solid, so that a window hides what is behind it. Only
-- the prompter and its sheet are seeThrough: they follow the background opacity in the settings.
function Style.Panel(frame, seeThrough)
  frame.Bg = frame:CreateTexture(nil, "BACKGROUND")
  frame.Bg:SetAllPoints(frame)
  frame.Bg:SetColorTexture(C.fill[1], C.fill[2], C.fill[3], seeThrough and Style.opacity or 1)
  if seeThrough then Style.fills[#Style.fills + 1] = frame.Bg end
  ring(frame, 0, 1, C.edge, "BORDER")
  ring(frame, 1, 1, C.outline, "BORDER")
end

-- A window that is dragged by any empty part of it and stays on the screen. onStop: what to do when
-- it is let go; without one it opens in its usual place after a login.
function Style.Movable(frame, onStop)
  frame:SetMovable(true)
  frame:SetDontSavePosition(true)
  frame:SetClampedToScreen(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", onStop or frame.StopMovingOrSizing)
end

-- Puts a side panel beside a window: to the right, or to the left when the right has no room. With
-- no room on either side it lies over the window's right part, `bottom` px above its lower edge.
Style.DOCK_GAP = 10
local MIN_GAP = 2
function Style.Dock(panel, window, width, bottom)
  local left, right, screen = window:GetLeft(), window:GetRight(), UIParent:GetRight()
  local known = type(left) == "number" and type(right) == "number" and type(screen) == "number"
  local roomRight = known and screen - right - width or Style.DOCK_GAP
  local roomLeft = known and left - width or 0
  local gap = math.min(Style.DOCK_GAP, math.max(roomRight, roomLeft)) -- narrower when that makes it fit
  panel:ClearAllPoints()
  if roomRight >= gap and gap >= MIN_GAP then
    panel:SetPoint("TOPLEFT", window, "TOPRIGHT", gap, 0)
    panel:SetPoint("BOTTOMLEFT", window, "BOTTOMRIGHT", gap, 0)
  elseif gap >= MIN_GAP then
    panel:SetPoint("TOPRIGHT", window, "TOPLEFT", -gap, 0)
    panel:SetPoint("BOTTOMRIGHT", window, "BOTTOMLEFT", -gap, 0)
  else
    panel:SetPoint("TOPRIGHT", window, "TOPRIGHT", -6, -Style.BAR_H - 6)
    panel:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -6, bottom)
  end
  panel:SetFrameLevel(window:GetFrameLevel() + 50)
end

-- Every lmtyas window is made here. WINDOW_SHOWN fires when one opens.
local windows = {}
function Style.AnyWindowVisible()
  for _, frame in ipairs(windows) do
    if frame:IsVisible() then return true end
  end
  return false
end

function Style.Window(frame, title, seeThrough)
  if frame.lmtyasStyled then return end
  Style.Panel(frame, seeThrough)
  windows[#windows + 1] = frame
  -- The window opened or clicked last is in front, whole. A docked panel follows its window.
  local own = frame:GetParent() == UIParent
  if own then frame:SetToplevel(true) end
  frame:HookScript("OnShow", function()
    if own then frame:Raise() end
    ns.Events:Fire("WINDOW_SHOWN")
  end)

  -- Title bar: the title to the left, a line under it.
  local barLine = Style.Rule(frame)
  barLine:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -Style.BAR_H)
  barLine:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -Style.BAR_H)

  local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.TitleText = text
  text:SetFontObject(Style.fonts.title)
  text:SetPoint("LEFT", frame, "TOPLEFT", Style.TITLE_X, -Style.BAR_H / 2)
  text:SetJustifyH("LEFT")
  text:SetWordWrap(false)
  -- Callers set the title later through TitleText:SetText, so refit on every set and on resize.
  local setText = text.SetText
  text.SetText = function(self, s)
    setText(self, s)
    Style.FitTitle(frame)
  end
  frame:HookScript("OnSizeChanged", function() Style.FitTitle(frame) end)
  text:SetText(title or "")

  local close = CreateFrame("Button", nil, frame)
  close:SetSize(Style.GLYPH, Style.GLYPH)
  close:SetPoint("RIGHT", frame, "TOPRIGHT", -8, -Style.BAR_H / 2)
  local lines = Style.Glyph(close, "close")
  local function colour(r, g, b)
    for _, l in ipairs(lines) do l:SetColorTexture(r, g, b, 1) end
  end
  close:HookScript("OnEnter", function() colour(1, 0.38, 0.25) end)
  close:HookScript("OnLeave", function() colour(Style.MUTED_COLOR.r, Style.MUTED_COLOR.g, Style.MUTED_COLOR.b) end)
  close:SetScript("OnClick", function() frame:Hide() end)
  frame.CloseButton = close

  frame.lmtyasStyled = true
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
  local line = strip(b, "OVERLAY", C.ember)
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

-- Gold title and white body, in the game's tooltip or in one that a menu hands out.
function Style.TooltipLines(tooltip, title, body)
  if title then tooltip:AddLine(title, GOLD.r, GOLD.g, GOLD.b) end
  if body then tooltip:AddLine(body, 1, 1, 1, true) end
end

-- A text that starts at the left. font: the name of a font of the game, or one of Style.fonts.
-- opts = { width, wrap, color }.
function Style.Text(parent, font, opts)
  opts = opts or {}
  local named = type(font) == "string"
  local fs = parent:CreateFontString(nil, "OVERLAY", named and font or "GameFontHighlight")
  if not named then fs:SetFontObject(font) end
  fs:SetJustifyH("LEFT")
  if opts.wrap ~= nil then fs:SetWordWrap(opts.wrap) end
  if opts.width then fs:SetWidth(opts.width) end
  if opts.color then ns.Util.SetColor(fs, opts.color) end
  return fs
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
    Style.TooltipLines(GameTooltip, title, body)
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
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

-- Inputs, dropdowns, scrollbars ---------------------------------------------------
-- Template children are only used when they really are widgets (so nil is allowed).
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
  local t = strip(thumb, "ARTWORK", C.thumb)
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
