local _, ns = ...

BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"
BINDING_NAME_LMTYAS_TOGGLE = "Show / hide window"
BINDING_NAME_LMTYAS_SEND_NEXT = "Send next line"
BINDING_NAME_LMTYAS_PREV = "Previous line"
BINDING_NAME_LMTYAS_SKIP = "Skip line"
BINDING_NAME_LMTYAS_RESTART = "Restart story"
for i = 1, 9 do
  _G["BINDING_NAME_LMTYAS_CHOOSE_" .. i] = "Choose option " .. i
end

-- Canonical UI copy (UI-SPEC). UI/Prompter.lua reads this at render time.
ns.Copy = {
  ready = "Ready. Press Send for line 1.",
  readyFull = "Ready. Press the button or your keybind to send line 1.",
  sent = "Sent line %d as %s.",
  sentFull = "Sent line %d as %s. Press again for the next line.",
  finished = "Last line sent. The story is finished.",
  finishedSkipped = "The story is finished.",
  finishedFull = "That was the last line. Choose the next story, or press Restart to tell this one again.",
  finishedChat = "That was the last line. Restart to tell it again, or choose another story.",
  restarted = "Story restarted at line 1.",
  sendLabel = "Send next line",
  nextStoryLabel = "Choose next story",
  hiddenSent = "lmtyas: sent line %d/%d.",
  rehearseLabel = "Rehearse",
  endRehearsalLabel = "End rehearsal",
  rehearseLineLabel = "Rehearse line",
  rehearsalDoneLabel = "Rehearsal done",
  bannerTitle = "Rehearsal",
  bannerText = "Only you see these lines.",
  rehearsalStart = "Rehearsal at line 1. Nothing is sent.",
  rehearsedLine = "Rehearsed line %d. Nothing was sent.",
  rehearsalFinished = "Rehearsal finished. Nothing was sent.",
  rehearsalEnded = "Rehearsal ended. Live at line %d.",
  rehearsalEndedDone = "Rehearsal ended. The story is finished.",
  editKeptRehearsal = "Edit kept for this rehearsal.",
  tipRehearseBody = "Practise this story. Only you see the lines and nothing is sent.",
  tipEndRehearsalBody = "Goes back to the line you were on. Your next Send is public again.",
  tipRehearseLineBody = "Shows the next line only to you. Nothing is sent.",
  tipRehearsalDoneBody = "Press Restart to rehearse again, or End rehearsal to tell it for real.",
  tipRestartRehearsalBody = "Starts the rehearsal over from line 1. Nothing is sent.",
  rehearsalPrefix = "[Rehearsal] ",
  rehearsalSayFmt = "You say: %s",
  rehearsalEmoteFmt = "You: %s",
  rehearsalAnimFmt = "Animation: %s",
  rehearsalAtFmt = "Now at line %d/%d.",
  rehearsalDoneChat = "Finished. Nothing was sent.",
  restartConfirm = "Restart from line 1?",
  movedBack = "Back to line %d.",
  skipped = "Skipped to line %d. Nothing sent.",
  jumped = "Now at line %d. Nothing sent.",
  hintMove = "Click to move to line %d. Nothing is sent.",
  hintChoice = "Click to go to the choice. Nothing is sent.",
  hintPick = "Click to pick option %d. Nothing is sent.",
  hintRepick = "Click to choose again. Nothing is sent.",
  tagNotSent = "not sent",
  tagUnconfirmed = "unconfirmed",
  editLabel = "Edit",
  editedTag = "(edited)",
  editDiscarded = "Edit discarded. Press Enter to keep it.",
  editDiscardedFull = "Unsaved edit discarded. Press Enter to keep an edit before moving on.",
  editKept = "Edit kept for this telling. Press Send.",
  editKeptFull = "Edit kept for this telling. Press Send to say it.",
  editTooLong = "Too long: %d of 255 bytes. Shorten the line.",
  unconfirmed = "Line %d unconfirmed: no chat echo.",
  unconfirmedFull = "Line %d may not have been sent (no chat echo).",
  late = "Line %d arrived late. The story moved on.",
  lateFull = "Line %d arrived late. The story moved on again.",
  resumed = "Resumed at line %d.",
  resumeUpdated = "Story was updated \226\128\148 resumed at line %d.",
  resumeChanged = "Story changed \226\128\148 starting from the beginning.",
  hiddenAt = "lmtyas: now at line %d/%d.",
  choiceHeader = "Choice: %s",
  choiceOption = "%d) %s",
  picked = "Picked %d: %s",
  pickLabel = "Pick an option",
  choiceStatus = "Choose how the story goes on.",
  libraryTitle = "Story Library",
  groupOwn = "Your stories",
  groupBundled = "Bundled",
  linesFmt = "%d lines",
  branchTag = "branch",
  progressFmt = "line %d",
  brokenTag = "needs fixing",
  emptyOwn = "No stories yet. Press Import... to add one.",
  switchConfirm = "Switch story? You're on line %d of %s.",
  deleteConfirm = "Delete \"%s\"? This cannot be undone.",
  switchLabel = "Switch",
  deleteLabel = "Delete",
  cancelLabel = "Cancel",
  importNew = "New story",
  importEdit = "Edit story",
  importCopy = "Edit your copy",
  importSummary = "%d error(s), %d warning(s)",
  importNeedTitle = "Give the story a title.",
  importFixErrors = "Fix the errors to save.",
  importEmpty = "Paste your story on the left, or press Insert example.",
  importTitleTooLongFmt = "The title is too long (%d bytes max).",
  detailsLabel = "Details",
  detailsCountFmt = "Details (%d)",
  tipDetailsEmpty = "Optional: zone, tone, faction, suits and tags.",
  detailSuits = "Suits",
  detailTags = "Tags",
  insertExampleLabel = "Insert example",
  tipInsertTitle = "Insert example",
  tipInsertBody = "Fills the box with a short story that uses every feature. The # lines explain each one.",
  tipInsertDisabled = "Clear the box first. Your text is never overwritten.",
  tipSaveTitle = "Save",
  tipSaveBody = "Saves the story to your Library.",
  tipCancelTitle = "Cancel",
  tipCancelBody = "Closes without saving.",
  importExample = table.concat({
    "# Lines starting with # are notes. They show in the prompter and are never sent.",
    "# A plain line, or say: text, is spoken with /say.",
    "The fire crackles and the night grows quiet.",
    "say: Gather close, friends, and I will tell you a tale.",
    "# *text* or /e text is an emote.",
    "*looks around the circle of faces*",
    "# A slash word like /bow is an animation. Others: /wave /laugh /sit /kneel.",
    "/bow",
    "# A line with ? asks the listeners. Each -> line below it is an option: text @section.",
    "# @name starts a section. A -> @name line jumps to it. Start sections after the options.",
    "? What shall the tale be about?",
    "-> A brave deed @brave",
    "-> A sad parting @sad",
    "@brave",
    "say: Once, a lone soldier held the line until dawn.",
    "-> @ending",
    "@sad",
    "say: Two friends parted at the crossroads and never met again.",
    "-> @ending",
    "@ending",
    "say: And that is how the tale ends. Goodnight, friends.",
  }, "\n"),
  titleClash = "A story called \"%s\" already exists.",
  replaceLabel = "Replace",
  saveAsNewLabel = "Save as new",
  importSaved = "Saved \"%s\".",
  forYouFmt = "For you (%s)",
  unspecified = "Unspecified",
  lengthFmt = "%d lines (~%d min)",
  lengthRangeFmt = "%d-%d lines (~%d-%d min)",
  filterZone = "Zone",
  filterTone = "Tone",
  filterFaction = "Faction",
  anyZone = "Any zone",
  anyTone = "Any tone",
  anyFaction = "Any faction",
  noTone = "No tone",
  importSuitsUnknown = "Suits: not a race or faction, ignored: %s",
  moreLabel = "More...",
  tipMoreTitle = "More",
  tipMoreBody = "Edit, duplicate or delete the selected story.",
  backgroundLabel = "Background",
  duplicateFailed = "Could not duplicate: %s",
  filterLabel = "Filter",
  filterCountFmt = "Filter (%d)",
  tipFilterTitle = "Filters",
  tipFilterBody = "Show or hide Zone, Tone, Faction and Group by.",
  tellingAsFmt = "Telling as: %s",
  tellingAsAuto = "(auto)",
  tipTellingAsTitle = "Telling as",
  tipTellingAsBody = "Change this in Settings > Let Me Tell You A Story > Tell as.",
  tipPickTitle = "Pick for me",
  tipPickBody = "Selects a random story that suits your character. Press Tell to start it.",
  tipPickNone = "No stories match the filters. Press Clear.",
  tipClearTitle = "Clear",
  tipClearBody = "Resets search and filters. Group by stays.",
  tipImportTitle = "Import a story",
  tipImportBody = "Paste or write a story in the story format.",
  tipTellTitle = "Tell this story",
  tipTellBody = "Opens it in the prompter. Nothing is sent until you press Send. Double-click a row does the same.",
  tipTellNone = "Select a story in the list first.",
  tipTellBroken = "This story needs fixing. Choose More > Edit text to see what is wrong.",
  tipEditLibTitle = "Edit text",
  tipEditTextBody = "Opens your story in the Import window.",
  tipEditBundled = "Bundled stories can't be edited. Use Duplicate to make your own copy.",
  tipDeleteTitle = "Delete",
  tipDeleteBody = "Deletes your story. Asks first.",
  tipDeleteBundled = "Bundled stories can't be deleted. Only your own stories can.",
  tipDuplicateTitle = "Duplicate",
  tipDuplicateBody = "Makes your own editable copy.",
  tipDuplicateOwn = "This is already your own story. Use Edit text to change it.",
  tipDuplicateBroken = "This story needs fixing before it can be copied.",
  tipSelectAny = "Select a story first.",
  tipBackgroundTitle = "Background",
  tipBackgroundBody = "Read the story's background notes.",
  tipBackgroundBroken = "This story needs fixing before its background can be shown.",
  clearLabel = "Clear",
  pickForMe = "Pick for me",
  groupByLabel = "Group by",
  groupSource = "Source",
  groupZone = "Zone",
  groupTone = "Tone",
  groupFaction = "Faction",
  onlyMine = "Only stories for my race/faction",
  noMatch = "No stories match. Press Clear.",
  tellAsLabel = "Tell as",
  tellAsAuto = "Auto (my race: %s)",
  tellAsNeutral = "Neutral",
  tellAsHelp = "Which race or faction your stories are told as. Auto uses your character. Applies when you start or reload a story.",
  minimapLabel = "Show minimap button",
  minimapHelp = "Shows or hides the minimap button. /lmtyas minimap does the same.",
  resetLabel = "Reset all lmtyas data...",
  resetHelp = "Deletes your settings, progress, own and imported stories for this account.",
  resetAccept = "Delete everything",
  resetCombat = "can't reset in combat.",
  resetDialog = "|cffff1919Reset all lmtyas data?|r\n\nThis deletes your own and imported stories, your story progress and all lmtyas settings. It cannot be restored. Bundled stories are not affected.\n\nStory progress is cleared for this character only. The window reloads.",
  help = {
    "/lmtyas opens or closes the prompter.",
    "/lmtyas library opens the story library.",
    "/lmtyas import opens the import window.",
    "/lmtyas settings opens the options.",
    "/lmtyas minimap shows or hides the minimap button.",
    "/lmtyas keys opens the key bindings.",
    "/lmtyas welcome opens the welcome window.",
    "/lmtyas reset deletes all lmtyas data (asks first).",
  },
  unknownCommand = "lmtyas: unknown command. Type /lmtyas help.",
  welcomeLead = "Gather round the fire.",
  welcomeBody = "lmtyas shows your story line by line. One press sends one line in character. Nothing is sent until you press.",
  welcomeStarter = "Try the starter story",
  welcomeStarterCaption = "Opens in rehearsal. Only you see the lines.",
  welcomeChoose = "Choose a story",
  welcomeChooseCaption = "Opens the Story Library.",
  welcomeKey = "Set a key",
  welcomeKeyFmt = "Your Send key is %s.",
  welcomeNoKey = "No key set. The Send button works too.",
  welcomeFooter = "See this again with /lmtyas welcome.",
  tipWelcomeNoStarter = "The starter story is missing. Reinstall the addon to get it back.",
  byFmt = "by %s",
  suitsFmt = "Suits: %s",
  suitsAny = "Suits: anyone",
  sourcesFmt = "Sources: %d",
  detailEmpty = "Select a story to see its details.",
  tellAsDeferred = "Tell as is saved. It applies when you start or reload a story, so your current telling is not disturbed.",
  tipPrevTitle = "Back one line",
  tipPrevBody = "Nothing is sent.",
  tipSkipTitle = "Skip this line",
  tipSkipBody = "Moves on without saying it. Nothing is sent.",
  tipRestartTitle = "Restart",
  tipRestartBody = "Goes back to line 1. Asks first. Nothing is sent.",
  tipRestartNoStory = "No story is loaded. Open the Library and press Tell.",
  tipPrevAtStart = "Already at the first line. Nothing is sent.",
  tipSkipFinished = "The story is finished. Choose the next story, or press Restart to tell this one again.",
  tipEditTitle = "Edit this line",
  tipEditBody = "Changes the line for this telling only. Nothing is sent.",
  tipGearTitle = "Settings and keys",
  tipGearBody = "Opens a menu with the lmtyas settings and your key bindings.",
  menuSettings = "Settings",
  menuKeys = "Key bindings",
  settingsCombat = "options can't be opened in combat.",
  keysCombat = "key bindings can't be opened in combat.",
  keysExpandFmt = 'lmtyas: click "%s" in the key bindings list to expand it.',
  keysFallbackFmt = 'lmtyas: open Game Menu > Options > Key Bindings, then find "%s".',
  tipSendTitle = "Send next line",
  tipSendBody = "Says the next line in chat. One press sends one line.",
  keyFmt = "Key: %s",
  keyOnSendFmt = "[%s]",
  noKeyShort = "no key",
  noKey = "No key set. Click the gear or type /lmtyas keys.",
  tipSendChoiceTitle = "Pick an option first",
  tipSendChoiceBody = "A choice is waiting. Choose option 1-9 with your keys, or click an option.",
  tipNextStoryBody = "Opens the Story Library. Nothing is sent. Your Send key does nothing here.",
  tipSendNoStoryTitle = "No story loaded",
  tipSendNoStoryBody = "Open the Library and press Tell.",
  tipCounterTitle = "Line %d of %d",
  tipCounterBody = "Lines that will be sent. Notes do not count.",
  tipCounterChoiceTitle = "A choice is waiting",
  tipCounterChoiceBody = "The number of lines may change with your pick.",
  tipLibraryTitle = "Story Library",
  tipLibraryBody = "Pick, import or edit a story.",
  noStoryTitle = "No story loaded",
  noStoryBody = "lmtyas could not find a story to tell. Type /reload. If this repeats, reinstall the addon.",
  errorsFull = {
    choice_pending = "Pick an option first (Choose option 1-9, or click it).",
    at_start = "Already at the first line.",
    no_story = "No story is loaded. Type /reload. If this repeats, reinstall the addon.",
    lockdown = "Cannot send right now: chat is restricted here. The story did not advance \226\128\148 move out of the restricted area and press again.",
    error = "The game refused that line. The story did not advance. Press again to retry.",
    invalid = "The game refused that line. The story did not advance. Press again to retry.",
    no_echo = "No chat echo for that line, so it may not have been sent. The story stepped back to it \226\128\148 check chat, then press again only if nobody heard it.",
    blocked = "Not sent: chat is blocked here. The story did not advance \226\128\148 press again to retry.",
    restricted = "Not sent: addon chat is restricted here (instance or encounter). The story did not advance.",
  },
  errors = {
    choice_pending = "Pick an option first (1-9, or click one).",
    at_start = "Already at the first line.",
    no_story = "No story loaded. Type /reload.",
    lockdown = "Not sent: chat restricted here. Press to retry.",
    error = "Not sent: line refused. Press to retry.",
    invalid = "Not sent: line refused. Press to retry.",
    no_echo = "Unconfirmed: no chat echo. Check chat, then retry.",
    blocked = "Not sent: chat blocked here. Press to retry.",
    restricted = "Not sent: addon chat restricted here.",
  },
}

ns.Events:On("RESUME_NOTICE", function(notice, pos)
  if notice == "updated" then
    print("lmtyas: " .. ns.Copy.resumeUpdated:format(pos))
  else
    print("lmtyas: " .. ns.Copy.resumeChanged)
  end
end)

-- Rehearsal lines go to the teller's own chat frame only, always marked and never in the say or
-- emote colour, so they cannot be taken for a public line (04.3 D-09, D-12).
local function printRehearsal(text)
  local c = ns.Style.NOTE_COLOR
  local function byte(v) return math.floor(v * 255 + 0.5) end
  print(("|cff%02x%02x%02x"):format(byte(c.r), byte(c.g), byte(c.b)) .. ns.Copy.rehearsalPrefix .. text .. "|r")
end

-- Feedback for a key press while the window is hidden.
local function report(text)
  if ns.Player.IsRehearsing() then printRehearsal(text) else print("lmtyas: " .. text) end
end

local function reportPosition()
  local s = ns.Player:State()
  if s.rehearsing then
    printRehearsal(ns.Copy.rehearsalAtFmt:format(s.pos, s.sendableTotal))
  else
    print(ns.Copy.hiddenAt:format(s.pos, s.sendableTotal))
  end
end

local function reportFinished()
  report(ns.Player.IsRehearsing() and ns.Copy.rehearsalDoneChat or ns.Copy.finishedChat)
end

ns.Events:On("REHEARSED", function(result)
  local Copy = ns.Copy
  if result.kind == "anim" then
    printRehearsal(Copy.rehearsalAnimFmt:format(ns.Story.ANIM_NAMES[result.token] or ""))
  else
    printRehearsal((result.kind == "say" and Copy.rehearsalSayFmt or Copy.rehearsalEmoteFmt):format(result.text))
  end
end)

-- A public line from just before the rehearsal turned out not to be heard.
ns.Events:On("LIVE_SEND_PROBLEM", function(reason, pos)
  print("lmtyas: " .. (reason == "failed" and ns.Copy.errorsFull.no_echo or ns.Copy.unconfirmedFull:format(pos)))
end)

-- Hidden window: show the pending choice in chat so the teller can pick by number.
local function printChoice(state)
  local c = state.choice
  if not c then return end
  report(ns.Copy.choiceHeader:format(c.prompt))
  for i, label in ipairs(c.options) do
    report(ns.Copy.choiceOption:format(i, label))
  end
end

-- One synchronous Player:Next() per press; the caller is a hardware event (button or keybind).
function LMTYAS_SendNext()
  local before = ns.Player:State()
  local result = ns.Player:Next()
  if ns.UI:IsShown() then
    if not result.ok and result.reason == "choice_pending" and ns.UI.ShowNavRefusal then
      ns.UI:ShowNavRefusal(result.reason)
    elseif result.reason == "finished" then
      ns.UI:ShowFinished()
    end
  else
    if result.ok then
      -- A rehearsed line has already printed itself.
      if not result.rehearsed then print(ns.Copy.hiddenSent:format(result.pos, before.sendableTotal)) end
      if ns.Player:State().finished then reportFinished() end
      printChoice(ns.Player:State())
    elseif result.reason == "finished" then
      reportFinished()
    elseif result.reason == "no_story" then
      print("lmtyas: " .. ns.Copy.errorsFull.no_story)
    elseif result.reason == "choice_pending" then
      report(ns.Copy.errorsFull.choice_pending)
      printChoice(ns.Player:State())
    else
      print("lmtyas: " .. (ns.Copy.errorsFull[result.reason] or ns.Copy.errorsFull.error))
    end
  end
  return result
end

-- Navigation never sends. Hidden window: report through chat; shown: the UI status line.
local function reportNav(result)
  if ns.UI:IsShown() then
    if not result.ok and ns.UI.ShowNavRefusal then ns.UI:ShowNavRefusal(result.reason) end
    return
  end
  if result.ok then
    reportPosition()
  else
    report(ns.Copy.errorsFull[result.reason] or ns.Copy.errorsFull.error)
  end
end

function LMTYAS_Prev()
  local result = ns.Player:Prev()
  reportNav(result)
  return result
end

function LMTYAS_Skip()
  local result = ns.Player:Skip()
  reportNav(result)
  return result
end

-- Picking sends nothing (pure navigation). Silent when there is no choice to pick (D-11).
function LMTYAS_Choose(n)
  local result = ns.Player:Choose(n)
  if not result.ok then return result end
  if not ns.UI:IsShown() then
    report(ns.Copy.picked:format(result.option, result.label))
    reportPosition()
  end
  return result
end

StaticPopupDialogs["LMTYAS_RESTART"] = {
  text = ns.Copy.restartConfirm,
  button1 = YES,
  button2 = NO,
  OnAccept = function() ns.Player:Restart() end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["LMTYAS_RESET"] = {
  text = ns.Copy.resetDialog,
  button1 = ns.Copy.resetAccept,
  button2 = ns.Copy.cancelLabel,
  OnAccept = function()
    if InCombatLockdown() then
      print("lmtyas: " .. ns.Copy.resetCombat)
      return
    end
    LMTYAS_DB = nil
    LMTYAS_CharDB = nil
    ReloadUI()
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  exclusive = true,
}

-- Mid-story restart asks first; shown even with the window hidden. A rehearsal has nothing to lose.
function LMTYAS_Restart()
  if not ns.Player.IsRehearsing() and ns.Player:IsMidStory() then
    StaticPopup_Show("LMTYAS_RESTART")
  else
    ns.Player:Restart()
  end
end

function LMTYAS_ToggleRehearsal()
  if ns.Player.IsRehearsing() then return ns.Player.StopRehearsal() end
  return ns.Player.StartRehearsal()
end

function LMTYAS_Toggle()
  ns.UI:Toggle()
end

function LMTYAS_OnAddonCompartmentClick(_, buttonName)
  if type(ns.CompartmentHook) == "function" and ns.CompartmentHook(buttonName) then
    return
  end
  ns.UI:Toggle()
end

function LMTYAS_OnAddonCompartmentEnter(_, menuButtonFrame)
  GameTooltip:SetOwner(menuButtonFrame, "ANCHOR_LEFT")
  GameTooltip:SetText("Let Me Tell You A Story")
  GameTooltip:AddLine("Click to open or close the teleprompter.", 1, 1, 1)
  GameTooltip:Show()
end

function LMTYAS_OnAddonCompartmentLeave()
  GameTooltip:Hide()
end
