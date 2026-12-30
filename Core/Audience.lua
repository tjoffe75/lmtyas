local _, ns = ...

-- What nearby players answer: their latest /say, /e and ready-made emotes, for the prompter to show
--. In memory only and never saved. Text from other players is made plain first.
-- Nothing here sends, moves or answers anything.
local Audience = {}
ns.Audience = Audience

Audience.MAX = 3
Audience.LIFETIME = 30 -- seconds a reply stays

local active = false
local replies = {} -- oldest first: { text, name, kind = "say"|"emote", named, at }
local timerRunning = false

-- A letter for word edges. Bytes above 127 are parts of letters such as Å.
local function isLetter(byte)
  return byte ~= nil and (byte > 127 or string.char(byte):find("%w") ~= nil)
end

local function hasWord(text, word)
  if word == "" then return false end
  local from = 1
  while true do
    local s, e = text:find(word, from, true)
    if not s then return false end
    if not isLetter(text:byte(s - 1)) and not isLetter(text:byte(e + 1)) then return true end
    from = s + 1
  end
end

local function namesTeller(event, text)
  local me, surname = ns.Util.PlayerNames()
  -- lower() only changes a-z, so a name such as "Åke" is compared as written too.
  if type(me) == "string" and (hasWord(text, me) or hasWord(text:lower(), me:lower())) then return true end
  -- Many surnames are common words, so a surname counts only as it is written: "Stone", not "stone".
  if type(surname) == "string" and hasWord(text, surname) then return true end
  -- A ready-made emote aimed at the teller says "you" instead of the name.
  return event == "CHAT_MSG_TEXT_EMOTE" and hasWord(text:lower(), "you")
end

local function dropExpired()
  local limit = GetTime() - Audience.LIFETIME + 0.05
  while replies[1] and replies[1].at <= limit do table.remove(replies, 1) end
end

-- One timer at a time, for the oldest reply.
local function schedule()
  if timerRunning or not replies[1] then return end
  timerRunning = true
  C_Timer.After(math.max(0.1, replies[1].at + Audience.LIFETIME - GetTime()), function()
    timerRunning = false
    local before = #replies
    dropExpired()
    schedule()
    if #replies ~= before then ns.Events:Fire("REPLIES_CHANGED") end
  end)
end

-- Is this a line that can be read, from someone else, that the client itself shows?
local function mayShow(text, playerName, lineID, guid)
  -- First of all: a value the client keeps secret cannot be compared or measured.
  if issecretvalue and (issecretvalue(text) or issecretvalue(playerName) or issecretvalue(guid)) then return false end
  if type(text) ~= "string" or type(playerName) ~= "string" then return false end
  if ns.Util.IsOwnLine(playerName, guid) then return false end
  return not (type(lineID) == "number" and C_ChatInfo.IsChatLineCensored and C_ChatInfo.IsChatLineCensored(lineID))
end

local function onChat(event, text, playerName, _, _, _, _, _, _, _, _, lineID, guid)
  if not active or not mayShow(text, playerName, lineID, guid) then return end

  local name = ns.Util.PlainChat((playerName:gsub("%-.*$", "")))
  text = ns.Util.PlainChat(text)
  if text == "" then return end
  local named = namesTeller(event, text)
  local kind = event == "CHAT_MSG_SAY" and "say" or "emote"
  if event == "CHAT_MSG_TEXT_EMOTE" then
    -- The client's sentence already holds the name, sometimes with the realm.
    local s, e = text:find(playerName, 1, true)
    if s and name ~= "" then text = text:sub(1, s - 1) .. name .. text:sub(e + 1) end
    name = nil
  end
  replies[#replies + 1] = { text = text, name = name, kind = kind, named = named, at = GetTime() }
  if #replies > Audience.MAX then table.remove(replies, 1) end
  dropExpired()
  schedule()
  ns.Events:Fire("REPLIES_CHANGED")
end

ns.RegisterEvent("CHAT_MSG_SAY", onChat)
ns.RegisterEvent("CHAT_MSG_EMOTE", onChat)
ns.RegisterEvent("CHAT_MSG_TEXT_EMOTE", onChat)

-- Oldest first. Read only.
function Audience.List()
  return replies
end

-- Listens only while the prompter is open and the setting is on. Off forgets everything.
function Audience.SetActive(on)
  active = on == true
  if not active and replies[1] then
    replies = {}
    ns.Events:Fire("REPLIES_CHANGED")
  end
end
