local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local lines = ns.Story.LinearLines(ns.Library["b:starter"])
local N = #lines

-- Entry point: window hidden, full walk, at most one chat call per press
ns.UI:Hide()
WowStub.printed = {}
for i, line in ipairs(lines) do
  local before = #WowStub.calls
  local r = LMTYAS_SendNext()
  T.ok(r.ok, "hidden press ok " .. i)
  T.ok(#WowStub.calls - before <= 1, "at most one call per press " .. i)
  T.eq(WowStub.printed[#WowStub.printed - (ns.Player:State().finished and 1 or 0)],
    ("lmtyas: sent line %d/%d."):format(i, N), "hidden print " .. i)
  if line.kind == "note" then T.eq(#WowStub.calls - before, 0, "note sends nothing " .. i) end
end
WowStub.printed = {}
LMTYAS_SendNext()
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.finished, "hidden finished print")
ns.Player:Restart()

-- Shown window: no print
ns.UI:Show()
WowStub.printed = {}
LMTYAS_SendNext()
T.eq(#WowStub.printed, 0, "no print while shown")
ns.UI:Hide()
ns.Player:Restart()

-- Failure copy while hidden (stand on a say line; notes never hit lockdown)
for i, l in ipairs(lines) do
  if l.kind == "say" then
    for _ = 1, i - 1 do ns.Player:Next() end
    break
  end
end
WowStub.printed = {}
WowStub.state.lockdown = true
LMTYAS_SendNext()
WowStub.state.lockdown = false
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.errors.lockdown, "hidden lockdown print")

-- Target warning (optional, off per probe report)
ns.Sender.ANIM_TARGET_WARNING = true
WowStub.state.targetExists = true
ns.Player:Restart()
for i, l in ipairs(lines) do
  if l.kind == "anim" then
    for _ = 1, i - 1 do ns.Player:Next() end
    break
  end
end
WowStub.printed = {}
WowStub.calls = {}
LMTYAS_SendNext()
T.eq(WowStub.printed[2], "lmtyas: " .. ns.Copy.targetWarning, "hidden target warning")
T.eq(#WowStub.calls, 1, "emote still sent with target warning")
ns.Sender.ANIM_TARGET_WARNING = false
WowStub.state.targetExists = false

-- Bindings.xml: parsed text checks
local f = io.open("Bindings.xml", "rb")
if f then
  local x = f:read("*a"); f:close()
  T.ok(x:find('name="LMTYAS_SEND_NEXT"', 1, true) ~= nil, "binding present")
  T.ok(x:find("default=", 1, true) == nil, "no default key")
  T.ok(x:find("runOnUp", 1, true) == nil, "no runOnUp")
end

-- ===== Prompter rendering =====
local UI = ns.UI
local C = ns.Copy
local function seek(i)
  ns.Player:Restart()
  for _ = 1, i - 1 do ns.Player:Next() end
  WowStub.calls = {}
end
local function firstIndex(kind)
  for i, l in ipairs(lines) do if l.kind == kind then return i end end
end

ns.UI:Show()
ns.Player:Restart()
-- Fresh load render
ns.Player:Load(ns.DEFAULT_STORY_ID)
T.eq(UI.titleText:GetText(), ns.Library["b:starter"].title, "title")
T.eq(UI.counterText:GetText(), "1 / " .. N, "counter 1")
T.eq(UI.statusText:GetText(), "Ready. Press the button or your keybind to send line 1.", "ready status")
T.eq(UI.lineText:GetText(), ns.Story.DisplayText(lines[1], "Tjoff"), "line 1 text")
T.eq(UI.badgeText:GetText(), ns.Story.BadgeFor(lines[1].kind), "line 1 badge")

-- Emote / anim / note display
local ie = firstIndex("emote")
seek(ie)
T.eq(UI.lineText:GetText(), "Tjoff " .. lines[ie].text, "emote shows name (D-03)")
T.eq(UI.badgeText:GetText(), "EMOTE", "emote badge")
local ia = firstIndex("anim")
seek(ia)
T.eq(UI.lineText:GetText(), ns.Story.ANIM_NAMES[lines[ia].token], "anim friendly name (D-08)")
T.eq(UI.badgeText:GetText(), "ANIM", "anim badge")
local inn = firstIndex("note")
seek(inn)
T.eq(UI.badgeText:GetText(), "NOTE", "note badge")
T.eq(UI.sendButton:GetText(), "Continue (note)", "note button label")

-- Click on a say line
local isay = firstIndex("say")
seek(isay)
T.eq(UI.sendButton:GetText(), "Send next line", "send label")
WowStub.Click("LMTYASSendButton")
T.eq(#WowStub.calls, 1, "click sends one call")
T.eq(WowStub.calls[1].args[2], "SAY", "click SAY")
T.eq(UI.counterText:GetText(), (isay + 1) .. " / " .. N, "counter advanced")
if not lines[isay + 1] or lines[isay + 1].kind ~= "note" then
  T.eq(UI.statusText:GetText(), C.sent:format(isay, "SAY"), "sent status")
end

-- Next row
seek(1)
T.eq(UI.nextText:GetText(), "Next: " .. ns.Story.DisplayText(lines[2], "Tjoff"), "next row")
seek(N)
T.eq(UI.nextText:GetText(), "Next: end of story", "next row end")

-- Lockdown on a say line: red, counter unchanged
seek(isay)
WowStub.state.lockdown = true
WowStub.Click("LMTYASSendButton")
WowStub.state.lockdown = false
T.eq(UI.statusText:GetText(), C.errors.lockdown, "lockdown status")
T.eq(UI.statusColor, "error", "lockdown red")
T.eq(UI.counterText:GetText(), isay .. " / " .. N, "counter unchanged on lockdown")

-- Note status
seek(inn)
WowStub.Click("LMTYASSendButton")
if inn < N then
  T.eq(UI.statusText:GetText(), C.note, "note status")
  T.eq(#WowStub.calls, 0, "note click sends nothing")
end

-- End state and restart
seek(N)
WowStub.Click("LMTYASSendButton")
T.eq(UI.sendButton:GetText(), "Story finished", "finished label")
T.eq(UI.sendButton:IsEnabled(), false, "finished disabled")
T.eq(UI.statusText:GetText(), C.finished, "finished status")
T.eq(UI.statusColor, "finished", "finished grey")
WowStub.calls = {}
WowStub.Click(UI.restartButton)
T.eq(UI.counterText:GetText(), "1 / " .. N, "restart counter")
T.eq(UI.statusText:GetText(), "Story restarted at line 1.", "restart status")
T.eq(UI.sendButton:GetText(), lines[1].kind == "note" and "Continue (note)" or "Send next line", "restart label")
T.eq(UI.sendButton:IsEnabled(), true, "restart enabled")
T.eq(#WowStub.calls, 0, "restart sends nothing")

-- D-06 warning (off per probe report; code stays)
T.eq(ns.Sender.ANIM_TARGET_WARNING, false, "warning off per probe report")
ns.Sender.ANIM_TARGET_WARNING = true
seek(ia)
WowStub.state.targetExists = true
WowStub.Fire("PLAYER_TARGET_CHANGED")
T.eq(UI.statusText:GetText(), C.targetWarning, "target warning shown")
T.eq(UI.statusColor, "error", "target warning red")
T.eq(UI.sendButton:IsEnabled(), true, "warning never disables")
WowStub.state.targetExists = false
WowStub.Fire("PLAYER_TARGET_CHANGED")
T.ok(UI.statusText:GetText() ~= C.targetWarning, "warning cleared")
ns.Sender.ANIM_TARGET_WARNING = false

-- No "|" in anything displayed
for i = 1, N do
  seek(i)
  for _, fs in ipairs({ UI.titleText, UI.counterText, UI.badgeText, UI.lineText, UI.nextText, UI.statusText }) do
    T.ok(not tostring(fs:GetText()):find("|", 1, true), "no pipe " .. i)
  end
end

return T.failures()
