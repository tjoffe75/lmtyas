local _, ns = ...

-- Echo backstop (D-16, D-17): a line the client silently drops produces no block event and no
-- error, so after each say/emote send we wait for the teller's own chat echo. This file only
-- does bookkeeping: it never sends, never retries. The timer calls Player:EchoTimeout, which
-- rolls the cursor back or flags the line; the teller presses again themselves.
local Echo = {}
ns.Echo = Echo

-- Probe: own echo arrives 0.12-0.28 s, max seen 0.56 s (RESEARCH Open Question 2).
-- 3 s leaves headroom for world lag: a timeout that fires on a delivered line makes the
-- teller press again and the campfire hears it twice (a late echo still corrects the cursor).
Echo.ECHO_TIMEOUT = 3.0

-- Trim, collapse whitespace runs, lower-case: the contract Player's matcher also follows.
function Echo.Normalize(text)
  return (strtrim(tostring(text)):gsub("%s+", " "):lower())
end

ns.Events:On("SEND_PENDING", function(p)
  C_Timer.After(Echo.ECHO_TIMEOUT, function()
    ns.Player:EchoTimeout(p.seq)
  end)
end)

local function onChat(event, text, playerName, _, _, _, _, _, _, _, _, _, guid)
  -- Secret values (chat lockdown) cannot be compared; ignore the message.
  if issecretvalue and (issecretvalue(text) or issecretvalue(playerName) or issecretvalue(guid)) then return end
  if type(text) ~= "string" then return end
  local mine
  if guid ~= nil and guid ~= "" then
    mine = guid == UnitGUID("player")
  else
    local me = UnitName("player")
    mine = type(playerName) == "string" and me ~= nil
      and (playerName == me or playerName:sub(1, #me + 1) == me .. "-")
  end
  if not mine then return end
  ns.Player:ConfirmEcho(event == "CHAT_MSG_SAY" and "say" or "emote", text)
end

ns.RegisterEvent("CHAT_MSG_SAY", onChat)
ns.RegisterEvent("CHAT_MSG_EMOTE", onChat)
