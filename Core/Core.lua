local addonName, ns = ...

-- Where the addon starts: the client's events and our own, printing to chat, the first load of the
-- saved data, and /lmtyas. Loaded before everything else.

-- Runs fn so that one failing listener is reported but never stops the others.
-- Lua 5.1 xpcall takes no extra arguments, hence the closure.
function ns.SafeCall(fn, ...)
  local n = select("#", ...)
  local args = { ... }
  return xpcall(function() return fn(unpack(args, 1, n)) end, geterrorhandler())
end

-- Single event frame; several handlers per WoW event are allowed.
local frame = CreateFrame("Frame")
local handlers = {}

function ns.RegisterEvent(event, fn)
  if not handlers[event] then
    handlers[event] = {}
    frame:RegisterEvent(event)
  end
  tinsert(handlers[event], fn)
end

frame:SetScript("OnEvent", function(_, event, ...)
  local list = handlers[event]
  if not list then return end
  for i = 1, #list do
    ns.SafeCall(list[i], event, ...)
  end
end)

-- In-addon event hub (not WoW events).
ns.Events = { _cb = {} }

function ns.Events:On(name, fn)
  local list = self._cb[name]
  if not list then
    list = {}
    self._cb[name] = list
  end
  tinsert(list, fn)
end

function ns.Events:Fire(name, ...)
  local list = self._cb[name]
  if not list then return end
  for i = 1, #list do
    ns.SafeCall(list[i], ...)
  end
end

-- A chat line that only the player sees, marked as ours.
function ns.Print(text)
  print(ns.Copy.prefix .. text)
end

-- Subcommand extension table consulted by /lmtyas.
ns.SlashHandlers = {}

ns.RegisterEvent("ADDON_LOADED", function(_, loaded)
  if loaded ~= addonName then return end
  -- LMTYAS_DB is still exactly what the client restored here.
  ns.Events:Fire("ADDON_LOADED_PRE")
  ns.DB:Init()
  frame:UnregisterEvent("ADDON_LOADED")
end)

-- Opens Key Bindings at our header. The section stays collapsed (expanding it would touch
-- Blizzard internals), so the expand hint always prints. Never opens in combat.
function ns.OpenKeybindings()
  local Copy = ns.Copy
  if InCombatLockdown() then
    ns.Print(Copy.keysCombat)
    return false
  end
  local opened = false
  if Settings and Settings.OpenToCategory and Settings.KEYBINDINGS_CATEGORY_ID then
    opened = pcall(Settings.OpenToCategory, Settings.KEYBINDINGS_CATEGORY_ID, BINDING_HEADER_LMTYAS)
  end
  if not opened and SettingsPanel and SettingsPanel.Open then
    opened = pcall(SettingsPanel.Open, SettingsPanel)
  end
  if opened then
    print(Copy.keysExpandFmt:format(BINDING_HEADER_LMTYAS))
  else
    print(Copy.keysFallbackFmt:format(BINDING_HEADER_LMTYAS))
  end
  return opened
end

ns.SlashHandlers.keys = function() ns.OpenKeybindings() end

-- The only path that deletes data: always confirmed by LMTYAS_RESET, refused in combat.
function ns.ResetAll()
  if InCombatLockdown() then
    ns.Print(ns.Copy.resetCombat)
    return
  end
  ns.Util.Ask("LMTYAS_RESET")
end

ns.SlashHandlers.reset = function() ns.ResetAll() end

ns.SlashHandlers.help = function()
  for _, line in ipairs(ns.Copy.help) do ns.Print(line) end
end

-- The welcome window opens once per account, on the first world entry (after the loading screen).
-- The flag is set only once it was shown. Without a place to save it the window stays closed.
ns.RegisterEvent("PLAYER_ENTERING_WORLD", function()
  local db = ns.DB.db
  if not db or ns.DB.sessionOnly or db.seenWelcome == true then return end
  ns.Welcome:Show()
  db.seenWelcome = true
end)

SLASH_LMTYAS1 = "/lmtyas"
SlashCmdList["LMTYAS"] = function(msg)
  -- Only the subcommand is case-insensitive; arguments (story ids, import data) keep their case.
  msg = strtrim(msg or "")
  if msg == "" or msg:lower() == "toggle" then
    ns.ToggleMain()
    return
  end
  local first, rest = msg:match("^(%S+)%s*(.*)$")
  local handler = first and ns.SlashHandlers[first:lower()]
  if handler then
    handler(rest)
  else
    print(ns.Copy.unknownCommand)
  end
end
