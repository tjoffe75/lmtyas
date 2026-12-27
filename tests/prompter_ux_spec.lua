local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local UI, Copy, S = ns.UI, ns.Copy, ns.Style

local function hover(f)
  WowStub.Enter(f)
  local lines = {}
  for i, l in ipairs(GameTooltip.lines) do lines[i] = l end
  WowStub.Leave(f)
  return lines
end
local function has(lines, text)
  for _, l in ipairs(lines) do
    if tostring(l):find(text, 1, true) then return true end
  end
  return false
end

-- Style.Tooltip evaluates at hover time and registers once.
do
  local f = CreateFrame("Button")
  local v = "one"
  S.Tooltip(f, "T", function() return v end)
  S.Tooltip(f, "T2", "other")
  T.eq(#f._hooks.OnEnter, 1, "tooltip registered once")
  T.ok(has(hover(f), "one"), "first body")
  v = "two"
  T.ok(has(hover(f), "two"), "body re-evaluated on hover")
  local g = CreateFrame("Button")
  GameTooltip:SetOwner(UIParent)
  S.Tooltip(g, nil, nil)
  WowStub.Enter(g)
  T.eq(#GameTooltip.lines, 0, "nothing to show")
  local h = CreateFrame("Button")
  S.Tooltip(h, nil, "body only")
  T.ok(has(hover(h), "body only"), "nil title allowed")
end

-- Nav buttons carry words and say nothing is sent (04.3 D-14).
T.eq(UI.prevButton:GetText(), "Back", "back label")
T.eq(UI.skipButton:GetText(), "Skip", "skip label")
T.eq(UI.restartButton:GetText(), "Restart", "restart label")
for _, k in ipairs({ "finishedFull", "tipSkipFinished", "tipSendFinishedBody" }) do
  T.ok(Copy[k]:find("Press Restart to", 1, true) ~= nil, k .. " names the button as it reads")
end

-- Bottom row at MIN_W: fixed side buttons, Send stretched between Back and Skip.
do
  local function anchor(f, point)
    for i = 1, 8 do
      local pt, rel, rp, x, y = f:GetPoint(i)
      if not pt then return nil end
      if pt == point then return rel, rp, x, y end
    end
  end
  local function hangs(f, point, wantRel, wantPoint, wantX, label)
    local rel, rp, x, y = anchor(f, point)
    T.ok(rel == wantRel and rp == wantPoint and x == wantX and y == 0, label)
  end
  T.eq(UI.prevButton:GetWidth(), 48, "Back width")
  T.eq(UI.skipButton:GetWidth(), 48, "Skip width")
  T.eq(UI.restartButton:GetWidth(), 64, "Restart width")
  for _, b in ipairs({ UI.prevButton, UI.sendButton, UI.skipButton, UI.restartButton }) do
    T.eq(b:GetHeight(), 28, "bottom row height")
  end
  hangs(UI.sendButton, "LEFT", UI.prevButton, "RIGHT", 4, "Send starts after Back")
  hangs(UI.sendButton, "RIGHT", UI.skipButton, "LEFT", -4, "Send ends before Skip")
  hangs(UI.skipButton, "RIGHT", UI.restartButton, "LEFT", -4, "Skip ends before Restart")
  T.eq(rawget(UI.sendButton, "_w"), nil, "Send has no fixed width")
  T.eq(UI.MIN_W - 2 * UI.PAD - (48 + 48 + 64 + 3 * UI.BUTTON_GAP), 156, "Send width at MIN_W")
end
local prev = hover(UI.prevButton)
T.ok(has(prev, Copy.tipPrevTitle), "prev title")
T.ok(has(hover(UI.skipButton), Copy.tipSkipTitle), "skip title")
T.ok(has(hover(UI.skipButton), "Nothing is sent."), "skip body")
T.ok(has(hover(UI.restartButton), Copy.tipRestartBody), "restart body with story")
T.eq(UI.restartButton.lmtyasKind, "secondary", "restart secondary")

-- No story: Restart explains why.
do
  local real = ns.Player.State
  ns.Player.State = function() return { storyId = nil } end
  T.ok(has(hover(UI.restartButton), Copy.tipRestartNoStory), "restart no story")
  ns.Player.State = real
end

-- Send tooltip reads the live binding on every hover.
T.ok(has(hover(UI.sendButton), Copy.tipSendTitle), "send title")
T.ok(has(hover(UI.sendButton), Copy.noKey), "send noKey")
WowStub.bindings["LMTYAS_SEND_NEXT"] = "NUMPAD1"
T.ok(has(hover(UI.sendButton), Copy.keyFmt:format("NUMPAD1")), "send keyFmt after binding")
T.ok(not has(hover(UI.sendButton), Copy.noKey), "no noKey once bound")
WowStub.bindings["LMTYAS_SEND_NEXT"] = nil
do
  local real = ns.Player.State
  ns.Player.State = function() return { storyId = nil } end
  local l = hover(UI.sendButton)
  T.ok(has(l, Copy.tipSendNoStoryTitle) and has(l, Copy.noKey), "send no story shows key line")
  ns.Player.State = function() return { storyId = "x", finished = true, pos = 1, sendableTotal = 1, rows = {}, index = 1 } end
  l = hover(UI.sendButton)
  T.ok(has(l, Copy.tipSendFinishedTitle) and has(l, Copy.noKey), "send finished shows key line")
  ns.Player.State = function() return { storyId = "x", choice = { options = {} }, pos = 1, sendableTotal = 1, rows = {}, index = 1 } end
  l = hover(UI.sendButton)
  T.ok(has(l, Copy.tipSendChoiceTitle) and has(l, Copy.noKey), "send choice shows key line")
  T.ok(has(hover(UI.counterHit), Copy.tipCounterChoiceTitle), "counter choice tooltip")
  ns.Player.State = real
end
T.ok(has(hover(UI.counterHit), "Line "), "counter tooltip")

-- The key on Send: visible without hovering, live, and never at the label's expense (04.3 D-13).
do
  local P, B = ns.Player, WowStub.bindings
  local keyText, label = UI.sendKeyText, UI.sendButton:GetFontString()
  local function bind(key)
    B["LMTYAS_SEND_NEXT"] = key
    WowStub.Fire("UPDATE_BINDINGS")
  end
  local function resize(w)
    UI.sendButton:SetWidth(w)
    UI.sendButton._scripts.OnSizeChanged(UI.sendButton)
  end
  local function offset()
    local pt, rel, rp, x = label:GetPoint(1)
    T.ok(pt == "CENTER" and rel == UI.sendButton and rp == "CENTER" and label:GetPoint(2) == nil,
      "label has one CENTER anchor")
    return x
  end
  resize(300)
  P:Restart()
  bind(nil)
  T.eq(keyText:GetText(), "no key", "unbound")
  T.eq(keyText:IsShown(), true, "no key is shown")
  T.eq(keyText._color.r, S.MUTED_COLOR.r, "key text is muted")
  bind("F")
  T.eq(keyText:GetText(), "[F]", "binding shows at once")
  local _, rel, rp, x = keyText:GetPoint(1)
  T.ok(rel == label and rp == "RIGHT" and x == 6, "key follows the label")
  T.eq(offset(), -(6 + keyText:GetStringWidth()) / 2, "label and key centred as a pair")
  bind("CTRL-SHIFT-F")
  T.eq(keyText:GetText(), "[c-s-F]", "short form on the button")
  T.ok(has(hover(UI.sendButton), Copy.keyFmt:format("CTRL-SHIFT-F")), "full form in the tooltip")

  -- exactly fits, then one pixel short
  local need = label:GetStringWidth() + 6 + keyText:GetStringWidth() + 16
  resize(need)
  T.eq(keyText:IsShown(), true, "shown when it just fits")
  resize(need - 1)
  T.eq(keyText:IsShown(), false, "hidden when one pixel short")
  T.eq(offset(), 0, "label centred alone")
  T.eq(UI.sendButton:GetText(), Copy.sendLabel, "label keeps its full text")
  T.ok(has(hover(UI.sendButton), Copy.keyFmt:format("CTRL-SHIFT-F")), "tooltip still has the key")
  resize(300)
  T.eq(keyText:IsShown(), true, "back when there is room")
  bind(nil)
  T.eq(keyText:GetText(), "no key", "unbinding shows at once")

  -- a change made while the window was hidden
  UI:Hide()
  B["LMTYAS_SEND_NEXT"] = "G"
  UI:Show()
  T.eq(keyText:GetText(), "[G]", "current when shown again")

  -- finished
  P:JumpTo(99)
  P:Skip()
  T.eq(keyText:IsShown(), false, "finished: no key")
  T.eq(offset(), 0, "finished label centred")
  bind("H")
  T.eq(keyText:IsShown(), false, "a new binding does not bring it back while disabled")
  P:Restart()
  T.eq(keyText:IsShown(), true, "restart: key again")

  -- choice waiting, then picked
  local _, id = ns.Own.Save("Key Choice", "One\n? Which?\n-> A @a\n-> B @b\n\n@a\nTwo\n\n@b\nThree")
  P:Load(id)
  P:Skip()
  T.ok(P:State().choice ~= nil, "choice is waiting")
  T.eq(keyText:IsShown(), false, "choice: no key")
  P:Choose(1)
  T.eq(keyText:IsShown(), true, "picked: key again")

  -- no story
  UI:Refresh(nil)
  T.eq(keyText:IsShown(), false, "no story: no key")
  P:Load(ns.DEFAULT_STORY_ID)
  T.eq(keyText:IsShown(), true, "story loaded: key again")
  ns.Own.Delete(id)
  bind(nil)
  UI:Hide()
end

-- Keys button and /lmtyas keys.
local W = WowStub.settings
local function reset()
  W.opened, W.openedNames, WowStub.printed = {}, {}, {}
end
local function printedHas(text)
  for _, l in ipairs(WowStub.printed) do
    if l:find(text, 1, true) then return true end
  end
  return false
end
reset()
SlashCmdList["LMTYAS"]("keys")
T.eq(W.opened[1], Settings.KEYBINDINGS_CATEGORY_ID, "slash keys opens keybindings")
T.eq(W.openedNames[1], BINDING_HEADER_LMTYAS, "slash keys header")
T.ok(printedHas(Copy.keysExpandFmt:format(BINDING_HEADER_LMTYAS)), "expand hint")
reset()
WowStub.Click(UI.keysButton)
T.eq(W.opened[1], Settings.KEYBINDINGS_CATEGORY_ID, "button opens keybindings")
T.eq(W.openedNames[1], BINDING_HEADER_LMTYAS, "button header")
reset()
WowStub.state.inCombat = true
SlashCmdList["LMTYAS"]("keys")
WowStub.state.inCombat = false
T.eq(#W.opened, 0, "combat opens nothing")
T.ok(printedHas("lmtyas: " .. Copy.keysCombat), "combat refusal")
reset()
W.openError, W.panelError = true, true
SlashCmdList["LMTYAS"]("keys")
W.openError, W.panelError = nil, nil
T.ok(printedHas(Copy.keysFallbackFmt:format(BINDING_HEADER_LMTYAS)), "fallback line")
T.ok(UI.keysButton ~= nil and UI.titleText ~= nil, "header widgets exist")

-- Header layout (UAT 5): every button hangs off its own neighbour, title keeps >= 80 px at 360.
do
  local bg = ns.Sheet.button
  local _, r1 = bg:GetPoint(1)
  local _, r2 = UI.keysButton:GetPoint(1)
  local _, r3 = UI.libraryButton:GetPoint(1)
  T.ok(r1 ~= r2 and r2 ~= r3 and r1 ~= r3, "header buttons use distinct anchors")
  T.eq(r2, UI.libraryButton, "Keys anchors to Library")
  T.eq(UI.libraryButton:GetWidth(), UI.HEADER_LIBRARY_W, "Library header width")
  T.eq(UI.keysButton:GetWidth(), UI.HEADER_KEYS_W, "Keys header width")
  T.eq(UI.libraryButton:GetHeight(), 18, "Library height")
  T.eq(UI.keysButton:GetHeight(), 18, "Keys height")
  T.eq(bg:GetHeight(), 18, "Background height")
  T.eq(UI.TITLE_MIN_W, 80, "TITLE_MIN_W")
  T.eq(UI.MIN_W, 360, "MIN_W unchanged")
  local used = UI.COUNTER_MAX_W + 8 + UI.libraryButton:GetWidth() + 4 + UI.keysButton:GetWidth()
    + 4 + bg:GetWidth() + 8
  T.ok(UI.MIN_W - 2 * UI.PAD - used >= UI.TITLE_MIN_W, "title keeps TITLE_MIN_W at MIN_W")
  local titleRight
  for i = 1, 8 do
    local pt, rel, rp, x = UI.titleText:GetPoint(i)
    if not pt then break end
    if pt == "RIGHT" then titleRight = { rel, rp, x } end
  end
  T.ok(titleRight ~= nil and titleRight[1] == bg and titleRight[2] == "LEFT" and titleRight[3] == -8,
    "title RIGHT anchors to Background LEFT -8")
  T.eq(UI.keysButton._normalFont, _G.LMTYASHeaderSecondaryFont, "Keys uses muted small font")
  T.eq(UI.libraryButton._normalFont, _G.GameFontNormalSmall, "Library uses small font")
  T.eq(bg._normalFont, _G.GameFontNormalSmall, "Background uses small font")
  T.eq(bg._highlightFont, _G.GameFontHighlightSmall, "small hover font")
  T.eq(bg._disabledFont, _G.GameFontDisableSmall, "small disabled font")
end

-- Strata: prompter above action bars; dialogs opened from it stay above it.
do
  local order = { MEDIUM = 3, HIGH = 4, DIALOG = 5 }
  T.eq(UI.frame:GetFrameStrata(), "HIGH", "prompter strata HIGH")
  T.ok(UI.frame:IsToplevel(), "prompter toplevel")
  T.eq(ns.LibraryUI.frame:GetFrameStrata(), "DIALOG", "Library stays DIALOG")
  T.eq(ns.Import.frame:GetFrameStrata(), "DIALOG", "Import stays DIALOG")
  T.ok(order[ns.LibraryUI.frame:GetFrameStrata()] > order[UI.frame:GetFrameStrata()], "Library above prompter")
  T.ok(rawget(ns.Sheet.frame, "_strata") == nil, "docked sheet sets no strata of its own")
end

-- Status copy: every short message fits one line (D-18).
do
  local shorts = { Copy.ready, Copy.sent, Copy.finished, Copy.restarted, Copy.skipped, Copy.jumped,
    Copy.editDiscarded, Copy.editKept, Copy.editTooLong, Copy.unconfirmed, Copy.late }
  for _, v in pairs(Copy.errors) do shorts[#shorts + 1] = v end
  for i, v in ipairs(shorts) do
    local text = v:gsub("%%d", "999"):gsub("%%s", "SAY")
    T.ok(#text <= 52, "status short copy " .. i .. " <= 52 chars: " .. text)
  end
  T.ok(Copy.errorsFull.blocked ~= nil and Copy.errorsFull.error ~= nil, "full error copy exists")
end

-- Status hover shows the full explanation only when one exists.
do
  UI:SetStatus(Copy.errors.blocked, "error", Copy.errorsFull.blocked)
  T.ok(has(hover(UI.statusHit), Copy.errorsFull.blocked), "status hover full text")
  UI:SetStatus(Copy.restarted, "neutral")
  GameTooltip:SetOwner(UIParent)
  WowStub.Enter(UI.statusHit)
  T.eq(#GameTooltip.lines, 0, "no hover without full text")
  WowStub.Leave(UI.statusHit)
end

-- Tagged rows are taller than untagged ones by FLAG_H.
do
  local P = ns.Player
  local i = P:State().index + 2
  local before = WowStub.Extent(UI.list, i)
  local real = P.RowStatus
  P.RowStatus = function(n) if n == i then return "failed" end end
  local after = WowStub.Extent(UI.list, i)
  P.RowStatus = real
  T.eq(after - before, UI.FLAG_H, "tagged row gains FLAG_H")
end

return T.failures()
