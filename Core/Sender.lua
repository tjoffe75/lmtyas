local _, ns = ...

-- Sends one story line as at most one C_ChatInfo call, synchronously in the caller's stack
-- (the caller must be a hardware event handler). No timers, queues or retries.
local Sender = {}
ns.Sender = Sender

-- Send Design Contract (01-PROBE-REPORT.md): "none" keeps the emote untargeted; omitting names the target.
Sender.ANIM_TARGET_ARG = "none"

-- Set only while SendChatMessage runs: ADDON_ACTION_BLOCKED fires synchronously inside the call
-- when the client refuses it. Matched on the in-send flag and our addon name, never on the
-- function string (T-02-22).
local inSend, blockedDuringSend = false, false
ns.RegisterEvent("ADDON_ACTION_BLOCKED", function(_, addon)
  if inSend and addon == "lmtyas" then blockedDuringSend = true end
end)

-- nil | "lockdown" | "restricted". Every API is existence-checked and pcall'd so a missing or
-- throwing API counts as "not blocked" and never breaks the send (WR-03).
function Sender.ChatBlockedReason()
  if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown then
    local ok, locked = pcall(C_ChatInfo.InChatMessagingLockdown)
    if ok and locked then return "lockdown" end
  end
  if C_RestrictedActions and C_RestrictedActions.GetAddOnRestrictionState
    and Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionState then
    local ok, state = pcall(C_RestrictedActions.GetAddOnRestrictionState, Enum.AddOnRestrictionType.Chat)
    if ok and state ~= nil and state == Enum.AddOnRestrictionState.Active then return "restricted" end
  end
  return nil
end

-- ok = true means only "the call did not throw"; it does not prove delivery.
function Sender.Send(line)
  local kind = line and line.kind
  if kind ~= "say" and kind ~= "emote" and kind ~= "anim" then
    return { ok = false, sent = false, kind = tostring(kind), reason = "invalid", detail = "unknown kind" }
  end

  local why = Sender.ChatBlockedReason()
  if why then
    return { ok = false, sent = false, kind = kind, reason = why }
  end

  if kind == "anim" then
    local token = line.token
    if not ns.Story.ANIM_NAMES[token] then
      return { ok = false, sent = false, kind = kind, reason = "invalid", detail = "token not whitelisted" }
    end
    local pok, ret
    if Sender.ANIM_TARGET_ARG == "omit" then
      pok, ret = pcall(C_ChatInfo.PerformEmote, token)
    else
      pok, ret = pcall(C_ChatInfo.PerformEmote, token, "none")
    end
    if not pok then
      return { ok = false, sent = false, kind = kind, reason = "error", detail = tostring(ret) }
    end
    -- PerformEmote returns false even when the animation played (probe Q3): the
    -- return value is not a failure signal, only a throw is.
    return { ok = true, sent = true, kind = kind }
  end

  local text = ns.Story.Sanitize(line.text or "")
  if text == "" then
    return { ok = false, sent = false, kind = kind, reason = "invalid", detail = "empty text" }
  end
  local chatType = (kind == "say") and "SAY" or "EMOTE"
  inSend, blockedDuringSend = true, false
  local pok, err = pcall(C_ChatInfo.SendChatMessage, text, chatType)
  inSend = false
  if not pok then
    return { ok = false, sent = false, kind = kind, reason = "error", detail = tostring(err) }
  end
  if blockedDuringSend then
    blockedDuringSend = false
    return { ok = false, sent = false, kind = kind, reason = "blocked" }
  end
  return { ok = true, sent = true, kind = kind }
end
