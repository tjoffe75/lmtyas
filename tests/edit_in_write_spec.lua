local _, ns = ...

-- From the prompter to Write: the menu opens the story at the line the teller is on.
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
WowStub.Fire("PLAYER_LOGIN")

local W, P, UI, I, C = WowStub, ns.Player, ns.UI, ns.Import, ns.Copy

local cursor = 0
local eb = I.box:GetEditBox()
eb.GetCursorPosition = function() return cursor end
eb.SetCursorPosition = function(_, pos) cursor = pos end

local SOURCE = "Come close, friends.\n\n# pause\n/bow\nWhich one?\n? Which tale?\n-> The bell @bell\n-> The fox @fox\n\n@bell\n*rings*\nIt still rings.\n\n@fox\nA fox."
local function open(label)
  W.PickMenu(UI.menuButton, label)
  local text, at = I.box:GetText(), I.box:GetEditBox():GetCursorPosition()
  return text:sub(1, at):match("[^\n]*$"), text:sub(at + 1, at + 1)
end
local function goTo(text)
  for i, row in ipairs(P:State().rows) do if row.text == text then P:JumpTo(i) end end
end

local ok, id = ns.Own.Save("Two Tales", SOURCE)
T.ok(ok, "saved")
UI:Show()

-- an own story
P:Load(id)
local line, after = open(C.editInWrite)
T.eq(I.frame:IsShown(), true, "Write opens")
T.eq(I.editingId, id, "with the story")
T.eq(line .. "|" .. after, "Come close, friends.|\n", "at the first line, at its end")
T.eq(UI:IsShown(), false, "in the place of the prompter")
UI:Show()
goTo("Which one?")
T.eq(open(C.editInWrite), "Which one?", "notes, animations and empty lines are counted")
P:Skip()
T.ok(P:State().choice ~= nil, "at the question")
T.eq(open(C.editInWrite), "? Which tale?", "a question")
P:Choose(1)
P:Skip()
T.eq(open(C.editInWrite), "It still rings.", "a line in a section")
P:Skip()
T.ok(P:State().finished, "finished")
open(C.editInWrite)
T.eq(I.editingId, id, "the end has no line, but Write opens")

-- the line itself is rewritten: the teller goes on from it
P:Restart()
goTo("Which one?")
open(C.editInWrite)
I.box:SetText((SOURCE:gsub("Which one%?", "Which one, then?")))
W.Click(I.saveButton)
T.eq(P:State().storyId, id, "still loaded")
T.eq(P:State().line.text, "Which one, then?", "the new words are next")
T.eq(UI.statusText:GetText(), C.resumeUpdated:format(P:State().pos), "and the status says so")

-- a rewritten line and a new one: the place cannot be known
ns.Own.Save("Two Tales", (SOURCE:gsub("Which one%?", "Before.\nWell?")), id)
T.eq(P:State().index, P:State().firstSendable, "starts over")

-- a bundled story
local before = #ns.Own.List()
P:Load("b:hogger")
P:Skip()
P:Skip()
local want = P:State().line
local count = #W.calls
line = open(C.makeCopy)
T.eq(#ns.Own.List(), before + 1, "one copy")
T.ok(ns.Own.IsOwnId(I.editingId), "Write holds the copy")
T.eq(P:State().storyId, "b:hogger", "the telling goes on with the original")
T.ok(want.kind == "anim" or line:find(want.text, 1, true) ~= nil, "at the same line: " .. line)
T.eq(#W.calls, count, "nothing is sent")

-- every line of every bundled story is found in its copy
for bid, story in pairs(ns.Library) do
  if bid:find("^b:") then
    local result = ns.Parse.Run(ns.Parse.Serialize(story, {}))
    for name, node in pairs(story.nodes) do
      local section = name == story.start and "main" or name
      for src, l in ipairs(node.lines) do
        local at = ns.Parse.LineOf(result, section, src)
        local found
        for _, it in ipairs(result.items) do if it.line == at then found = it end end
        if not found or found.kind ~= l.kind or (l.text and found.text ~= l.text) then T.ok(false, bid .. " " .. name .. " " .. src) end
      end
    end
  end
end
T.eq(ns.Parse.LineOf(ns.Parse.Run("a"), "main", 2), nil, "no such line")

-- no story
local real = P.State
P.State = function() return { storyId = nil } end
local item = W.OpenMenu(UI.menuButton)[3]
T.eq(item.enabled, false, "grey without a story")
P.State = real
