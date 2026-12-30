local _, ns = ...

-- Shared "Campfire dark" look: palette, fonts, saved-value validation and the builders every window
-- uses. Calm on purpose: one thin edge, one filled button per window, and ember only for what is
-- chosen. Colour textures and Blizzard font objects only (no bundled media, no theme layer). The
-- builders for buttons and signs are in UI/StyleButtons.lua, those for fields, lists and scroll bars
-- in UI/StyleInputs.lua.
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
-- A plain area of one colour. The caller anchors it.
function Style.Strip(frame, layer, c, a, sub)
  local t = frame:CreateTexture(nil, layer, nil, sub or 0)
  t:SetColorTexture(c[1], c[2], c[3], a or 1)
  return t
end

-- Four strips occupying the band [outset - thickness, outset] measured outward from the frame edge.
local function ring(frame, outset, thickness, c, layer)
  local o = outset
  local top = Style.Strip(frame, layer, c)
  top:SetPoint("TOPLEFT", frame, "TOPLEFT", -o, o)
  top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", o, o)
  top:SetHeight(thickness)
  local bottom = Style.Strip(frame, layer, c)
  bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -o, -o)
  bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", o, -o)
  bottom:SetHeight(thickness)
  local left = Style.Strip(frame, layer, c)
  left:SetPoint("TOPLEFT", frame, "TOPLEFT", -o, o)
  left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -o, -o)
  left:SetWidth(thickness)
  local right = Style.Strip(frame, layer, c)
  right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", o, o)
  right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", o, -o)
  right:SetWidth(thickness)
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
  local bar = Style.Strip(parent, "BORDER", C.ember)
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
  local t = Style.Strip(parent, "ARTWORK", C.edgeSubtle)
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
