local _, ns = ...

BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"
BINDING_NAME_LMTYAS_TOGGLE = "Show / hide window"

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
