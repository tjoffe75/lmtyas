-- Put in front of every scenario by tools/sim_check.py. LMT_NS is added to the unpacked copy of
-- the addon only; the addon itself has no such global.
local ns = LMT_NS

-- Printed, and kept as invisible text: a run that takes a picture prints nothing, but lists frames.
local results = CreateFrame("Frame", "LMTSimResults", UIParent)
results:SetPoint("CENTER")
results:SetSize(1, 1)
results:SetAlpha(0)
local function report(line)
  line = "SIM " .. line:gsub("[\r\n]+", " "):gsub('["|]', "'")
  print(line)
  local text = results:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  text:SetPoint("CENTER")
  text:SetText(line)
end

local handler = geterrorhandler()
seterrorhandler(function(err)
  report("error " .. tostring(err))
  return handler(err)
end)

local function check(name, ok)
  report((ok and "ok " or "FAIL ") .. name)
end

-- The simulator runs no timers without a window, so time only moves when a scenario moves it.
local queue, now = {}, GetTime()
GetTime = function() return now end
C_Timer.After = function(seconds, fn) queue[#queue + 1] = { at = now + seconds, fn = fn } end
local function wait(seconds)
  now = now + seconds
  table.sort(queue, function(a, b) return a.at < b.at end)
  while queue[1] and queue[1].at <= now do table.remove(queue, 1).fn() end
end

-- Nothing in the simulator reaches a chat server; this counts what the addon asks to send.
local sent = {}
C_ChatInfo.SendChatMessage = function(text, kind) sent[#sent + 1] = kind .. " " .. text end

local LANTERN = "The lantern went out.\n/e raises a hand.\nÅ, ä and ö were spoken softly."
local function saveTwo()
  ns.Own.Save("The Lantern of Åsa", LANTERN, nil, { zones = { "Duskwood" }, tags = { "ghost" } })
  ns.Own.Save("[Story] A tricky title", "First line.\n[Story] not a title\nLast line.")
end
local function own(title)
  for _, entry in ipairs(ns.Own.List()) do
    local record = ns.Own.Get(entry.id)
    if record.title == title then return record, entry.id end
  end
end
local function paste(text)
  ns.Import:Open()
  ns.Import.box:GetEditBox():SetText(text)
  ns.Import:Refresh() -- the simulator tells the box about new text only in the next frame
end
local function copiedText()
  local box
  local function walk(frame)
    for _, child in ipairs({ frame:GetChildren() }) do
      if child:GetObjectType() == "EditBox" then box = child end
      walk(child)
    end
  end
  walk(LMTYASCopyTextFrame)
  return box:GetText()
end

if LMTYASWelcomeFrame then LMTYASWelcomeFrame:Hide() end
