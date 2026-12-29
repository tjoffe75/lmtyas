local _, ns = ...

-- Which window the addon opens: the Library to choose, the prompter in the middle of a story.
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
local function opens(want, label)
  for name, press in pairs(ways) do
    UI:Hide()
    Lib.frame:Hide()
    press()
    T.eq(shown(), want, label .. ", " .. name)
    press()
    T.eq(shown(), "", label .. ", " .. name .. " again closes")
  end
end

local _, id = ns.Own.Save("Three", "one\ntwo\nthree")
opens("library", "nothing told yet")
P:Load(id)
opens("library", "loaded but not begun")
P:Next()
opens("prompter", "in the middle")
WowStub.Fire("PLAYER_LOGOUT")
P:Resume()
opens("prompter", "in the middle, after logging in again")
P:Restart()
P.StartRehearsal()
opens("prompter", "rehearsing from line 1")
P.StopRehearsal()
while not P:State().finished do P:Skip() end
opens("library", "finished")

-- both open: one press closes both
P:Restart()
UI:Show()
Lib:Open()
ways.slash()
T.eq(shown(), "", "both close")

-- the key is only for the prompter
LMTYAS_Toggle()
T.eq(shown(), "prompter", "the key opens the prompter before a story has begun")
Lib:Open()
LMTYAS_Toggle()
T.eq(shown(), "library", "and leaves the Library alone")

-- opening never sends
T.eq(#WowStub.calls, 1, "only Next sent a line")

return T.failures()
