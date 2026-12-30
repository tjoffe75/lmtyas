local _, ns = ...

-- One window at a time: the pages and the prompter share a place, and a story that is being told has
-- a way back from every page.
LMTYAS_DB, LMTYAS_CharDB = nil, nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, Lib, Strip, C = ns.Player, ns.UI, ns.LibraryUI, ns.Strip, ns.Copy
local pages = ns.Main.pages
local all = { prompter = UI.frame, library = pages.library, write = pages.write, settings = pages.settings }

local function shown()
  local out = {}
  for name, frame in pairs(all) do
    if frame:IsShown() then out[#out + 1] = name end
  end
  return table.concat(out, " ")
end
local function place(frame)
  local point, _, relPoint, x, y = frame:GetPoint(1)
  return table.concat({ point, relPoint, x, y }, " ")
end

-- Whatever opens, the others close.
for _ = 1, 2 do
  for name, frame in pairs(all) do
    frame:Show()
    T.eq(shown(), name, name .. " is alone")
  end
end

-- One is moved: all go with it, and each keeps its size.
for name, frame in pairs(all) do
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -50)
  frame._scripts.OnDragStop(frame)
  local want = "TOP TOPLEFT " .. 40 + frame:GetWidth() / 2 .. " -50"
  for other, f in pairs(all) do T.eq(place(f), want, name .. " was moved: " .. other) end
end
T.eq(UI.frame:GetWidth(), UI.DEFAULT_W, "the prompter keeps its size")
T.eq(pages.library:GetWidth(), 760, "and the pages theirs")
pages.write:SetSize(700, 530)
pages.write.grip._scripts.OnMouseUp(pages.write.grip)
T.eq(pages.library:GetWidth(), 700, "the pages have one size together")
T.eq(UI.frame:GetWidth(), UI.DEFAULT_W, "which is not the prompter's")

-- The strip.
local _, id = ns.Own.Save("Three", "one\ntwo\nthree")
P:Load(id)
UI:Hide()
Lib:Open()
T.eq(Strip.frame:IsShown(), false, "no strip for a story that was only loaded")
local low = pages.library.Head:GetHeight()
Lib:Tell(id)
T.eq(shown(), "prompter", "Tell")
WowStub.Click(UI.libraryButton)
T.eq(shown(), "library", "the way back to the Library")
T.eq(Strip.frame:IsShown(), true, "a story on the prompter has a strip, also before its first line")
for _, name in ipairs({ "library", "write", "settings" }) do
  ns.Main.Open(name)
  T.eq(Strip.frame:IsShown() and Strip.frame:GetParent(), pages[name], "the strip is on " .. name)
  T.eq(pages[name].Head:GetHeight(), low + Strip.H, name .. " makes room for it")
end
T.eq(Strip.what:GetText(), C.stripTelling, "it says what goes on")
T.eq(Strip.title:GetText(), "Three", "with the title")
T.eq(Strip.line:GetText(), C.stripLineFmt:format(1, 3), "and the line")
WowStub.Click(Strip.button)
T.eq(shown(), "prompter", "Return goes back")
T.eq(#WowStub.calls, 0, "nothing was sent")

-- A click that was meant for Return or Tell does not send.
WowStub.Click(UI.sendButton)
T.eq(#WowStub.calls, 0, "the second half of a double click is silent")
UI.swappedAt = nil
WowStub.Click(UI.sendButton)
T.eq(#WowStub.calls, 1, "a later click sends")

-- The keys go back first.
local keys = {
  send = LMTYAS_SendNext, back = LMTYAS_Prev, skip = LMTYAS_Skip,
}
for name, press in pairs(keys) do
  Lib:Open()
  local pos = P:State().pos
  T.eq(press().reason, "returned", name .. " key on a page")
  T.eq(shown(), "prompter", name .. ": the story is back")
  T.eq(P:State().pos, pos, name .. ": on the same line")
  T.eq(UI.statusText:GetText(), C.returnedFmt:format(pos), name .. ": the status says so")
end
T.eq(#WowStub.calls, 1, "no key sent a line unseen")
LMTYAS_SendNext()
T.eq(#WowStub.calls, 2, "the next press sends")
UI:Hide()
LMTYAS_Skip()
T.eq(shown(), "", "with everything closed the keys work as before")

-- Rehearsal, and the end.
UI:Show()
P:Restart()
P:StartRehearsal()
Lib:Open()
T.eq(Strip.what:GetText(), C.stripRehearsing, "a rehearsal is called one")
P:StopRehearsal()
while not P:State().finished do P:Skip() end
T.eq(Strip.frame:IsShown(), false, "a finished story has no strip")
T.eq(pages.library.Head:GetHeight(), low, "and takes no room")

-- A waiting choice: a number key shows it before it picks.
local _, fork = ns.Own.Save("Fork", "one\n? Which?\n-> Left @a\n-> Right @b\n\n@a\nleft\n\n@b\nright")
Lib:Tell(fork)
P:Skip()
Lib:Open()
T.eq(LMTYAS_Choose(1).reason, "returned", "the choice is shown first")
T.ok(P:State().choice ~= nil, "and still open")
T.eq(LMTYAS_Choose(1).ok, true, "then picked")

return T.failures()
