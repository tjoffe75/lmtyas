local _, ns = ...
local Copy = ns.Copy
local UI = ns.UI

-- Puts the state of the Player into the prompter, and the prompter's buttons to the Player.

-- What the button offers when the story is finished: the next one in Tonight, or the Library.
function UI:EndLabel()
  local story = self.nextId and ns.Library[self.nextId]
  return story and Copy.nextTonightFmt:format(ns.Story.Sanitize(story.title)) or Copy.nextStoryLabel
end

-- A yell is heard far away, so the button says it before it is pressed.
function UI:SendLabel(state)
  return state.line and state.line.kind == "yell" and Copy.yellLabel or Copy.sendLabel
end

-- Causes by which the teller has chosen a line.
local CHOSEN = { load = true, resume = true, restart = true, jump = true, prev = true }

-- Remembers when the Send button changed what it does without the teller asking for it.
function UI:NoteSwap(offersNext, cause)
  if offersNext ~= self.offersNext then
    self.offersNext = offersNext
    -- An echo can turn the button back into Send on its own; every other way back is the teller's.
    local surprise = offersNext or cause == "failed" or cause == "unconfirmed"
    self.swappedAt = surprise and GetTime() or nil
  elseif CHOSEN[cause] then
    self.swappedAt = nil
  end
end

-- Everything that tells live from rehearsal, set from the state on every refresh so that no path can
-- leave it wrong. Returns true when the list was moved.
-- offersNext: the live story is finished and the Send button leads to the next one.
function UI:ShowMode(rehearsing, offersNext, cause)
  self:NoteSwap(offersNext, cause)
  local c = rehearsing and ns.Style.C.edge or ns.Style.C.ember
  self.progressFill:SetColorTexture(c[1], c[2], c[3], 1)
  self.sendButton.lmtyasSetEmber(not rehearsing and not offersNext)
  self.nextId = offersNext and ns.Lists.NextTonight(ns.Player:State().storyId) or nil
  if self.rehearsalBanner:IsShown() == rehearsing then return false end
  self:SetBanner(rehearsing)
  return true
end

function UI:ShowNoStory()
  self.titleText:SetText(Copy.noStoryTitle)
  self.emotesButton:Hide()
  self.counterText:SetText("")
  self.progressPart = 0
  self:DrawProgress()
  self.sendButton:SetEnabled(false)
  self.prevButton:SetEnabled(false)
  self.skipButton:SetEnabled(false)
  self:ShowMode(false, false)
  self:UpdateSendKey()
  self:SetStatus(Copy.errors.no_story, "error", Copy.noStoryBody)
end

function UI:ShowButtons(state)
  self.emotesButton:SetText(ns.Player:SendsEmotes() and Copy.emotesOn or Copy.emotesOff)
  ns.Style.FitButton(self.emotesButton, 0, self.EMOTES_PAD)
  self.emotesButton:Show()
  local rehearsing = state.rehearsing
  local label, enabled
  if state.choice then
    label, enabled = Copy.pickLabel, false
  elseif state.finished then
    label, enabled = rehearsing and Copy.rehearsalDoneLabel or self:EndLabel(), not rehearsing
  else
    label, enabled = rehearsing and Copy.rehearseLineLabel or self:SendLabel(state), true
  end
  self.sendButton:SetText(label)
  self.sendButton:SetEnabled(enabled)
  self:UpdateSendKey()
  self.prevButton:SetEnabled(ns.Player:PrevSendable(state.index) ~= nil)
  self.skipButton:SetEnabled(not state.finished)
end

-- Renders the prompter from Player state. The status line changes only when a cause is given.
function UI:Refresh(state, result, cause)
  if not state or not state.storyId then return self:ShowNoStory() end
  local moved = self:ShowMode(state.rehearsing == true, state.finished and not state.rehearsing, cause)
  self.titleText:SetText(state.title)
  self.counterText:SetText(state.pos .. " / " .. state.sendableTotal .. (state.choice and "+" or ""))
  self.progressPart = state.finished and 1 or math.max(0, state.pos - 1) / math.max(1, state.sendableTotal)
  self:DrawProgress()
  self:ShowRows(state, cause)
  self:ShowButtons(state)
  self:ShowCause(state, result, cause)
  -- Relayout also scrolls; it is needed when the banner changed the list's height.
  if moved then self:Relayout() else self:ScrollToCurrent(state) end
end

ns.Events:On("CURSOR_CHANGED", function(state, result, cause)
  local i = UI.editingIndex
  local discarded = false
  if i then
    local row = state.rows and state.rows[i]
    -- Late/lateclear is background echo bookkeeping, not the teller's action: keep the edit.
    local keep = (cause == "late" or cause == "lateclear") and row and UI.IsEditable(i, row)
    if not keep then
      -- Never commit here: after a send the line is already out, so an override would
      -- falsely mark it edited. Discard, but say so when typed text is thrown away.
      discarded = (UI.editBox:GetText() or "") ~= (UI.editSeed or "")
      UI:EndEdit()
    end
  end
  UI:Refresh(state, result, cause)
  if discarded and state.storyId then UI:SetStatus(Copy.editDiscarded, "warning", Copy.editDiscardedFull) end
end)

ns.Events:On("SEND_FAILED", function(state, result)
  UI:Refresh(state, result, "failed")
  local copy = Copy.errors[result.reason] or Copy.errors.error
  local full = Copy.errorsFull[result.reason] or Copy.errorsFull.error
  UI:SetBaseStatus(copy, "error", full)
  -- An async failure (echo timeout) has no press to report it; tell the teller in chat too.
  if result.async and not UI:IsShown() then ns.Print(full) end
end)

ns.Events:On("SEND_UNCONFIRMED", function(state, p)
  UI:Refresh(state, nil, "unconfirmed")
  local pos = 0
  for i = 1, math.min(p.idx, #state.rows) do
    if ns.Story.IsSendable(state.rows[i].kind) then pos = pos + 1 end
  end
  local copy = Copy.unconfirmed:format(pos)
  local full = Copy.unconfirmedFull:format(pos)
  UI:SetBaseStatus(copy, "warning", full)
  if not UI:IsShown() then ns.Print(full) end
end)

-- Tonight, or a title in it, changed while the button offers the next story.
local function updateNext()
  if not UI.offersNext then return end
  UI.nextId = ns.Lists.NextTonight(ns.Player:State().storyId)
  UI.sendButton:SetText(UI:EndLabel())
  UI:UpdateSendKey()
end
ns.Events:On("LISTS_CHANGED", updateNext)
ns.Events:On("LIBRARY_CHANGED", updateNext)

-- The button has two meanings: speak in public, or go to the next story. A click right after it
-- changed was meant for the other one, so it is ignored. The key only ever sends.
UI.SWAP_GUARD = 0.6
UI.sendButton:SetScript("OnClick", function()
  if UI.swappedAt and GetTime() - UI.swappedAt < UI.SWAP_GUARD then return end
  if not UI.offersNext then
    LMTYAS_SendNext()
  elseif UI.nextId then
    ns.LibraryUI:Tell(UI.nextId)
    UI.swappedAt = GetTime() -- the button is Send now: a double click must not speak the first line
  else
    ns.LibraryUI:Open()
  end
end)
UI.emotesButton:SetScript("OnClick", function() ns.Player:SetEmotes(not ns.Player:SendsEmotes()) end)
UI.prevButton:SetScript("OnClick", function() LMTYAS_Prev() end)
UI.skipButton:SetScript("OnClick", function() LMTYAS_Skip() end)
-- Send is stretched with the window, and a binding can change while the prompter is open.
UI.sendButton:SetScript("OnSizeChanged", function() UI:UpdateSendKey() end)
ns.RegisterEvent("UPDATE_BINDINGS", function() UI:UpdateSendKey() end)
-- OnShow refreshes the key too, through Refresh.
-- A hook, because SetScript would remove the one from Style.Window.
UI.frame:HookScript("OnShow", function()
  UI:Refresh(ns.Player:State(), nil, nil)
  UI:Relayout()
end)
-- In a window of another width the lines wrap in other places, also while it is being dragged.
UI.frame:HookScript("OnSizeChanged", function()
  if UI:IsShown() then UI:Relayout() end
end)

-- Initial empty state (a story replaces this once one is loaded).
UI:Refresh(nil)
UI:Hide()
