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
