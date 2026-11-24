local addonName, ns = ...

-- Runs fn so that one failing listener is reported but never stops the others (WR-04).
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
    print("lmtyas: " .. Copy.keysCombat)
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
    print("lmtyas: " .. ns.Copy.resetCombat)
    return
  end
  StaticPopup_Show("LMTYAS_RESET")
end

ns.SlashHandlers.reset = function() ns.ResetAll() end

ns.SlashHandlers.help = function()
  for _, line in ipairs(ns.Copy.help) do print("lmtyas: " .. line) end
end

-- One welcome line per account, printed on the first world entry (chat frames are live after the
-- loading screen; research A6). The flag is set only in the call that printed, and never for newer-schema data.
ns.RegisterEvent("PLAYER_ENTERING_WORLD", function()
  if type(LMTYAS_DB) ~= "table" then return end
  if type(LMTYAS_DB.schema) ~= "number" or LMTYAS_DB.schema > 1 then return end
  if LMTYAS_DB.seenWelcome == true then return end
  print(ns.Copy.welcome)
  LMTYAS_DB.seenWelcome = true
end)

SLASH_LMTYAS1 = "/lmtyas"
SlashCmdList["LMTYAS"] = function(msg)
  -- Only the subcommand is case-insensitive; arguments (story ids, import data) keep their case.
  msg = strtrim(msg or "")
  if msg == "" or msg:lower() == "toggle" then
    ns.UI:Toggle()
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
