local _, ns = ...

-- Texts live in Core/Copy.lua only (SC-5): every key that is used exists, every key is used, and
-- the UI files hold no texts of their own.
LMTYAS_DB = nil
LMTYAS_CharDB = nil

T.eq(#WowStub.errors, 0, "no error while loading")
T.eq(ns.DB.stories, nil, "saved data is not there while loading")

local function read(path)
  local f = assert(io.open(path, "rb"))
  local text = f:read("*a"):gsub("\r\n", "\n")
  f:close()
  return text
end

local function stripped(text)
  return (text:gsub("%-%-[^\n]*", ""))
end

local files = {}
for line in read("lmtyas.toc"):gmatch("[^\n]+") do
  local path = line:match("^([%w_\\]+%.lua)%s*$")
  if path and not path:find("^Dev") and not path:find("^Stories") then
    path = path:gsub("\\", "/")
    files[#files + 1] = { path = path, code = stripped(read(path)) }
  end
end
T.ok(#files > 18, "the addon's files are read")

-- Order: the texts come before every file that uses them.
local copyAt
for i, f in ipairs(files) do if f.path == "Core/Copy.lua" then copyAt = i end end
for i, f in ipairs(files) do
  if f.path:find("^UI/") then T.ok(copyAt < i, "loaded before " .. f.path) end
end

local used, missing = {}, {}
for _, f in ipairs(files) do
  if f.path ~= "Core/Copy.lua" then
    for key in f.code:gmatch("Copy%.([%a_][%w_]*)") do
      used[key] = true
      if ns.Copy[key] == nil then missing[#missing + 1] = f.path .. ":" .. key end
    end
    -- Keys passed by name: tip(button, "tipMoreTitle", ...), radioMenu(..., "noTone", ...)
    for key in f.code:gmatch('"([%a_][%w_]*)"') do used[key] = true end
  end
end
T.eq(table.concat(missing, ", "), "", "every used key exists")

local unused = {}
for key in pairs(ns.Copy) do if not used[key] then unused[#unused + 1] = key end end
table.sort(unused)
T.eq(table.concat(unused, ", "), "", "every key is used")

for key in pairs(ns.Copy.errors) do T.ok(ns.Copy.errorsFull[key] ~= nil, "long text for " .. key) end
for key in pairs(ns.Copy.errorsFull) do T.ok(ns.Copy.errors[key] ~= nil, "short text for " .. key) end

local guards, literals = {}, {}
for _, f in ipairs(files) do
  if f.path ~= "Core/Copy.lua" then
    if f.code:find("not ns%.Copy%f[^%w]%s") or f.code:find("not Copy%s") or f.code:find("if ns%.Copy then") then
      guards[#guards + 1] = f.path
    end
    if f.code:find("lmtyas: ", 1, true) or f.code:find("Let Me Tell You", 1, true) then literals[#literals + 1] = f.path .. ": name or prefix" end
    for text in f.code:gmatch('Set%a*Text%("([^"]*%a%a[^"]*)"') do literals[#literals + 1] = f.path .. ": " .. text end
    for text in f.code:gmatch('AddLine%("([^"]*)"') do literals[#literals + 1] = f.path .. ": " .. text end
    for text in f.code:gmatch('[^%w.]print%("([^"]*)"') do literals[#literals + 1] = f.path .. ": " .. text end
  end
end
T.eq(table.concat(guards, ", "), "", "nothing asks whether the texts are loaded")
T.eq(table.concat(literals, ", "), "", "no texts outside Core/Copy.lua")

-- Labels are right straight after loading, before any window has been opened.
local C, L, I, UI = ns.Copy, ns.LibraryUI, ns.Import, ns.UI
for name, pair in pairs({
  send = { UI.sendButton, C.sendLabel }, back = { UI.prevButton, C.backLabel }, skip = { UI.skipButton, C.skipLabel },
  library = { UI.libraryButton, C.libraryLabel },
  title = { UI.titleText, C.noStoryTitle }, background = { ns.Sheet.button, C.backgroundLabel }, filter = { L.filterButton, C.filterLabel },
  more = { L.moreButton, C.moreLabel }, pick = { L.pickButton, C.pickForMe }, clear = { L.clearButton, C.clearLabel },
  libraryTitle = { L.frame.TitleText, C.libraryTitle }, insert = { I.insertButton, C.insertExampleLabel },
  welcome = { ns.Welcome.lead, C.welcomeLead },
}) do
  T.eq(pair[1]:GetText(), pair[2], name .. " label after loading")
end

-- Menus were built once at load, without saved data; opened after login they are complete.
WowStub.Fire("ADDON_LOADED", "lmtyas")
local filter = WowStub.OpenMenu(L.filterButton)
T.eq(#filter, 5, "Filter has three filters, a tick and Group by")
local zones = filter[1].items
T.ok(#zones > 4, "the Zone menu lists zones")
T.ok(zones[1].text == C.anyZone and zones[#zones].text == C.unspecified, "between Any zone and Unspecified")
T.eq(#WowStub.OpenMenu(L.moreButton), 7, "More has seven items")
T.eq(#WowStub.OpenMenu(UI.menuButton), 4, "the prompter's menu has four items")
for _, token in ipairs(ns.Story.ANIM_TOKENS) do T.ok(C.animActions[token] ~= nil, "a text for " .. token) end
T.eq(#filter[5].items, 4, "Group by has four items")

return T.failures()
