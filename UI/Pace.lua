local _, ns = ...
local UI = ns.UI

-- A thin line at the foot of the Send button that fills while the audience reads the last line. A hint and
-- nothing else: it never sends, moves or holds back anything.
local Pace = {}
ns.Pace = Pace

local BASE, PER_SECOND, SHORTEST, LONGEST = 1.5, 17, 2.5, 12

local track = CreateFrame("Frame", nil, UI.sendButton)
Pace.track = track
track:SetHeight(2)
track:SetPoint("BOTTOMLEFT", UI.sendButton, "BOTTOMLEFT", 1, 1)
track:SetPoint("BOTTOMRIGHT", UI.sendButton, "BOTTOMRIGHT", -1, 1)
track:EnableMouse(false)
Pace.fill = track:CreateTexture(nil, "ARTWORK")
Pace.fill:SetPoint("TOPLEFT", track, "TOPLEFT", 0, 0)
Pace.fill:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", 0, 0)
Pace.fill:Hide()

-- Seconds to read a line. A letter of several bytes counts once.
function Pace.Seconds(text)
  local _, letters = text:gsub("[^\128-\191]", "")
  return math.max(SHORTEST, math.min(LONGEST, BASE + letters / PER_SECOND))
end

local startedAt, seconds -- of the line being read, or nil

local function draw()
  local part = startedAt and math.max(0, math.min(1, (GetTime() - startedAt) / seconds)) or 0
  Pace.part = part
  if part >= 1 then
    Pace.fill:SetColorTexture(0.941, 0.816, 0.565, 1)
  else
    Pace.fill:SetColorTexture(0.878, 0.690, 0.376, 0.7)
  end
  Pace.fill:SetWidth(math.max(0.01, track:GetWidth() * part))
  Pace.fill:SetShown(part > 0)
  if part >= 1 or not startedAt then track:SetScript("OnUpdate", nil) end
end

local function start(text)
  startedAt, seconds = GetTime(), Pace.Seconds(text)
  track:SetScript("OnUpdate", draw)
  draw()
end

local function clear()
  startedAt = nil
  draw()
end

-- Background news about a line that was heard, a pick, and emotes turned on or off: the audience is still reading.
local KEEPS = { pick = true, emotes = true, late = true, lateclear = true }

ns.Events:On("CURSOR_CHANGED", function(_, result, cause)
  if cause == "sent" or cause == "rehearsed" then
    start(result.text or "")
  elseif not KEEPS[cause] then
    clear()
  end
end)
-- A refused press leaves the line of the send before it. One that failed afterwards was never read.
ns.Events:On("SEND_FAILED", function(_, result)
  if result.async then clear() end
end)
track:SetScript("OnSizeChanged", draw)

-- Off: hidden, and a hidden frame runs nothing.
function Pace.Apply()
  track:SetShown(ns.DB.ui.showPace)
end

ns.Events:On("DB_READY", function()
  if type(ns.DB.ui.showPace) ~= "boolean" then ns.DB.ui.showPace = true end
  Pace.Apply()
end)
