local _, ns = ...

-- The addon opens the Library, with a story in progress selected and Tell reading Continue. When it
-- was closed on the prompter in the middle of a story, it opens there again.
LMTYAS_DB, LMTYAS_CharDB = nil, nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, Lib = ns.Player, ns.UI, ns.LibraryUI
local ways = {
  slash = function() SlashCmdList["LMTYAS"]("") end,
  minimap = function() WowStub.Click(ns.MinimapButton.button) end,
  compartment = function() LMTYAS_OnAddonCompartmentClick("lmtyas", "LeftButton") end,
}
local function shown()
  return (UI:IsShown() and "prompter" or "") .. (Lib.frame:IsShown() and "library" or "")
end
local function opens(button, label)
  for name, press in pairs(ways) do
    UI:Hide()
    Lib.frame:Hide()
    press()
    T.eq(shown(), "library", label .. ", " .. name)
    T.eq(Lib.tellButton:GetText(), button, label .. ", " .. name .. ": button")
    press()
    T.eq(shown(), "", label .. ", " .. name .. " again closes")
  end
end

local _, id = ns.Own.Save("Three", "one\ntwo\nthree")
opens("Tell", "nothing told yet")
P:Load(id)
opens("Tell", "loaded but not begun")
P:Next()
Lib.selectedId = "b:hogger"
opens("Continue", "in the middle")
T.eq(Lib.selectedId, id, "the story in progress is selected")
WowStub.Fire("PLAYER_LOGOUT")
P:Resume()
opens("Continue", "in the middle, after logging in again")
Lib:Open()
Lib:Select("b:hogger")
T.eq(Lib.tellButton:GetText(), "Tell", "another story")
Lib:Select(id)
WowStub.Click(Lib.tellButton)
T.eq(shown(), "prompter", "Continue opens the prompter")
T.eq(P:State().pos, 2, "on the same line")
P:Restart()
P:StartRehearsal()
for name, press in pairs(ways) do
  UI:Hide()
  press()
  T.eq(shown(), "prompter", "closed while telling, " .. name .. ": the prompter again")
  press()
  T.eq(shown(), "", name .. " closes it")
end
Lib:Open()
opens("Continue", "rehearsing from line 1, closed on the Library")
P:StopRehearsal()
while not P:State().finished do P:Skip() end
opens("Tell", "finished")

-- finished on the prompter: there is nothing to go back to
UI:Show()
ways.slash()
ways.slash()
T.eq(shown(), "library", "a finished story does not come back")
P:Restart()
ways.slash()

-- the key is only for the prompter
LMTYAS_Toggle()
T.eq(shown(), "prompter", "the key opens the prompter before a story has begun")
Lib:Open()
LMTYAS_Toggle()
T.eq(shown(), "prompter", "in the place of the Library")

-- opening never sends
T.eq(#WowStub.calls, 1, "only Next sent a line")

return T.failures()
