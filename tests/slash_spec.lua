local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
local Copy = ns.Copy

local function run(msg)
  WowStub.printed = {}
  SlashCmdList["LMTYAS"](msg)
  return WowStub.printed
end

-- help covers every handler plus toggle
do
  local out = run("help")
  T.eq(#out, #Copy.help, "help line count")
  local blob = table.concat(out, "\n")
  T.ok(blob:find("/lmtyas opens", 1, true) ~= nil, "help lists toggle")
  for key in pairs(ns.SlashHandlers) do
    if key ~= "help" and key ~= "probe" and key ~= "load" then -- probe/load are dev-only
      T.ok(blob:find("/lmtyas " .. key, 1, true) ~= nil, "help lists " .. key)
    end
  end
  T.eq(out[1], "lmtyas: " .. Copy.help[1], "help prefix")
end

-- unknown command
do
  local out = run("bogus")
  T.eq(#out, 1, "unknown one line")
  T.eq(out[1], "lmtyas: unknown command. Type /lmtyas help.", "unknown text")
end

-- reset flow
do
  LMTYAS_DB.marker = true
  WowStub.popups = {}
  run("reset")
  T.eq(#WowStub.popups, 1, "reset shows one popup")
  T.eq(WowStub.popups[1], "LMTYAS_RESET", "popup name")
  T.ok(LMTYAS_DB ~= nil and LMTYAS_CharDB ~= nil, "no data change before accept")
  local d = StaticPopupDialogs["LMTYAS_RESET"]
  T.ok(d.hideOnEscape, "esc closes")
  T.ok(not d.text:find("%%s"), "static text")

  -- combat refuses
  WowStub.state.inCombat = true
  WowStub.popups = {}
  local out = run("reset")
  T.eq(#WowStub.popups, 0, "no popup in combat")
  T.eq(out[1], "lmtyas: " .. Copy.resetCombat, "combat message")
  d.OnAccept()
  T.ok(LMTYAS_DB ~= nil, "accept in combat keeps data")
  T.eq(WowStub.reloads, 0, "accept in combat no reload")
  WowStub.state.inCombat = false

  d.OnAccept()
  T.eq(LMTYAS_DB, nil, "db cleared")
  T.eq(LMTYAS_CharDB, nil, "chardb cleared")
  T.eq(WowStub.reloads, 1, "one reload")

  -- Settings button
  local init = WowStub.settings.initializers[#WowStub.settings.initializers]
  T.ok(init ~= nil and init.text == Copy.resetLabel, "reset button registered last")
  WowStub.popups = {}
  init.click()
  T.eq(WowStub.popups[1], "LMTYAS_RESET", "button shows popup")

  -- clean rebuild
  ns.DB:Init()
  T.ok(type(LMTYAS_CharDB.positions) == "table", "positions rebuilt")
  T.eq(LMTYAS_CharDB.tellAs, "auto", "tellAs rebuilt")
end

-- first-run welcome (window on the first world entry, not at PLAYER_LOGIN; details in welcome_spec)
do
  local W = ns.Welcome.frame
  LMTYAS_DB = nil
  ns.DB:Init()
  T.eq(LMTYAS_DB.seenWelcome, false, "flag initialised false")
  WowStub.printed = {}
  WowStub.Fire("PLAYER_LOGIN")
  T.eq(#WowStub.printed, 0, "nothing at PLAYER_LOGIN")
  T.eq(LMTYAS_DB.seenWelcome, false, "flag untouched at login")
  WowStub.Fire("PLAYER_ENTERING_WORLD", true, false)
  T.eq(W:IsShown(), true, "welcome shown on first world entry")
  T.eq(#WowStub.printed, 0, "no chat line")
  T.eq(LMTYAS_DB.seenWelcome, true, "flag set")
  W:Hide()
  WowStub.Fire("PLAYER_ENTERING_WORLD", false, false)
  T.eq(W:IsShown(), false, "no welcome on zone change")
  WowStub.Fire("PLAYER_ENTERING_WORLD", false, true)
  T.eq(W:IsShown(), false, "no welcome on reload")

  LMTYAS_DB = { schema = 1, seenWelcome = "yes" }
  ns.DB:Init()
  T.eq(LMTYAS_DB.seenWelcome, false, "non-boolean validated")
  WowStub.Fire("PLAYER_ENTERING_WORLD", true, false)
  T.eq(W:IsShown(), true, "welcome after invalid flag")
  W:Hide()

  LMTYAS_DB = { schema = 99 }
  ns.DB:Init()
  WowStub.printed = {}
  WowStub.Fire("PLAYER_ENTERING_WORLD", true, false)
  WowStub.Fire("PLAYER_ENTERING_WORLD", false, false)
  T.eq(#WowStub.printed, 0, "newer schema never printed")
  T.eq(W:IsShown(), false, "newer schema never shown")
  T.eq(LMTYAS_DB.seenWelcome, nil, "newer schema flag not written")

  LMTYAS_DB = nil
  ns.DB:Init()
  WowStub.Fire("PLAYER_ENTERING_WORLD", false, true)
  T.eq(W:IsShown(), true, "welcome again after reset")
  W:Hide()
end

return T.failures()
