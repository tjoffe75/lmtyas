local _, ns = ...
local Copy = ns.Copy
local Style = ns.Style

-- The main window: Library, Write and Settings are pages of it. Each page is a frame of its own, but
-- they share place and size, only one is shown at a time, and the same tabs stand at the top of all.
-- Only the prompter is a window apart, since it stays up while a story is told.
local Main = {}
ns.Main = Main

Main.KEYS = { "library", "write", "settings" }
Main.pages, Main.tabs = {}, {} -- key -> frame; key -> its row of tabs
local pages = Main.pages
local open = {} -- key -> what a click on its tab does

local function store()
  local ui = ns.DB.ui
  if type(ui.library) ~= "table" then ui.library = {} end
  return ui.library
end

-- Makes `frame` a page. show: opens it as it was left. Fixed parts of the title bar go to the left of
-- the close button.
function Main.Page(key, frame, show)
  pages[key], open[key] = frame, show
  frame:SetFrameStrata("DIALOG")
  frame:Hide()
  tinsert(UISpecialFrames, frame:GetName())
  ns.Window.Setup(frame, store, { defaultW = 760, defaultH = 540, minW = 620, minH = 520, group = pages })
  frame.TitleText:Hide() -- the tabs say where you are
  local row, before = {}, nil
  for _, k in ipairs(Main.KEYS) do
    local b = Style.Tab(frame, true)
    b:SetHeight(Style.BAR_H)
    b:Set(Copy.places[k], 0, k == key)
    if before then
      b:SetPoint("LEFT", before, "RIGHT", 20, 0)
    else
      b:SetPoint("TOPLEFT", frame, "TOPLEFT", Style.TITLE_X, 0)
    end
    b:SetScript("OnClick", function() if k ~= key then Main.Open(k) end end)
    Style.Tooltip(b, Copy.places[k], Copy.tipPlaces[k])
    row[k], before = b, b
  end
  Main.tabs[key] = row
  frame:HookScript("OnShow", function()
    for k, other in pairs(pages) do
      if k ~= key then other:Hide() end
    end
  end)
end

function Main.Open(key) open[key]() end

function Main.IsShown()
  for _, frame in pairs(pages) do
    if frame:IsShown() then return true end
  end
  return false
end

function Main.Hide()
  for _, frame in pairs(pages) do frame:Hide() end
end
