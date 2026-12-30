-- The parts of the release checklist (05-CHECKLIST) that can be tried without the real game.
local performed = {}
C_ChatInfo.PerformEmote = function(token) performed[#performed + 1] = token return true end
local UI, P, L, C = ns.UI, ns.Player, ns.LibraryUI, ns.Copy
if LMTYASWelcomeFrame then LMTYASWelcomeFrame:Hide() end
local function outgoing() return #sent + #performed end
local function slash(text) SlashCmdList.LMTYAS(text) end

local function hear(event, text, name, guid)
  for _, frame in ipairs({ GetFramesRegisteredForEvent("CHAT_MSG_" .. event) }) do
    local run = frame:GetScript("OnEvent")
    if run and not frame:GetName() then
      pcall(run, frame, "CHAT_MSG_" .. event, text, name, "", "", "", "", 0, 0, "", 0, 7, guid)
    end
  end
end
-- The server's part is pretended: what is sent comes back as the teller's own chat line.
local answered = 0
local function arrive()
  while answered < #sent do
    answered = answered + 1
    local kind, text = sent[answered]:match("^(%S+) (.*)$")
    hear(kind, text, UnitName("player"), UnitGUID("player"))
  end
  wait(3)
end

-- 3: the ways in
for name, toggle in pairs({ slash = function() slash("") end, compartment = function() LMTYAS_OnAddonCompartmentClick("lmtyas", "LeftButton") end, key = LMTYAS_Toggle }) do
  local window = name == "key" and UI.frame or L.frame
  UI:Hide()
  L.frame:Hide()
  toggle()
  local opened = window:IsShown()
  toggle()
  check("3: " .. name .. " opens and closes the window", opened and not window:IsShown())
end
L:Open()
do
  local bundled, others = 0, {}
  for _, e in ipairs(L.filteredEntries) do
    if e.id:sub(1, 2) == "b:" then -- a dev build has test stories too
      bundled = bundled + 1
      if e.author ~= "Hukos" then others[#others + 1] = e.title end
    end
  end
  check("3: the Library has the starter story and 29 retellings", bundled == 30)
  check("3: all are by Hukos " .. table.concat(others, ", "), #others == 0)
end
L.frame:Hide()

-- 4: a story from start to end
L:DoTell("b:hogger")
UI:Show()
local most, chosen, presses = 0, 0, 0
while not P:State().finished and presses < 200 do
  presses = presses + 1
  local before = outgoing()
  if P:State().choice then
    LMTYAS_Choose(1)
    chosen = chosen + 1
    check("4f: a choice sends nothing", outgoing() == before)
  else
    if presses % 3 == 0 then UI:Hide() end
    LMTYAS_SendNext()
    UI:Show()
    most = math.max(most, outgoing() - before)
  end
  arrive()
end
check("4: the story reaches its end", P:State().finished == true)
check("4f: there was a choice", chosen > 0)
check("4h: never more than one message for a press", most == 1)
local kinds = {}
for _, line in ipairs(sent) do kinds[line:match("^%S+")] = true end
check("4d: say and emote lines were sent", kinds.SAY and kinds.EMOTE)
check("4e: an animation was played", #performed > 0)
do
  local before = outgoing()
  LMTYAS_SendNext()
  check("4i: the key sends nothing after the end", outgoing() == before and not L.frame:IsShown())
  LMTYASSendButton:Click()
  check("4i: the button opens the Library", L.frame:IsShown() and outgoing() == before)
  L.frame:Hide()
end

-- 5: rehearsal
L:DoTell("b:stalvan")
arrive()
LMTYASSendButton:Click()
arrive()
do
  local line, before, steps = P:State().index, outgoing(), 0
  P:StartRehearsal()
  while not P:State().finished and steps < 200 do
    steps = steps + 1
    if P:State().choice then P:Choose(1) else LMTYASSendButton:Click() end
    arrive()
  end
  check("5: a whole rehearsal sends nothing", steps > 10 and outgoing() == before)
  P:StopRehearsal()
  check("5: back on the line from before", P:State().index == line)
  LMTYASSendButton:Click()
  check("5: the next press is public", outgoing() == before + 1)
  arrive()
end

-- 7 and 9: the story with accents and long lines
local STORY = [==[Zoë kept a small café by the old harbour, and every evening Chloë and André came in from the cold. “Déjà vu,” she said, and poured the crème brûlée rather slowly, as if the naïve moon outside had all the time in the world tonight.
Over the façade of the château crows flew in from the north, and André swore he heard them speak. He wrote it all down by candle in his résumé of strange things, then and there, and at the very end André drew the sound they made: ééééééééééé, like a door in the wind, and then the café was silent.
“Who goes there?” called the voice from the crypt — and nobody answered. Chloë raised the lantern — small thing, really — and stepped inside. “It’s only me,” she said, softly, “and I’ve brought some bread, and salt, Zoë” ———— for the dead are hungry too, or so they say.
*pulls the cloak tighter — slowly, like a protégé of the cold — and lets the smoke drift past the façade of the old café, toward the river where the fiancée waits.*
Whooooôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêôéèêô!
The end.]==]
paste(STORY)
ns.Import.titleBox:SetText("Zoë’s café - UTF-8 test")
ns.Import:Refresh()
check("7: 0 errors and 3 warnings", ns.Import.summaryText == nil or (ns.Import.summaryText:GetText() or ""):find("0 errors, 3 warnings", 1, true) ~= nil)
ns.Import.saveButton:Click()
local record, id = own("Zoë’s café - UTF-8 test")
check("7: the story is saved", record ~= nil)
ns.Import.frame:Hide()
L:DoTell(id)
arrive()
do
  local want, first, steps = { 244, 235, 79, 244, 57, 171, 254, 19, 8 }, #sent, 0
  while not P:State().finished and steps < 20 do
    steps = steps + 1
    LMTYASSendButton:Click()
    arrive()
  end
  local sizes, whole = {}, ""
  for i = first + 1, #sent do
    local text = sent[i]:gsub("^%S+ ", "")
    sizes[#sizes + 1] = #text
    whole = whole .. text
    if text:find("^[\128-\191]") then check("9: row " .. (i - first) .. " starts inside a letter", false) end
  end
  check("9: the rows have the bytes of the table: " .. table.concat(sizes, " "), table.concat(sizes, " ") == table.concat(want, " "))
  check("9: nothing is lost in the split", #whole == 244 + 235 + 79 + 244 + 57 + 171 + 254 + 19 + 8)
end
do
  P:Restart()
  local i = P:State().index
  check("9: 255 bytes is allowed", P:SetOverride(i, ("a"):rep(255)) ~= false)
  P:SetOverride(i, P:State().rows[i].text)
  UI:BeginEdit(i)
  UI.editBox:SetText(("é"):rep(128))
  UI.editBox:GetScript("OnEnterPressed")(UI.editBox)
  check("9: 256 bytes is refused", UI.editingIndex ~= nil and P:GetOverride(i) == nil)
  UI.editBox:SetText("A changed line.")
  UI.editBox:GetScript("OnEnterPressed")(UI.editBox)
  LMTYASSendButton:Click()
  check("4g: the changed line is what is sent", sent[#sent] == "SAY A changed line.")
  arrive()
end

-- 10: the audience
UI:Show()
do
  local before = outgoing()
  hear("SAY", "A fine tale!", "Listener", "Player-1-AAAAAAAA")
  hear("EMOTE", "leans closer.", "Listener", "Player-1-AAAAAAAA")
  check("10: two replies show", #ns.Audience.List() == 2 and ns.Replies.frame:IsShown())
  hear("SAY", "mine", UnitName("player"), UnitGUID("player"))
  check("10: not the teller's own", #ns.Audience.List() == 2)
  wait(31)
  check("10: gone after 30 seconds", #ns.Audience.List() == 0 and not ns.Replies.frame:IsShown())
  check("10: nothing is sent", outgoing() == before)
end

-- 11: zone, favourites and Tonight
GetZoneText = function() return "Duskwood" end
L:Open()
L:SetTab("nearby")
check("11: Nearby has stories for Duskwood", #L.elements > 0 and L.elements[1].id ~= nil)
ns.Lists.ToggleFavourite("b:stalvan")
L:SetTab("favourites")
check("11: the favourite is on its tab", #L.elements == 1 and L.elements[1].id == "b:stalvan")
ns.Lists.AddTonight("b:hogger")
ns.Lists.AddTonight("b:defias")
L:SetTab("tonight")
check("11: Tonight has two", #L.elements == 2)
L.frame:Hide()
L:DoTell("b:hogger")
P:Restart()
arrive()
for _ = 1, 200 do
  if P:State().finished then break end
  if P:State().choice then P:Choose(1) else P:Skip() end
end
do
  local before = outgoing()
  wait(1) -- a click right after the button changed is ignored
  check("11: Send offers the next story", (LMTYASSendButton:GetText() or ""):find("Next:", 1, true) == 1)
  LMTYASSendButton:Click()
  LMTYASSendButton:Click()
  check("11: a click opens it", P:State().storyId == "b:defias")
  check("11: a fast double click sends nothing", outgoing() == before)
end

-- 2 and 8: what is saved is there when the saved tables are read again
do
  P:Skip()
  P:Skip()
  local line = P:State().index
  LMTYAS_DB, LMTYAS_CharDB = CopyTable(LMTYAS_DB), CopyTable(LMTYAS_CharDB)
  ns.DB:Init()
  P:Resume()
  check("8: same story and line", P:State().storyId == "b:defias" and P:State().index == line)
  check("8: own story, favourite and Tonight", ns.Own.Get(id) ~= nil and ns.Lists.IsFavourite("b:stalvan") and ns.Lists.PlaceInTonight("b:defias") ~= nil)
end

-- 2: saved data as beta1 left it, without anything that came later
do
  local old = LMTYAS_DB
  LMTYAS_DB = { schema = 1, seenWelcome = true, storySeq = old.storySeq, stories = CopyTable(old.stories),
    minimap = {}, ui = { textSize = "large", opacity = 0.8, opacityRev = 2 } }
  LMTYAS_CharDB = { tellAs = "auto", positions = CopyTable(LMTYAS_CharDB.positions), resume = CopyTable(LMTYAS_CharDB.resume) }
  local line = P:State().index
  ns.DB:Init()
  P:Resume()
  check("2: the own story is kept", ns.Own.Get(id) ~= nil)
  check("2: so are story and line", P:State().storyId == "b:defias" and P:State().index == line)
  check("2: and the settings", ns.DB.ui.textSize == "large" and ns.DB.ui.opacity == 0.8)
  L:Open()
  check("2: the Library opens", L.frame:IsShown() and #L.elements > 0)
end
