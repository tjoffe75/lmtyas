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

-- Nav buttons keep glyphs and say nothing is sent.
T.eq(UI.prevButton:GetText(), "<", "prev glyph")
T.eq(UI.skipButton:GetText(), ">", "skip glyph")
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
