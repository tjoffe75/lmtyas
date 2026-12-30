local _, ns = ...

-- The ways in from outside: what the key bindings, the minimap button and the AddOn Compartment call,
-- and what the teller is told in chat when the prompter is not in view. Loaded last.

ns.Events:On("RESUME_NOTICE", function(notice, pos)
  if notice == "updated" then
    ns.Print(ns.Copy.resumeUpdated:format(pos))
  else
    ns.Print(ns.Copy.resumeChanged)
  end
end)

-- Rehearsal lines go to the teller's own chat frame only, always marked and never in the say or
-- emote colour, so they cannot be taken for a public line.
local function printRehearsal(text)
  print(ns.Style.NOTE_CODE .. ns.Copy.rehearsalPrefix .. text .. "|r")
end

-- Feedback for a key press while the window is hidden.
local function report(text)
  if ns.Player:IsRehearsing() then printRehearsal(text) else ns.Print(text) end
end

local function reportPosition()
  local s = ns.Player:State()
  if s.rehearsing then
    printRehearsal(ns.Copy.rehearsalAtFmt:format(s.pos, s.sendableTotal))
  else
    print(ns.Copy.hiddenAt:format(s.pos, s.sendableTotal))
  end
end

local function reportFinished()
  report(ns.Player:IsRehearsing() and ns.Copy.rehearsalDoneChat or ns.Copy.finishedChat)
end

ns.Events:On("REHEARSED", function(result)
  local Copy = ns.Copy
  if result.kind == "anim" then
    printRehearsal(Copy.rehearsalAnimFmt:format(ns.Story.ANIM_NAMES[result.token] or ""))
  else
    printRehearsal(Copy.rehearsalFmt[result.kind]:format(result.text))
  end
end)

-- A public line from just before the rehearsal turned out not to be heard.
ns.Events:On("LIVE_SEND_PROBLEM", function(reason, pos)
  ns.Print((reason == "failed" and ns.Copy.errorsFull.no_echo or ns.Copy.unconfirmedFull:format(pos)))
end)

-- Hidden window: show the pending choice in chat so the teller can pick by number.
local function printChoice(state)
  local c = state.choice
  if not c then return end
  report(ns.Copy.choiceHeader:format(c.prompt))
  for i, label in ipairs(c.options) do
    report(ns.Copy.choiceOption:format(i, label))
  end
end

-- A press while a page stands in the prompter's place only goes back to the story, so that no line is
-- sent or passed unseen. Returns what the press did, or nil when it should do its usual work.
local function goBack()
  local state = ns.Player:State()
  if not state.storyId or not ns.Main.IsShown() then return nil end
  ns.UI:Show()
  if not state.finished and not state.choice then
    ns.UI:SetBaseStatus(ns.Copy.returnedFmt:format(state.pos), "neutral")
  end
  return { ok = false, reason = "returned" }
end

-- One synchronous Player:Next() per press; the caller is a hardware event (button or keybind).
function LMTYAS_SendNext()
  local back = goBack()
  if back then return back end
  local before = ns.Player:State()
  local result = ns.Player:Next()
  if ns.UI:IsShown() then
    if not result.ok and result.reason == "choice_pending" and ns.UI.ShowNavRefusal then
      ns.UI:ShowNavRefusal(result.reason)
    elseif result.reason == "finished" then
      ns.UI:ShowFinished()
    end
  else
    if result.ok then
      -- A rehearsed line has already printed itself.
      if not result.rehearsed then print(ns.Copy.hiddenSent:format(result.pos, before.sendableTotal)) end
      if ns.Player:State().finished then reportFinished() end
      printChoice(ns.Player:State())
    elseif result.reason == "finished" then
      reportFinished()
    elseif result.reason == "no_story" then
      ns.Print(ns.Copy.errorsFull.no_story)
    elseif result.reason == "choice_pending" then
      report(ns.Copy.errorsFull.choice_pending)
      printChoice(ns.Player:State())
    else
      ns.Print((ns.Copy.errorsFull[result.reason] or ns.Copy.errorsFull.error))
    end
  end
  return result
end

-- Navigation never sends. Hidden window: report through chat; shown: the UI status line.
local function reportNav(result)
  if ns.UI:IsShown() then
    if not result.ok and ns.UI.ShowNavRefusal then ns.UI:ShowNavRefusal(result.reason) end
    return
  end
  if result.ok then
    reportPosition()
  else
    report(ns.Copy.errorsFull[result.reason] or ns.Copy.errorsFull.error)
  end
end

function LMTYAS_Prev()
  local back = goBack()
  if back then return back end
  local result = ns.Player:Prev()
  reportNav(result)
  return result
end

function LMTYAS_Skip()
  local back = goBack()
  if back then return back end
  local result = ns.Player:Skip()
  reportNav(result)
  return result
end

-- Picking sends nothing (pure navigation). Silent when there is no choice to pick.
function LMTYAS_Choose(n)
  local back = ns.Player:State().choice and goBack()
  if back then return back end
  local result = ns.Player:Choose(n)
  if not result.ok then return result end
  if not ns.UI:IsShown() then
    report(ns.Copy.picked:format(result.option, result.label))
    reportPosition()
  end
  return result
end

StaticPopupDialogs["LMTYAS_RESTART"] = {
  text = ns.Copy.restartConfirm,
  button1 = YES,
  button2 = NO,
  OnAccept = function() ns.Player:Restart() end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["LMTYAS_RESET"] = {
  text = ns.Copy.resetDialog,
  button1 = ns.Copy.resetAccept,
  button2 = ns.Copy.cancelLabel,
  OnAccept = function()
    if InCombatLockdown() then
      ns.Print(ns.Copy.resetCombat)
      return
    end
    LMTYAS_DB = nil
    LMTYAS_CharDB = nil
    ReloadUI()
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  exclusive = true,
}

-- Mid-story restart asks first; shown even with the window hidden. A rehearsal has nothing to lose.
function LMTYAS_Restart()
  if not ns.Player:IsRehearsing() and ns.Player:IsMidStory() then
    ns.Util.Ask("LMTYAS_RESTART")
  else
    ns.Player:Restart()
  end
end

function LMTYAS_ToggleRehearsal()
  if ns.Player:IsRehearsing() then return ns.Player:StopRehearsal() end
  return ns.Player:StartRehearsal()
end

-- The key is for the middle of a telling: always the prompter, in the place of what else is open.
function LMTYAS_Toggle()
  ns.UI:Toggle()
end

-- The addon's front door: /lmtyas, the minimap button and the AddOn Compartment. It closes what is
-- open. Otherwise it opens the story in progress when that was what was closed, else the Library
-- with that story selected.
function ns.ToggleMain()
  local prompter, library = ns.UI, ns.LibraryUI
  if prompter:IsShown() or ns.Main.IsShown() then
    prompter:Hide()
    ns.Main.Hide()
    return
  end
  local story = ns.Player:State().storyId
  local going = library.Continues(story)
  if going and ns.Window.current == prompter.frame then return prompter:Show() end
  library:Open(going and story or nil)
end

function LMTYAS_OnAddonCompartmentClick(_, buttonName)
  if type(ns.CompartmentHook) == "function" and ns.CompartmentHook(buttonName) then
    return
  end
  ns.ToggleMain()
end

function LMTYAS_OnAddonCompartmentEnter(_, menuButtonFrame)
  GameTooltip:SetOwner(menuButtonFrame, "ANCHOR_LEFT")
  GameTooltip:SetText(ns.Copy.title)
  GameTooltip:AddLine(ns.Copy.tipCompartment, 1, 1, 1)
  GameTooltip:Show()
end

function LMTYAS_OnAddonCompartmentLeave()
  GameTooltip:Hide()
end
