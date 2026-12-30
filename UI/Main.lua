local _, ns = ...
local Copy = ns.Copy
local Style = ns.Style

-- The main window: Library, Write and Settings are pages of it. Each page is a frame of its own, but
-- they share place and size, and the same tabs stand at the top of all. The prompter takes their
-- place while a story is told; UI/Window.lua sees to it that only one of them all is shown.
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
-- the close button. What stands under the title bar hangs from frame.Head, which grows when the strip
-- of a story in progress stands there (UI/Strip.lua).
function Main.Page(key, frame, show)
  pages[key], open[key] = frame, show
  frame:SetFrameStrata("DIALOG")
  frame:Hide()
  tinsert(UISpecialFrames, frame:GetName())
  ns.Window.Setup(frame, { w = 760, h = 540, minW = 620, minH = 530, store = store })
  frame.TitleText:Hide() -- the tabs say where you are
  frame.Head = CreateFrame("Frame", nil, frame)
  frame.Head:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
  frame.Head:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  frame.Head:SetHeight(Style.BAR_H)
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
