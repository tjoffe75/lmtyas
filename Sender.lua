local _, ns = ...

-- Sends one story line as at most one C_ChatInfo call, synchronously in the caller's stack
-- (the caller must be a hardware event handler). No timers, queues or retries.
local Sender = {}
ns.Sender = Sender

-- Send Design Contract (01-PROBE-REPORT.md): "none" keeps the emote untargeted; omitting names the target.
Sender.ANIM_TARGET_ARG = "none"
Sender.ANIM_TARGET_WARNING = false

-- ok = true means only "the call did not throw"; it does not prove delivery.
function Sender.Send(line)
  local kind = line and line.kind
  if kind == "note" then
    return { ok = true, sent = false, kind = "note" }
  end
  if kind ~= "say" and kind ~= "emote" and kind ~= "anim" then
    return { ok = false, sent = false, kind = tostring(kind), reason = "invalid", detail = "unknown kind" }
  end

  if C_ChatInfo.InChatMessagingLockdown() then
    return { ok = false, sent = false, kind = kind, reason = "lockdown" }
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
  local pok, err = pcall(C_ChatInfo.SendChatMessage, text, chatType)
  if not pok then
    return { ok = false, sent = false, kind = kind, reason = "error", detail = tostring(err) }
  end
  return { ok = true, sent = true, kind = kind }
end
