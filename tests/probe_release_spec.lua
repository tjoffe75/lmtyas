-- mode: release
local _, ns = ...

T.eq(ns.Probe, nil, "no probe in release")
T.eq(ns.SlashHandlers.probe, nil, "no probe slash in release")
T.eq(LMTYAS_ProbeKey, nil, "no probe key global in release")

return T.failures()
