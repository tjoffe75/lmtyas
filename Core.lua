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
    print("lmtyas: /lmtyas to open or close the window.")
    print("lmtyas: /lmtyas settings opens the options.")
  end
end
