local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, C = ns.Player, ns.UI, ns.Copy

ns.Story.Register({
  id = "t:ui_branch", schema = 1, rev = 1, title = "UI Branch", start = "main",
  nodes = {
    main = {
      lines = { { kind = "say", text = "m1" }, { kind = "say", text = "m2" } },
      choice = { prompt = "Which tale?", options = {
        { label = "The drowned bell", target = "a" },
        { label = "The red fox", target = "b" },
      } },
    },
    a = { lines = { { kind = "say", text = "A bell rings." } } },
    b = { lines = { { kind = "emote", text = "grins." } } },
  },
})

local function elements() return UI.list._dp.elements end
local function optionCount()
  local n = 0
  for _, e in ipairs(elements()) do if e.option then n = n + 1 end end
  return n
end
local function hasText(text)
  for _, row in ipairs(P:State().rows) do
    if row.text == text then return true end
  end
  return false
end
local function lastSendEnabled() return UI.sendButton:IsEnabled() end

UI:Show()
T.ok(P:Load("t:ui_branch"), "load ui_branch")
P:Next(); P:Next()
local st = P:State()
T.ok(st.choice ~= nil, "choice pending")

-- ===== Task 1: rows =====
T.eq(#elements(), #st.rows + 2, "rows plus two option elements")
local e1, e2 = elements()[#st.rows + 1], elements()[#st.rows + 2]
T.eq(e1.option, 1, "first option element")
T.eq(e2.option, 2, "second option element")
T.eq(e1.index, st.choice.index, "option element carries the choice index")

local inited = WowStub.InitRows(UI.list)
T.eq(inited[#st.rows + 1].Text:GetText(), "The drowned bell", "option 1 text")
T.eq(inited[#st.rows + 1].Num:GetText(), "1", "option 1 number")
T.eq(inited[#st.rows + 2].Text:GetText(), "The red fox", "option 2 text")
local crow = inited[st.choice.index]
T.eq(crow.Num:GetText(), "", "a choice is not a line and has no number")
T.eq(crow.Highlight:IsShown(), false, "the question is not lit")
T.eq(inited[#st.rows + 1].Highlight:IsShown(), true, "its options are")
T.eq(crow.Text:GetText(), "Which tale?", "choice row shows the prompt")
T.ok(crow.Text._color and crow.Text._color.b == HIGHLIGHT_FONT_COLOR.b, "the question to ask is white")
T.eq(crow.Text._fontObject, ns.Style.fonts.current, "and as large as a line to say")
T.ok(crow.EditButton._shown ~= true or crow.EditButton:IsShown() == false, "choice row not editable")
T.ok(WowStub.Extent(UI.list, st.choice.index) >= UI.ROW_MIN, "choice extent measured")
T.ok(WowStub.Extent(UI.list, #st.rows + 1) >= UI.ROW_MIN, "option extent measured")

-- Click option 2 picks it and sends nothing
local calls = #WowStub.calls
WowStub.Click(inited[#st.rows + 2])
T.eq(#WowStub.calls, calls, "option click sends nothing")
T.eq(#P:State().picks, 1, "one pick recorded")
T.eq(P:State().picks[1], 2, "picked option 2")
T.ok(hasText("grins."), "chosen branch rows appear")
T.ok(not hasText("A bell rings."), "unchosen branch rows absent")
T.eq(optionCount(), 0, "no option elements after pick")
T.eq(#elements(), #P:State().rows, "element count equals rows after pick")

-- Resolved choice row
inited = WowStub.InitRows(UI.list)
local ci = P:State().rows[st.choice.index].node and st.choice.index
T.eq(inited[ci].Text:GetText(), "Which tale?  -> The red fox", "resolved row shows prompt and label")

-- Clicking the resolved row reopens it
WowStub.Click(inited[ci])
T.eq(#P:State().picks, 0, "click on resolved row unpicks")
T.eq(optionCount(), 2, "options back")
T.ok(not hasText("grins."), "abandoned rows removed")
T.eq(#WowStub.calls, calls, "still nothing sent")

-- Prev from the branch's first line unpicks as well
LMTYAS_Choose(2)
T.eq(optionCount(), 0, "picked again")
local r = P:Prev()
T.ok(r.ok, "prev from branch start ok")
T.eq(optionCount(), 2, "prev reopens choice and rebuilds provider")
T.eq(#elements(), #P:State().rows + 2, "element count rows + 2 after prev")

-- Stale-row check: same row count, different content
LMTYAS_Choose(1)
T.ok(hasText("A bell rings."), "branch a rows shown")
local found = false
for _, e in ipairs(elements()) do
  if e.row and e.row.text == "A bell rings." then found = true end
end
T.ok(found, "provider holds branch a (no stale rows)")

-- ===== Task 2: send state =====
P:Prev()
st = P:State()
T.ok(st.choice ~= nil, "pending again")
T.eq(UI.sendButton:GetText(), C.pickLabel, "send button reads Pick an option")
T.eq(lastSendEnabled(), false, "send disabled while pending")
T.eq(UI.counterText:GetText():sub(-1), "+", "counter has plus suffix")
T.eq(UI.statusText:GetText(), C.choiceStatus, "status asks to choose")
T.eq(UI.list._scrollTo.index, #elements(), "scrolled to last option element")

calls = #WowStub.calls
LMTYAS_SendNext()
T.eq(UI.statusText:GetText(), C.errors.choice_pending, "send while pending shows refusal")
T.eq(#WowStub.calls, calls, "refused send sends nothing")

LMTYAS_Choose(2)
T.eq(UI.sendButton:GetText(), C.sendLabel, "send label restored after pick")
T.eq(lastSendEnabled(), true, "send enabled after pick")
T.ok(UI.counterText:GetText():sub(-1) ~= "+", "no plus after pick")
T.eq(UI.statusText:GetText(), C.picked:format(2, "The red fox"), "picked status")

-- Linear story regression
P:Load("b:starter")
T.eq(optionCount(), 0, "linear story has no option elements")
T.eq(UI.sendButton:GetText(), C.sendLabel, "linear send label")
T.ok(UI.counterText:GetText():sub(-1) ~= "+", "linear counter has no plus")
T.eq(#elements(), #P:State().rows, "linear element count")
