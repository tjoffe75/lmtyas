-- Dev-only probe harness (D-17). Never packaged in release builds.
-- Every case runs only from a user action (click, key press, typed slash, Enter).
local _, ns = ...

local Probe = {}
ns.Probe = Probe

Probe.tag = "none"
Probe.windowOpen = false

local WINDOW_SECONDS = 3
local ECHO_VERDICT_SECONDS = 2
local MAX_COLD_READS = 10
local SNIPPET_BYTES = 120

---------------------------------------------------------------------------
-- Case catalog
---------------------------------------------------------------------------

local function say() return { api = "SAY" } end
local function emote() return { api = "EMOTE" } end
local function anim(target) return { api = "ANIM", token = "TALK", target = target } end
local function later(a, delay) a.delay = delay; return a end

Probe.CASES = {
  { id = "Q1", label = "Q1 say", actions = { say() } },
  { id = "Q2", label = "Q2 emote", actions = { emote() } },
  { id = "Q3a", label = "Q3a none", actions = { anim("none") } },
  { id = "Q3b", label = "Q3b notgt", actions = { anim() } },
  { id = "Q4-say", label = "Q4 say", actions = { later(say(), 0) } },
  { id = "Q4-emote", label = "Q4 emote", actions = { later(emote(), 0) } },
  { id = "Q4-anim", label = "Q4 anim", actions = { later(anim("none"), 0) } },
  { id = "Q4-late", label = "Q4 late", actions = { later(say(), 0.5) } },
  { id = "Q5", label = "Q5 anim late", actions = { later(anim("none"), 0.5) } },
  { id = "Q6a", label = "Q6a say+say", actions = { say(), say() } },
  { id = "Q6b", label = "Q6b say+em", actions = { say(), emote() } },
  { id = "Q6c", label = "Q6c say+anim", actions = { say(), anim("none") } },
  { id = "Q6d", label = "Q6d anim+say", actions = { anim("none"), say() } },
  { id = "Q6e", label = "Q6e em+em", actions = { emote(), emote() } },
  { id = "Q7-say", label = "Q7 say", actions = { say() } },
  { id = "Q7-emote", label = "Q7 emote", actions = { emote() } },
  { id = "Q7-anim", label = "Q7 anim", actions = { anim("none") } },
  { id = "Q9-mark", label = "Q9 mark", actions = {}, mark = true },
}

Probe.KEYS = { A = "Q7-say", B = "Q7-emote", C = "Q7-anim" }
Probe.KINDS = { say = "Q7-say", emote = "Q7-emote", anim = "Q7-anim" }

local caseById = {}
for _, c in ipairs(Probe.CASES) do caseById[c.id:lower()] = c end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function clean(s)
  return (tostring(s):gsub("|", "/"))
end

-- Safe snippet of possibly secret / odd chat payloads.
local function snippet(v)
  local ok, out = pcall(function()
    if issecretvalue and issecretvalue(v) then return "<secret>" end
    return (tostring(v):sub(1, SNIPPET_BYTES):gsub("|", "/"))
  end)
  if ok then return out end
  return "<unreadable>"
end

local function safe(fn, ...)
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local function ensure()
  local db = ns.DB and ns.DB.db
  if type(db) ~= "table" then return nil end
  if type(db.probe) ~= "table" then db.probe = {} end
  if type(db.probe.log) ~= "table" then db.probe.log = {} end
  if type(db.probe.cold) ~= "table" then db.probe.cold = {} end
  if type(db.probe.cold.reads) ~= "table" then db.probe.cold.reads = {} end
  return db.probe
end

local function addRead(cold, entry)
  tinsert(cold.reads, entry)
  while #cold.reads > MAX_COLD_READS do table.remove(cold.reads, 1) end
end

local function snapshot()
  local build, iface
  if GetBuildInfo then
    build = select(2, GetBuildInfo())
    iface = select(4, GetBuildInfo())
  end
  return {
    build = build,
    interface = iface,
    inInstance = safe(IsInInstance) and true or false,
    inCombat = safe(InCombatLockdown) and true or false,
    lockdown = (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
      and safe(C_ChatInfo.InChatMessagingLockdown)) and true or false,
    targetExists = safe(UnitExists, "target") and true or false,
    inGroup = safe(IsInGroup) and true or false,
    indoors = IsIndoors and (safe(IsIndoors) and true or false) or nil,
    zone = safe(GetZoneText),
    subzone = GetSubZoneText and safe(GetSubZoneText) or nil,
    t = GetTime and GetTime() or 0,
  }
end

---------------------------------------------------------------------------
-- Results (printed and mirrored to the panel when it exists)
---------------------------------------------------------------------------

Probe.results = {}

function Probe:AddResult(line)
  print(line)
  tinsert(self.results, line)
  while #self.results > 6 do table.remove(self.results, 1) end
  if self.RefreshPanel then self:RefreshPanel() end
end

---------------------------------------------------------------------------
-- Running a case
---------------------------------------------------------------------------

local current -- open record while a window is open

local CHAT_EVENTS = {
  CHAT_MSG_SAY = true, CHAT_MSG_EMOTE = true, CHAT_MSG_TEXT_EMOTE = true,
}

local function execAction(a, id, index, count)
  local entry = { api = a.api }
  local ok, ret, err
  if a.api == "ANIM" then
    entry.args = a.token .. (a.target and (":" .. a.target) or "")
    if a.target then
      ok, ret = pcall(C_ChatInfo.PerformEmote, a.token, a.target)
    else
      ok, ret = pcall(C_ChatInfo.PerformEmote, a.token)
    end
  else
    local text
    if a.api == "SAY" then
      text = "lmtyas probe " .. id
    else
      text = "tests the lmtyas probe " .. id .. "."
    end
    if count > 1 then text = text:gsub("%.?$", " " .. index .. "%0", 1) end
    entry.args = a.api .. ":" .. text
    ok, ret = pcall(C_ChatInfo.SendChatMessage, text, a.api)
  end
  if not ok then err = ret; ret = nil end
  entry.pcallOk = ok and true or false
  entry.ret = ret ~= nil and tostring(ret) or nil
  entry.err = err ~= nil and snippet(err) or nil
  return entry
end

local function finalize(rec)
  if current ~= rec then return end
  current = nil
  Probe.windowOpen = false
  local p = ensure()
  if p then tinsert(p.log, rec) end
  local verdict
  for _, e in ipairs(rec.echoes) do
    if e.own and CHAT_EVENTS[e.event] and type(e.dt) == "number" and e.dt <= ECHO_VERDICT_SECONDS then
      verdict = ("%s: echo seen (%.2f s)"):format(rec.case, e.dt)
      break
    end
  end
  Probe:AddResult(verdict or (rec.case .. ": no echo within 2 s"))
end

function Probe:Run(caseId, path)
  local case = caseById[tostring(caseId):lower()]
  if not case then
    print("lmtyas probe: unknown case " .. clean(caseId))
    return
  end
  if self.windowOpen then
    print("lmtyas probe: wait for the current case to finish.")
    return
  end
  local p = ensure()
  if not p then
    print("lmtyas probe: saved data not ready yet.")
    return
  end

  local rec = {
    case = case.id, path = path or "?", tag = self.tag,
    conds = snapshot(), actions = {}, echoes = {},
  }
  rec.pressTime = rec.conds.t

  if case.mark then
    p.cold.marker = "m" .. time()
    rec.actions[1] = { api = "MARK", args = p.cold.marker, pcallOk = true }
    rec.pressTime = nil
    tinsert(p.log, rec)
    self:AddResult(case.id .. ": marker " .. p.cold.marker .. " written")
    return
  end

  current = rec
  self.windowOpen = true
  local count = #case.actions
  -- Immediate actions run synchronously inside this call (hardware-event context).
  for i, a in ipairs(case.actions) do
    if not a.delay then
      tinsert(rec.actions, execAction(a, case.id, i, count))
    end
  end
  -- Deliberate negative cases (Q4, Q5): sent from a timer, expected to be blocked.
  for i, a in ipairs(case.actions) do
    if a.delay then
      C_Timer.After(a.delay, function()
        local e = execAction(a, case.id, i, count)
        e.delayed = a.delay
        tinsert(rec.actions, e)
      end)
    end
  end
  -- Log-only observation window.
  C_Timer.After(WINDOW_SECONDS, function() finalize(rec) end)
end

---------------------------------------------------------------------------
-- Observers (record only while a window is open)
---------------------------------------------------------------------------

local OBSERVED = {
  "CHAT_MSG_SAY", "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_SYSTEM",
  "UI_ERROR_MESSAGE", "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED",
  "ADDON_RESTRICTION_STATE_CHANGED",
}

local function observe(event, ...)
  local rec = current
  if not rec then return end
  local e = { event = event, dt = (GetTime and GetTime() or 0) - (rec.pressTime or 0) }
  if event:sub(1, 9) == "CHAT_MSG_" then
    local text, sender = ...
    local guid = select(12, ...)
    e.text = snippet(text)
    -- Arg positions are [ASSUMED A2]; record both comparisons.
    local okG, ownGuid = pcall(function() return guid == UnitGUID("player") end)
    local okN, ownName = pcall(function()
      local name = UnitName("player")
      return name ~= nil and sender ~= nil and tostring(sender):sub(1, #name) == name
    end)
    e.ownGuid = okG and ownGuid or false
    e.ownName = okN and ownName or false
    e.own = (e.ownGuid or e.ownName) and true or false
  else
    local a, b = ...
    e.text = snippet(a) .. (b ~= nil and (":" .. snippet(b)) or "")
  end
  tinsert(rec.echoes, e)
end

for _, ev in ipairs(OBSERVED) do
  ns.RegisterEvent(ev, observe)
end

---------------------------------------------------------------------------
-- Cold start (Q9)
---------------------------------------------------------------------------

local firstRead

-- Fires before ns.DB:Init(), while LMTYAS_DB is exactly what the client restored.
ns.Events:On("ADDON_LOADED_PRE", function()
  local fr = { present = false }
  if type(LMTYAS_DB) == "table" then
    fr.present = true
    if type(LMTYAS_DB.schema) == "number" then fr.schema = LMTYAS_DB.schema end
    local probe = LMTYAS_DB.probe
    if type(probe) == "table" and type(probe.cold) == "table" then
      if type(probe.cold.count) == "number" then fr.count = probe.cold.count end
      if type(probe.cold.marker) == "string" then fr.marker = probe.cold.marker end
    end
  end
  firstRead = fr
end)

ns.Events:On("DB_READY", function()
  local p = ensure()
  if not p then return end
  local cold = p.cold
  addRead(cold, { at = "ADDON_LOADED", firstRead = firstRead or { present = false } })
  -- Increment only after the raw read was captured.
  cold.count = (type(cold.count) == "number" and cold.count or 0) + 1
  cold.lastLoad = time()
end)

ns.RegisterEvent("PLAYER_ENTERING_WORLD", function()
  C_Timer.After(2, function()
    local p = ensure()
    if not p then return end
    addRead(p.cold, { at = "PEW+2s", count = p.cold.count, marker = p.cold.marker })
  end)
end)

---------------------------------------------------------------------------
-- Tag, clear, dump
---------------------------------------------------------------------------

function Probe:SetTag(label)
  label = tostring(label or ""):gsub("[^%w%-_]", ""):sub(1, 32)
  if label == "" then label = "none" end
  self.tag = label
end

function Probe.Clear()
  local p = ensure()
  if p then p.log = {} end
end

local CONDS_ORDER = {
  "build", "interface", "inInstance", "inCombat", "lockdown", "targetExists",
  "inGroup", "indoors", "zone", "subzone", "t",
}

function Probe.DumpText()
  local p = ensure() or { log = {}, cold = { reads = {} } }
  local build, iface
  if GetBuildInfo then
    build = select(2, GetBuildInfo())
    iface = select(4, GetBuildInfo())
  end
  local lines = {
    ("lmtyas-probe v1 interface=%s build=%s date=%s player-records=%d"):format(
      tostring(iface), tostring(build), date("%Y-%m-%d %H:%M"), #p.log),
  }
  lines[#lines + 1] = ("cold: count=%s lastLoad=%s marker=%s"):format(
    tostring(p.cold.count), tostring(p.cold.lastLoad), tostring(p.cold.marker))
  for _, r in ipairs(p.cold.reads) do
    if r.firstRead then
      lines[#lines + 1] = ("cold: at=%s present=%s count=%s marker=%s schema=%s"):format(
        r.at, tostring(r.firstRead.present), tostring(r.firstRead.count),
        tostring(r.firstRead.marker), tostring(r.firstRead.schema))
    else
      lines[#lines + 1] = ("cold: at=%s count=%s marker=%s"):format(
        r.at, tostring(r.count), tostring(r.marker))
    end
  end
  for i, r in ipairs(p.log) do
    local conds = {}
    for _, k in ipairs(CONDS_ORDER) do
      if r.conds and r.conds[k] ~= nil then conds[#conds + 1] = k .. "=" .. tostring(r.conds[k]) end
    end
    local acts = {}
    for _, a in ipairs(r.actions or {}) do
      acts[#acts + 1] = ("%s:%s/%s/%s%s"):format(
        a.api, tostring(a.pcallOk), tostring(a.ret), tostring(a.err),
        a.delayed and ("@+" .. a.delayed) or "")
    end
    local echoes = {}
    for _, e in ipairs(r.echoes or {}) do
      echoes[#echoes + 1] = ("%s@%.2f:%s:%s"):format(
        e.event, tonumber(e.dt) or 0, tostring(e.own), tostring(e.text))
    end
    lines[#lines + 1] = ("#%d case=%s path=%s tag=%s conds=%s actions=%s echoes=%s"):format(
      i, tostring(r.case), tostring(r.path), tostring(r.tag),
      table.concat(conds, ","), table.concat(acts, ";"), table.concat(echoes, ";"))
  end
  return (table.concat(lines, "\n"):gsub("|", "/"))
end

---------------------------------------------------------------------------
-- Input paths: keybind, compartment, slash
---------------------------------------------------------------------------

-- Called from the dev-only Bindings.xml body (keybind path, window may be hidden).
function LMTYAS_ProbeKey(key)
  local id = Probe.KEYS[key]
  if id then Probe:Run(id, "binding") end
end

BINDING_NAME_LMTYAS_PROBE_A = "Probe: say (dev)"
BINDING_NAME_LMTYAS_PROBE_B = "Probe: emote (dev)"
BINDING_NAME_LMTYAS_PROBE_C = "Probe: animation (dev)"

Probe.armed = nil

-- One-shot: the next AddOn Compartment click runs a Q7 case instead of toggling.
ns.CompartmentHook = function(_)
  local kind = Probe.armed
  if not kind then return false end
  Probe.armed = nil
  Probe:Run(Probe.KINDS[kind], "compartment")
  return true
end

---------------------------------------------------------------------------
-- Panel
---------------------------------------------------------------------------

local PANEL_W, PANEL_H = 480, 360
local BTN_W, BTN_H, GAP, COLS = 72, 24, 8, 5
local PAD = 16

Probe.buttons = {}

local function makeWindow(name, anchorX)
  local f = CreateFrame("Frame", name, UIParent, "BasicFrameTemplateWithInset")
  f:SetSize(PANEL_W, PANEL_H)
  f:SetPoint("CENTER", anchorX, 0)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:SetClampedToScreen(true)
  tinsert(UISpecialFrames, name)
  f:Hide()
  return f
end

function Probe:RefreshPanel()
  if not self.panel then return end
  local yes = safe(UnitExists, "target")
  self.targetText:SetText("Target selected: " .. (yes and "yes" or "no"))
  self.resultText:SetText(table.concat(self.results, "\n"))
end

local function runFromBox(box)
  local kind = strtrim(string.lower(box:GetText() or ""))
  local id = Probe.KINDS[kind]
  if id then
    Probe:Run(id, "editbox")
  else
    print("lmtyas probe: type say, emote or anim.")
  end
  box:SetText("")
  box:ClearFocus()
end

local function buildPanel()
  local f = makeWindow("LMTYASProbeFrame", -440)
  Probe.panel = f
  if f.TitleText then f.TitleText:SetText("lmtyas probe") end

  local header = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  header:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -40)
  header:SetText("lmtyas probe")

  local safety = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  safety:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  safety:SetSize(PANEL_W - 2 * PAD, 30)
  safety:SetWordWrap(true)
  safety:SetJustifyH("LEFT")
  safety:SetText("Stand outdoors in a quiet spot. Each button sends at most a few short lines. Wait 2 seconds between tests.")

  local gridTop = -112
  local function slot(i)
    local col, row = (i - 1) % COLS, math.floor((i - 1) / COLS)
    return PAD + col * (BTN_W + GAP), gridTop - row * (BTN_H + GAP)
  end

  local n = 0
  for _, case in ipairs(Probe.CASES) do
    if case.id:sub(1, 3) ~= "Q7-" then
      n = n + 1
      local x, y = slot(n)
      local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
      b:SetSize(BTN_W, BTN_H)
      b:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
      b:SetText(case.id)
      b:RegisterForClicks("LeftButtonUp")
      b:SetScript("OnClick", function() Probe:Run(case.id, "button") end)
      Probe.buttons[case.id] = b
    end
  end

  -- Q7 slot: EditBox, Enter runs the typed kind (say / emote / anim).
  n = n + 1
  local ex, ey = slot(n)
  local box = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
  box:SetSize(BTN_W, BTN_H)
  box:SetPoint("TOPLEFT", f, "TOPLEFT", ex + 6, ey)
  box:SetAutoFocus(false)
  box:SetScript("OnEnterPressed", runFromBox)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  Probe.editBox = box
  local boxLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  boxLabel:SetPoint("LEFT", box, "RIGHT", 6, 0)
  boxLabel:SetText("Q7 box")

  -- Dump / clear sit in the free slots of the last row.
  local dx, dy = slot(COLS * 3 + 4)
  local dump = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  dump:SetSize(BTN_W, BTN_H)
  dump:SetPoint("TOPLEFT", f, "TOPLEFT", dx, dy)
  dump:SetText("Dump log")
  dump:SetScript("OnClick", function() Probe:ShowDump() end)
  local cx, cy = slot(COLS * 3 + 5)
  local clear = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  clear:SetSize(BTN_W, BTN_H)
  clear:SetPoint("TOPLEFT", f, "TOPLEFT", cx, cy)
  clear:SetText("Clear log")
  clear:SetScript("OnClick", function() Probe.Clear(); Probe:AddResult("log cleared") end)

  Probe.targetText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  Probe.targetText:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -250)
  Probe.resultText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  Probe.resultText:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -270)
  Probe.resultText:SetSize(PANEL_W - 2 * PAD, 80)
  Probe.resultText:SetJustifyH("LEFT")
  Probe.resultText:SetJustifyV("TOP")
  return f
end

function Probe:ShowPanel()
  if not self.panel then buildPanel() end
  self.panel:Show()
  self:RefreshPanel()
end

ns.RegisterEvent("PLAYER_TARGET_CHANGED", function() Probe:RefreshPanel() end)

---------------------------------------------------------------------------
-- Dump window (copyable text, D-16)
---------------------------------------------------------------------------

function Probe:ShowDump()
  if not self.dumpFrame then
    local f = makeWindow("LMTYASProbeDumpFrame", 0)
    self.dumpFrame = f
    if f.TitleText then f.TitleText:SetText("lmtyas probe log") end
    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -32)
    hint:SetText("Press Ctrl+A then Ctrl+C, and paste the text into the Claude session.")
    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -52)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -34, 16)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(_G["GameFontHighlightSmall"])
    edit:SetWidth(PANEL_W - 2 * PAD - 20)
    edit:SetScript("OnEscapePressed", function(box) box:ClearFocus() end)
    scroll:SetScrollChild(edit)
    self.dumpEdit = edit
  end
  self.dumpEdit:SetText(self.DumpText())
  self.dumpFrame:Show()
  self.dumpEdit:HighlightText()
end

---------------------------------------------------------------------------
-- Slash: /lmtyas probe ...
---------------------------------------------------------------------------

local HELP = "lmtyas probe: /lmtyas probe [dump | clear | auras | tag <label> | run <case> | armcompartment say|emote|anim]"

-- Every effect on the character that addon code may read (04.7 D-25).
function Probe.Auras()
  local shown, hidden = 0, 0
  for i = 1, 255 do
    local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
    if not ok then hidden = hidden + 1 break end
    if issecretvalue(aura) then
      hidden = hidden + 1
    elseif not aura then
      break
    elseif issecretvalue(aura.name) or issecretvalue(aura.spellId) then
      hidden = hidden + 1
    else
      shown = shown + 1
      print(("lmtyas probe: %s = %s"):format(tostring(aura.name), tostring(aura.spellId)))
    end
  end
  print(("lmtyas probe: %d effects, %d hidden by the client."):format(shown, hidden))
end

ns.SlashHandlers.probe = function(rest)
  local sub, arg = (rest or ""):match("^(%S*)%s*(.*)$")
  if sub == "" then
    Probe:ShowPanel()
  elseif sub == "dump" then
    Probe:ShowDump()
  elseif sub == "clear" then
    Probe.Clear()
    print("lmtyas probe: log cleared.")
  elseif sub == "auras" then
    Probe.Auras()
  elseif sub == "tag" and arg ~= "" then
    Probe:SetTag(arg)
    print("lmtyas probe: tag is now " .. Probe.tag)
  elseif sub == "run" and arg ~= "" then
    Probe:Run(arg, "slash")
  elseif sub == "armcompartment" and Probe.KINDS[arg] then
    Probe.armed = arg
    print("lmtyas probe: next AddOn Compartment click runs " .. Probe.KINDS[arg] .. ".")
  else
    print(HELP)
  end
end
