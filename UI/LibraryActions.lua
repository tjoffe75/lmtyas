local _, ns = ...
local Copy = ns.Copy

-- What the Library does with a story: tell, edit, duplicate, hide or delete it, and the More menu.
-- Pure navigation and data management: nothing here ever sends chat.
local L, Style = ns.LibraryUI, ns.Style
local sanitize = L.Clean

-- Loads the story with its saved position and shows the prompter. The Library closes, because at
-- its default position it covers the prompter and its Send button.
-- opts.rehearse: start in rehearsal instead of live. Loading ends any rehearsal in progress.
function L:DoTell(id, opts)
  if not id or not ns.Library[id] then return end
  ns.Player:Load(id, { resume = true })
  if opts and opts.rehearse then ns.Player:StartRehearsal() end
  self.frame:Hide()
  ns.UI:Show()
end

-- The text is "%s" and the caller passes the finished sentence, so titles can never inject
-- format codes.
StaticPopupDialogs["LMTYAS_SWITCH"] = {
  text = "%s",
  button1 = Copy.switchLabel,
  button2 = Copy.cancelLabel,
  OnAccept = function(_, data)
    if data and data.id then L:DoTell(data.id, { rehearse = data.rehearse }) end
  end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}
StaticPopupDialogs["LMTYAS_DELETE"] = {
  text = "%s",
  button1 = Copy.deleteLabel,
  button2 = Copy.cancelLabel,
  OnAccept = function(_, data)
    if data and data.id and ns.Own.IsOwnId(data.id) then ns.Own.Delete(data.id) end
  end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

function L:Tell(id, opts)
  if not id or not ns.Library[id] then return end
  local state = ns.Player:State()
  if id == state.storyId then
    -- Back to the rehearsal: a rehearsal becomes public only through End rehearsal, or when it is done.
    if state.rehearsing and not state.finished and not (opts and opts.rehearse) then
      self.frame:Hide()
      ns.UI:Show()
      return
    end
    ns.Player:StopRehearsal()
    -- A finished story starts over, as it does when another one is loaded.
    if ns.Player:State().finished and not (opts and opts.rehearse) then return self:DoTell(id) end
    if opts and opts.rehearse then ns.Player:StartRehearsal() end
    self.frame:Hide()
    ns.UI:Show()
  elseif ns.Player:IsMidStory() then
    self:OfferSwitch(id, opts)
  else
    self:DoTell(id, opts)
  end
end

-- Asks before leaving the story in progress for story `id`.
function L:OfferSwitch(id, opts)
  local pos, title = ns.Player:LivePosition()
  ns.Util.Ask("LMTYAS_SWITCH", Copy.switchConfirm:format(pos, sanitize(title)), nil,
    { id = id, rehearse = opts and opts.rehearse })
end

-- place: the line to stand at, from Player:Place.
function L:Edit(id, place)
  if id and ns.Own.IsOwnId(id) and ns.Own.Get(id) then ns.Import:Open(id, { place = place }) end
end

function L:Delete(id)
  local record = id and ns.Own.IsOwnId(id) and ns.Own.Get(id)
  if not record then return end
  ns.Util.Ask("LMTYAS_DELETE", Copy.deleteConfirm:format(sanitize(record.title)), nil, { id = id })
end

-- The story below `id` on its shelf, or the one above when it is the last there. Next to look are the
-- shelves around it.
local function neighbour(id)
  local near, nearShelf, shelf, found
  L.EachStory(function(e, key)
    if e.id == id then
      found, shelf = true, key
      return
    end
    if found and near and nearShelf == shelf and key ~= shelf then return true end
    near, nearShelf = e.id, key
    return found
  end)
  return near
end

-- What the button beside More does: deletes an own story, hides a bundled one or shows it again.
function L:Remove(id)
  if not id then return end
  if ns.Own.IsOwnId(id) then return self:Delete(id) end
  local e = self:Selected()
  local hide = not ns.Lists.IsHidden(id)
  if hide and not self.state.hidden then self.selectedId = neighbour(id) end
  ns.Lists.ToggleHidden(id)
  if hide and e then ns.Print(Copy.hidStoryFmt:format(sanitize(e.title))) end
end

-- Copies a bundled story into the teller's own stories (in their voice) and opens it for editing.
function L:Duplicate(id, place)
  if not id or not ns.Library[id] or ns.Own.IsOwnId(id) then return end
  local ok, res = ns.Own.Duplicate(id, ns.Voice.Context())
  if not ok then
    ns.Print(Copy.duplicateFailed:format(sanitize(type(res) == "table" and res[1] or "")))
    return
  end
  self:Select(res)
  ns.Import:Open(res, { copy = true, place = place })
end

-- Shows the background sheet beside the Library; never loads the story.
function L:ShowBackground(id)
  if not id or not ns.Library[id] then return end
  ns.Sheet.ShowFor(id, self.frame)
end

-- What can be done with the chosen story: id, registered, own, broken.
local function selectionInfo()
  local id = L.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local own = id ~= nil and ns.Own.IsOwnId(id) and ns.Own.Get(id) ~= nil
  local e = L:Selected()
  return id, registered, own, e ~= nil and e.broken ~= nil
end

-- The items that put a mark on the story. none: why they are grey when no story is chosen.
local function addMarks(add, id, none)
  local listed = id ~= nil and ns.Lists.PlaceInTonight(id) ~= nil
  add(listed and Copy.removeTonight or Copy.addTonight, id ~= nil,
    none or (listed and Copy.tipRemoveTonight or Copy.tipAddTonight),
    function() (listed and ns.Lists.RemoveTonight or ns.Lists.AddTonight)(id) end)
  local favourite = id ~= nil and ns.Lists.IsFavourite(id)
  add(favourite and Copy.removeFavourite or Copy.markFavourite, id ~= nil,
    none or (favourite and Copy.tipIsFavourite or Copy.tipMarkFavourite),
    function() ns.Lists.ToggleFavourite(id) end)
end

local function duplicateTip(own, broken)
  if own then return Copy.tipDuplicateOwn end
  return broken and Copy.tipDuplicateBroken or Copy.tipDuplicateBody
end

-- The More menu: marks first, then what works on the story or the whole collection. Each item says
-- why when it is grey. It acts on the story it was opened for.
function L:FillMore(root)
  local id, registered, own, broken = selectionInfo()
  local none = not id and Copy.tipSelectAny or nil
  local function add(label, enabled, body, run)
    local item = root:CreateButton(label, function() run(L, id) end)
    item:SetEnabled(enabled)
    item:SetTooltip(function(tooltip)
      Style.TooltipLines(tooltip, label, body)
    end)
  end
  addMarks(add, id, none)
  add(Copy.tipEditLibTitle, own, none or (own and Copy.tipEditTextBody or Copy.tipEditBundled), L.Edit)
  add(Copy.tipDuplicateTitle, registered and not own and not broken, none or duplicateTip(own, broken), L.Duplicate)
  add(Copy.copyAsText, own, none or (own and Copy.tipCopyAsText or Copy.tipCopyBundled),
    function() ns.CopyText:ShowStory(id) end)
  local any = ns.DB.stories ~= nil and #ns.Own.List() > 0 -- the menu is also built once at load
  add(Copy.copyAll, any, any and Copy.tipCopyAll or Copy.tipCopyNone, function() ns.CopyText:ShowAll() end)
end

L.moreButton:SetupMenu(function(_, root) L:FillMore(root) end)

L.tellButton:SetScript("OnClick", function() L:Tell(L.selectedId) end)
L.removeButton:SetScript("OnClick", function() L:Remove(L.selectedId) end)
L.backgroundButton:SetScript("OnClick", function() L:ShowBackground(L.selectedId) end)
L.favouriteButton:SetScript("OnClick", function() ns.Lists.ToggleFavourite(L.selectedId) end)
L.tonightButton:SetScript("OnClick", function()
  local id = L.selectedId
  if ns.Lists.PlaceInTonight(id) then ns.Lists.RemoveTonight(id) else ns.Lists.AddTonight(id) end
end)

-- Tooltips: disabled actions say why and what to do. Reasons are read at hover time.
Style.Tooltip(L.tellButton, function()
  return L.Continues(L.selectedId) and Copy.tipContinueTitle or Copy.tipTellTitle
end, function()
  local _, registered, _, broken = selectionInfo()
  if broken then return Copy.tipTellBroken end
  if not registered then return Copy.tipTellNone end
  if not L.Continues(L.selectedId) then return Copy.tipTellBody end
  local state = ns.Player:State()
  if state.rehearsing and state.storyId == L.selectedId then return Copy.tipContinueRehearsal end
  return Copy.tipContinueBody
end)
Style.Tooltip(L.moreButton, Copy.moreLabel, Copy.tipMoreBody)
Style.Tooltip(L.removeButton, function() return (L.RemoveLabel(L.selectedId)) end,
  function() return (select(2, L.RemoveLabel(L.selectedId))) end)
Style.Tooltip(L.tonightButton, function()
  return ns.Lists.PlaceInTonight(L.selectedId) and Copy.removeTonight or Copy.addTonight
end, function()
  return ns.Lists.PlaceInTonight(L.selectedId) and Copy.tipRemoveTonight or Copy.tipAddTonight
end)
Style.Tooltip(L.favouriteButton, function()
  return ns.Lists.IsFavourite(L.selectedId) and Copy.isFavourite or Copy.markFavourite
end, function()
  return ns.Lists.IsFavourite(L.selectedId) and Copy.tipIsFavourite or Copy.tipMarkFavourite
end)
Style.Tooltip(L.backgroundButton, Copy.tipBackgroundTitle, function()
  local _, registered, _, broken = selectionInfo()
  if broken then return Copy.tipBackgroundBroken end
  if not registered then return Copy.tipSelectAny end
  return Copy.tipBackgroundBody
end)
