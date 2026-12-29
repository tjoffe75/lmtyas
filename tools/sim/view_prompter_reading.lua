-- The reading line, part of the way along the foot of the Send button.
ns.LibraryUI:DoTell("b:mirage_raceway")
ns.UI:Show()
ns.Player:JumpTo(5)
LMTYAS_SendNext()
local real = GetTime
GetTime = function() return real() + 3 end
local tick = ns.Pace.track:GetScript("OnUpdate")
if tick then tick(ns.Pace.track) end
GetTime = real
ns.Pace.track:SetScript("OnUpdate", nil)
check("the reading line is part of the way", ns.Pace.part > 0 and ns.Pace.part < 1)
check("inside the button", ns.Pace.track:GetTop() < ns.UI.sendButton:GetTop() and ns.Pace.track:GetBottom() >= ns.UI.sendButton:GetBottom())
