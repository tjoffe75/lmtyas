local _, ns = ...

BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"
BINDING_NAME_LMTYAS_TOGGLE = "Show / hide window"
BINDING_NAME_LMTYAS_SEND_NEXT = "Send next line"

-- Canonical UI copy (UI-SPEC). UI.lua reads this at render time.
ns.Copy = {
  ready = "Ready. Press the button or your keybind to send line 1.",
  sent = "Sent line %d as %s. Press again for the next line.",
  note = "Note skipped. Nothing was sent.",
  finished = "That was the last line. Press Restart story to tell it again.",
  restarted = "Story restarted at line 1.",
  sendLabel = "Send next line",
  noteLabel = "Continue (note)",
  finishedLabel = "Story finished",
  hiddenSent = "lmtyas: sent line %d/%d.",
  targetWarning = "You have a target selected. This emote may name them. Clear your target first.",
  errors = {
    lockdown = "Cannot send right now: chat is restricted here. The story did not advance \226\128\148 move out of the restricted area and press again.",
    error = "The game refused that line. The story did not advance. Press again to retry.",
    invalid = "The game refused that line. The story did not advance. Press again to retry.",
    emote_rejected = "The emote animation did not play. The story did not advance. Press again to retry.",
  },
}

-- One synchronous Player:Next() per press; the caller is a hardware event (button or keybind).
function LMTYAS_SendNext()
  local before = ns.Player:State()
  local result = ns.Player:Next()
  if not ns.UI:IsShown() then
    if result.ok then
      print(ns.Copy.hiddenSent:format(result.index, before.total))
      if ns.Sender.ANIM_TARGET_WARNING and before.line and before.line.kind == "anim" and UnitExists("target") then
        print("lmtyas: " .. ns.Copy.targetWarning)
      end
      if ns.Player:State().finished then
        print("lmtyas: " .. ns.Copy.finished)
      end
    elseif result.reason == "finished" then
      print("lmtyas: " .. ns.Copy.finished)
    else
      print("lmtyas: " .. (ns.Copy.errors[result.reason] or ns.Copy.errors.error))
    end
  end
  return result
end

function LMTYAS_Toggle()
  ns.UI:Toggle()
end

function LMTYAS_OnAddonCompartmentClick(_, buttonName)
  if type(ns.CompartmentHook) == "function" and ns.CompartmentHook(buttonName) then
    return
  end
  ns.UI:Toggle()
end

function LMTYAS_OnAddonCompartmentEnter(_, menuButtonFrame)
  GameTooltip:SetOwner(menuButtonFrame, "ANCHOR_LEFT")
  GameTooltip:SetText("Let Me Tell You A Story")
  GameTooltip:AddLine("Click to open or close the teleprompter.", 1, 1, 1)
  GameTooltip:Show()
end

function LMTYAS_OnAddonCompartmentLeave()
  GameTooltip:Hide()
end
