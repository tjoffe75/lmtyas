local _, ns = ...
local Copy = ns.Copy
local Import = ns.Import
local frame = Import.frame

-- The preview in Write: one row for each line, with its problems, or for each story of a backup.

local LINE_W, BADGE_W = 34, 58
local ROW_MIN, ROW_VPAD, MSG_H = 18, 6, 13
local GRAY, RED, ORANGE = GRAY_FONT_COLOR, RED_FONT_COLOR, ORANGE_FONT_COLOR

-- Hidden FontString that measures wrapped row text for the extent calculator.
local measure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
measure:SetWordWrap(true)
measure:Hide()
local measureSmall = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
measureSmall:SetWordWrap(true)
measureSmall:Hide()

-- The problems of one preview row, one below the other.
local function messages(el)
  local lines = {}
  for _, m in ipairs(el.msgs) do lines[#lines + 1] = m.msg end
  return table.concat(lines, "\n")
end

local function textWidth()
  return math.max(60, (Import.preview:GetWidth() or 300) - LINE_W - BADGE_W - 12)
end

local setColor = ns.Util.SetColor

-- What the preview shows of an item, before it is made plain.
local ITEM_TEXT = {
  section = function(it) return "@" .. tostring(it.label or it.text or "") end,
  option = function(it) return tostring(it.label or it.text or "") .. "  -> @" .. tostring(it.target or "") end,
  ["goto"] = function(it) return "-> @" .. tostring(it.target or "") end,
  anim = function(it) return ns.Story.ANIM_NAMES[it.token] or tostring(it.token or "") end,
}

local function previewRow(it)
  local S = ns.Story
  local text = ITEM_TEXT[it.kind] and ITEM_TEXT[it.kind](it) or it.text or ""
  local badge = it.kind == "variant" and Copy.badgeVariant or tostring(it.kind or "body"):upper()
  local el = { line = it.line, kind = it.kind, badge = badge, msgs = {}, parts = it.parts, text = S.Sanitize(text) }
  if S.IsSpoken(it.kind) then
    local parts = it.parts or 1
    el.flagLevel, el.flag = S.ByteFlag({ kind = it.kind, split = parts > 1, part = 1, parts = parts }, el.text)
  end
  return el
end

-- Of a line and its [Race] lines, the one that this teller tells is marked and the others are dim.
-- Give it every row in order, and settle() after the last one.
local function voiceMarker()
  local voice = ns.Voice.Context()
  local base, told, rank
  local function settle()
    if told and told ~= base then told.flag, told.flagLevel, base.dim = Copy.importYou, "you", true end
    base, told, rank = nil, nil, 0
  end
  local function see(it, el)
    if ns.Story.IsSpoken(it.kind) then
      settle()
      base, told = el, el
    elseif it.kind == "variant" and base then
      el.text = ns.Style.GOLD_CODE .. it.who .. ":|r" .. el.text:sub(#it.who + 2)
      el.dim = true
      for _, key in ipairs(it.keys) do
        local r = key == voice.race and 2 or key == voice.faction and 1 or 0
        if r > rank then
          told.dim = true
          told, rank, el.dim = el, r, false
        end
      end
    end
  end
  return see, settle
end

-- Pure: turns a Parse.Run result into preview elements: what concerns the whole story, then one for
-- each item with its problems. Every string is sanitized.
function Import:BuildPreview(result)
  local out, byLine = {}, {}
  local function problem(kind, m)
    out[#out + 1] = { line = m.line ~= 0 and m.line or nil, kind = kind, msgs = {}, text = ns.Story.Sanitize(m.msg),
      badge = kind == "error" and Copy.badgeError or Copy.badgeWarning }
  end
  local found = { { "error", result.errors }, { "warning", result.warnings } }
  for _, f in ipairs(found) do
    for _, m in ipairs(f[2]) do if m.line == 0 then problem(f[1], m) end end
  end
  local see, settle = voiceMarker()
  for _, it in ipairs(result.items) do
    if it.line ~= 0 then
      local el = previewRow(it)
      see(it, el)
      out[#out + 1] = el
      byLine[it.line] = el
    end
  end
  settle()
  for _, f in ipairs(found) do
    for _, m in ipairs(f[2]) do
      local el = byLine[m.line]
      if m.line ~= 0 and not el then
        problem(f[1], m)
      elseif el and el.kind ~= "error" then -- an error row is its own message
        el.msgs[#el.msgs + 1] = { sev = f[1], msg = ns.Story.Sanitize(m.msg) }
      end
    end
  end
  return out
end

local TEXT_X = LINE_W + BADGE_W + 8

local function buildRow(row)
  row.lmtyasInit = true
  row.Num = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  row.Num:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -4)
  row.Num:SetWidth(LINE_W)
  row.Num:SetJustifyH("RIGHT")
  row.Badge = ns.Style.Text(row, "GameFontNormalSmall", { width = BADGE_W })
  row.Badge:SetPoint("TOPLEFT", row, "TOPLEFT", LINE_W + 4, -4)
  row.Text = ns.Style.Text(row, "GameFontHighlight", { wrap = true })
  row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", TEXT_X, -4)
  row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
  row.Text:SetJustifyV("TOP")
  row.Flag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.Flag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
  row.Flag:SetJustifyH("RIGHT")
  row.Msg = ns.Style.Text(row, "GameFontHighlightSmall", { wrap = true })
  row.Msg:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", TEXT_X, 2)
  row.Msg:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
  ns.Style.HoverWash(row)
end

local TEXT_COLORS = { error = RED, warning = ORANGE, note = ns.Style.NOTE_COLOR, section = GRAY, choice = GRAY }

local function textColor(el)
  if el.dim then return ns.Style.DIM_COLOR end
  return TEXT_COLORS[el.kind] or HIGHLIGHT_FONT_COLOR
end

local function messageColor(el)
  for _, m in ipairs(el.msgs) do
    if m.sev == "error" then return RED end
  end
  return ORANGE
end

Import.view:SetElementInitializer("Button", function(row, el)
  if not row.lmtyasInit then buildRow(row) end
  row.Num:SetText(el.line and tostring(el.line) or "")
  setColor(row.Num, GRAY)
  row.Badge:SetText(el.badge)
  setColor(row.Badge, el.kind == "error" and RED or ns.Style.BADGE_COLORS[el.kind] or NORMAL_FONT_COLOR)
  row.Text:SetText(el.text)
  setColor(row.Text, textColor(el))
  row.Flag:SetText(el.flag or "")
  setColor(row.Flag, el.flagLevel == "you" and NORMAL_FONT_COLOR or el.flagLevel == "warn" and ORANGE or RED)
  row.Msg:SetText(messages(el))
  setColor(row.Msg, el.msgColor or messageColor(el))
end)

local function rowHeight(_, el)
  measure:SetWidth(textWidth())
  measure:SetText(el.text or "")
  local h = math.max(ROW_MIN, (measure:GetStringHeight() or 0) + ROW_VPAD)
  if #el.msgs > 0 then
    measureSmall:SetWidth(textWidth())
    measureSmall:SetText(messages(el))
    h = h + math.max(#el.msgs * MSG_H, measureSmall:GetStringHeight() or 0)
  end
  if el.flag and #el.msgs == 0 then h = h + MSG_H end
  return h
end
Import.view:SetElementExtentCalculator(rowHeight)
-- In a window of another width the preview wraps in other places, also while it is being dragged.
frame:HookScript("OnSizeChanged", function()
  if frame:IsShown() then ns.Style.FitRows(Import.preview, rowHeight) end
end)

local PLAN_TEXT = { new = "planNew", renamed = "planRenamedFmt", here = "planHere", broken = "planBroken", full = "planFull" }

-- One preview row for each story in a backup, with what Save will do with it.
function Import:PlanRows(plan)
  local rows = {}
  for i, item in ipairs(plan) do
    rows[i] = {
      line = i, kind = "story", badge = Copy.badgeStory, text = item.title,
      msgs = { { msg = Copy[PLAN_TEXT[item.result]]:format(item.saveAs) } },
      msgColor = item.result == "broken" and ORANGE or item.saveAs and HIGHLIGHT_FONT_COLOR or GRAY,
    }
  end
  return rows
end
