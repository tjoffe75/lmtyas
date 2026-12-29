local _, ns = ...

-- Row hints and the end of a story (04.4 plan 01).
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, C, Lib = ns.Player, ns.UI, ns.Copy, ns.LibraryUI
local function st() return P:State() end
local function status() return UI.statusText:GetText() end
local function look() return table.concat({ status(), tostring(UI.statusColor), tostring(UI.statusFull) }, "/") end

ns.Story.Register({
  id = "t:clarity", schema = 1, rev = 1, title = "Clarity", start = "main",
  nodes = {
    main = {
      lines = { { kind = "note", text = "n0" }, { kind = "say", text = "m1" }, { kind = "note", text = "n1" },
        { kind = "emote", text = "m2" }, { kind = "note", text = "n2" } },
      choice = { prompt = "Which?", options = { { label = "A", target = "a" }, { label = "B", target = "b" } } },
    },
    a = { lines = { { kind = "say", text = "a1" }, { kind = "say", text = "a2" }, { kind = "note", text = "end" } } },
    b = { lines = { { kind = "say", text = "b1" } } },
  },
})

-- ===== Hints =====
UI:Show()
do
  P:Load("t:clarity")
  local calls = #WowStub.calls
  local seen = {}

  -- Point at row i, click it, and compare what was promised with what happened.
  local function try(setup, i)
    setup()
    local frames = WowStub.InitRows(UI.list)
    local before, pos, index, picks = look(), st().pos, st().index, #st().picks
    WowStub.Enter(frames[i])
    local hint = status()
    if look() == before then
      seen.none = true
      WowStub.Click(frames[i])
      T.ok(st().index == index and #st().picks == picks, "no hint, so no change: row " .. i)
      return
    end
    T.eq(UI.statusText._color.r, ns.Style.MUTED_COLOR.r, "hint is muted")
    WowStub.Leave(frames[i])
    T.eq(look(), before, "leaving restores the status: row " .. i)
    WowStub.Click(frames[i])
    local n = tonumber(hint:match("line (%d+)"))
    if n then
      seen.line = true
      T.eq(st().pos, n, "lands on the promised line: row " .. i)
      T.ok(st().choice == nil, "a line, not a choice: row " .. i)
    elseif hint == C.hintChoice then
      seen.choice = true
      T.ok(st().choice ~= nil and index ~= st().index, "lands on the choice: row " .. i)
    elseif hint == C.hintRepick then
      seen.repick = true
      T.ok(st().choice ~= nil and #st().picks == picks - 1, "choice open again: row " .. i)
    elseif hint == C.hintPick:format(1) or hint == C.hintPick:format(2) then
      seen.pick = true
      T.eq(st().picks[#st().picks], tonumber(hint:match("%d")), "picks the promised option: row " .. i)
    else
      T.ok(false, "unknown hint: " .. tostring(hint))
    end
    T.ok(pos ~= nil, "had a position")
  end

  local function fresh() P:Restart() P:Load("t:clarity") end
  local setups = {
    { fresh, 6 },
    { function() fresh() P:Skip() end, 6 },
    { function() fresh() P:Skip() P:Skip() end, 8 },             -- waiting choice with two options
    { function() fresh() P:Skip() P:Skip() P:Choose(1) end, 9 }, -- first line of a branch
    { function() fresh() P:Skip() P:Skip() P:Choose(1) P:Skip() end, 9 },
    { function() fresh() P:Skip() P:Skip() P:Choose(1) P:Skip() P:Skip() end, 9 }, -- finished
  }
  for _, s in ipairs(setups) do
    s[1]()
    T.eq(#UI.list._dp.elements, s[2], "row count of the case")
    for i = 1, s[2] do try(s[1], i) end
  end
  for _, k in ipairs({ "none", "line", "choice", "repick", "pick" }) do T.ok(seen[k], "case covered: " .. k) end
  T.eq(#WowStub.calls, calls, "pointing and clicking send nothing")

  -- the current line and the note that leads to it
  fresh()
  local frames = WowStub.InitRows(UI.list)
  T.eq(P:JumpTarget(2), nil, "current line: no target")
  T.eq(P:JumpTarget(1), nil, "note before the current line: no target")
  T.eq(P:JumpTarget(99), nil, "no such row")

  -- the exact words
  WowStub.Enter(frames[4])
  T.eq(status(), "Click to move to line 2. Nothing is sent.", "line hint")
  T.eq(UI.statusFull, nil, "no stale hover text")

  -- from row to row, then out: the first status comes back
  local ready = C.ready
  WowStub.Leave(frames[4])
  WowStub.Enter(frames[3])
  WowStub.Enter(frames[4]) -- entering before leaving
  WowStub.Leave(frames[3])
  T.eq(status(), "Click to move to line 2. Nothing is sent.", "a late leave of the old row changes nothing")
  WowStub.Leave(frames[4])
  T.eq(status(), ready, "status restored")
  T.eq(UI.statusFull, C.readyFull, "hover text restored")

  -- a new status wins and is not undone by leaving
  WowStub.Enter(frames[4])
  WowStub.Click(UI.sendButton)
  T.eq(status(), C.sent:format(1, "SAY"), "result replaces the hint")
  WowStub.Leave(frames[4])
  T.eq(status(), C.sent:format(1, "SAY"), "leaving keeps the result")

  -- a temporary status (refusal) is what comes back
  fresh()
  frames = WowStub.InitRows(UI.list)
  WowStub.Click(UI.prevButton)
  local refused = look()
  WowStub.Enter(frames[4])
  T.ok(look() ~= refused, "hint over a refusal")
  WowStub.Leave(frames[4])
  T.eq(look(), refused, "refusal restored, in its colour")

  -- the row is reused for something else while the pointer rests on it
  WowStub.Enter(frames[4])
  UI.view._init(frames[4], UI.list._dp.elements[1])
  T.eq(look(), refused, "a reused row drops its hint")
  UI.view._init(frames[4], UI.list._dp.elements[4])

  -- the row being edited
  fresh()
  P:JumpTo(4)
  UI:BeginEdit(4)
  P:JumpTo(2) -- leaves the edit
  frames = WowStub.InitRows(UI.list)
  UI.editingIndex = 4
  local plain = look()
  WowStub.Enter(frames[4])
  T.eq(look(), plain, "edited row: no hint")
  UI.editingIndex = nil

  -- in rehearsal
  P.StartRehearsal()
  frames = WowStub.InitRows(UI.list)
  WowStub.Enter(frames[4])
  T.eq(status(), C.hintMove:format(2), "hints in rehearsal")
  WowStub.Leave(frames[4])
  P.StopRehearsal()

  for _, k in ipairs({ "hintMove", "hintChoice", "hintPick", "hintRepick" }) do
    T.ok(#(C[k]:gsub("%%d", "99")) <= 44, k .. " is short enough for the status line")
  end
end

-- ===== The end of a story =====
do
  local _, id = ns.Own.Save("Short", "one\ntwo")
  WowStub.now = 100
  WowStub.bindings["LMTYAS_SEND_NEXT"] = "F"
  UI.sendButton:SetWidth(300)
  local function wait(s) WowStub.now = WowStub.now + s end
  local function button(label, text, enabled, ember, key)
    T.eq(UI.sendButton:GetText(), text, label .. ": label")
    T.eq(UI.sendButton:IsEnabled(), enabled, label .. ": enabled")
    T.eq(UI.sendButton.lmtyasEmber, ember, label .. ": ember")
    T.eq(UI.sendKeyText:IsShown(), key, label .. ": key text")
  end
  local function toEnd()
    Lib.frame:Hide()
    UI:Show()
    P:Load(id)
    WowStub.Click(UI.sendButton)
    WowStub.Echo("say", "one")
    WowStub.Click(UI.sendButton)
    T.eq(st().finished, true, "at the end")
  end

  toEnd()
  WowStub.Echo("say", "two")
  button("finished", "Choose next story", true, false, false)
  T.eq(status(), "Last line sent. The story is finished.", "end status")
  T.eq(UI.statusFull, C.finishedFull, "end status in full")
  T.eq(WowStub.OpenMenu(UI.menuButton)[2].enabled, true, "Restart in the menu")
  local calls = #WowStub.calls
  wait(0.3)
  WowStub.Click(UI.sendButton)
  T.eq(Lib.frame:IsShown(), false, "a fast second click opens nothing")
  wait(0.4)
  WowStub.Click(UI.sendButton)
  T.eq(Lib.frame:IsShown(), true, "a later click opens the Library")
  WowStub.Click(UI.sendButton)
  T.eq(Lib.frame:IsShown(), true, "and never closes it")
  T.eq(#WowStub.calls, calls, "none of it is sent")

  -- tooltip: what it does, and no key that would not work
  WowStub.Enter(UI.sendButton)
  local tip = table.concat(GameTooltip.lines, "\n")
  WowStub.Leave(UI.sendButton)
  T.ok(tip:find(C.nextStoryLabel, 1, true) and tip:find(C.tipNextStoryBody, 1, true), "end tooltip")
  T.eq(tip:find("Key: F", 1, true), nil, "no key line at the end")

  -- the key, window shown
  Lib.frame:Hide()
  WowStub.printed = {}
  UI:SetStatus("something else", "neutral")
  LMTYAS_SendNext()
  T.eq(status(), "The story is finished.", "key: status says so")
  T.eq(Lib.frame:IsShown(), false, "key: no Library")
  T.eq(#WowStub.printed, 0, "key: nothing in chat while shown")
  -- the key, window hidden
  UI:Hide()
  LMTYAS_SendNext()
  T.eq(WowStub.printed[1], "lmtyas: " .. C.finishedChat, "key: chat text while hidden")
  T.eq(Lib.frame:IsShown(), false, "key: still no Library")
  T.eq(#WowStub.calls, calls, "key: nothing sent")
  UI:Show()

  -- Back from the end works at once
  WowStub.Click(UI.prevButton)
  button("back", C.sendLabel, true, true, true)
  WowStub.Click(UI.sendButton)
  T.eq(#WowStub.calls, calls + 1, "Send right after Back")
  WowStub.Echo("say", "two")

  -- finished by Skip
  P:Load(id)
  P:JumpTo(2)
  WowStub.Click(UI.skipButton)
  T.eq(status(), "The story is finished.", "skipped ending does not claim a sent line")
  button("skipped", "Choose next story", true, false, false)

  -- the last line was dropped: the button turns back into Send under the pointer
  WowStub.RunTimers()
  toEnd()
  wait(3)
  calls = #WowStub.calls
  WowStub.RunTimers()
  T.eq(st().finished, false, "rolled back")
  button("rolled back", C.sendLabel, true, true, true)
  wait(0.3)
  WowStub.Click(UI.sendButton)
  T.eq(#WowStub.calls, calls, "a click meant for the Library is not spoken")
  T.eq(Lib.frame:IsShown(), false, "and opens nothing")
  -- a late echo turns it once more
  WowStub.Echo("say", "two")
  T.eq(st().finished, true, "late echo: finished again")
  wait(0.3)
  WowStub.Click(UI.sendButton)
  T.eq(Lib.frame:IsShown(), false, "guarded after a late echo too")
  -- rolled back, and then a deliberate click
  toEnd()
  WowStub.RunTimers()
  calls = #WowStub.calls
  wait(0.7)
  WowStub.Click(UI.sendButton)
  T.eq(#WowStub.calls, calls + 1, "a later click sends exactly one line")
  -- the key is never delayed
  WowStub.RunTimers()
  toEnd()
  WowStub.RunTimers()
  calls = #WowStub.calls
  LMTYAS_SendNext()
  T.eq(#WowStub.calls, calls + 1, "key right after a rollback")
  WowStub.Echo("say", "two")

  -- rehearsal
  P:Load(id)
  P.StartRehearsal()
  P:Next()
  P:Next()
  button("rehearsal done", C.rehearsalDoneLabel, false, false, false)
  LMTYAS_SendNext()
  T.eq(status(), C.rehearsalFinished, "key at the end of a rehearsal")
  P.StopRehearsal()
  button("live again", C.sendLabel, true, true, true)
  P:JumpTo(2)
  P:Skip()
  P.StartRehearsal()
  P.StopRehearsal()
  button("ended on a finished story", "Choose next story", true, false, false)

  -- no story
  UI:Refresh(nil)
  T.eq(UI.sendButton:IsEnabled(), false, "no story: Send disabled")
  T.eq(UI.sendButton.lmtyasEmber, true, "no story: look as before")

  -- the next story starts as usual
  P:Load(ns.DEFAULT_STORY_ID)
  button("next story", C.sendLabel, true, true, true)
  ns.Own.Delete(id)
  WowStub.bindings["LMTYAS_SEND_NEXT"] = nil
  WowStub.now = nil
end

return T.failures()
