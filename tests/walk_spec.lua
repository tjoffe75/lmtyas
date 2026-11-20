local _, ns = ...
local S = ns.Story

local function has(list, needle)
  for _, e in ipairs(list) do if e:find(needle, 1, true) then return true end end
  return false
end

local function mk(nodes, start)
  return { id = "t:g", schema = 1, rev = 1, title = "G", start = start or "main", nodes = nodes }
end

local function branching()
  return mk({
    main = {
      lines = { { kind = "say", text = "m1" }, { kind = "note", text = "n" }, { kind = "say", text = "m2" } },
      choice = { prompt = "Which tale?", options = { { label = "Alpha", target = "a" }, { label = "Beta", target = "b" } } },
    },
    a = { lines = { { kind = "say", text = "a1" } }, next = "fin" },
    b = { lines = { { kind = "emote", text = "b1" } }, next = "fin" },
    fin = { lines = { { kind = "anim", token = "BOW" } } },
  })
end

local function bad(story, needle, label)
  local ok, errs = S.Validate(story)
  T.eq(ok, false, label .. " rejected")
  T.ok(has(errs, needle), label .. " error mentions " .. needle)
end

-- ===== Validate =====
local okb, errb = S.Validate(branching())
T.ok(okb, "branching story validates")
T.eq(#errb, 0, "branching zero errors")

local g = branching(); g.nodes.main.choice.options[1].target = "zzz"
bad(g, "missing section", "option target missing")
g = branching(); g.nodes.a.next = "zzz"
bad(g, "missing section", "goto target missing")
g = branching(); g.nodes.main.choice.options = { { label = "Only", target = "a" } }
bad(g, "2-9 options", "one option")
g = branching()
local many = {}
for i = 1, 10 do many[i] = { label = "o" .. i, target = "a" } end
g.nodes.main.choice.options = many
bad(g, "2-9 options", "ten options")
g = branching(); g.nodes.main.choice.options[1].label = ""
bad(g, "label", "empty label")
g = branching(); g.nodes.main.choice.options[1].label = ("x"):rep(S.LABEL_MAX + 1)
bad(g, "label", "oversize label")
g = branching(); g.nodes.main.choice.options[1].label = "a|b"
bad(g, "label", "pipe label")
g = branching(); g.nodes.main.choice.prompt = "a|b"
bad(g, "prompt", "pipe prompt")
g = branching(); g.nodes.main.choice.prompt = ""
bad(g, "prompt", "empty prompt")
g = branching(); g.nodes.a.choice = { prompt = "p", options = { { label = "x", target = "b" }, { label = "y", target = "b" } } }
bad(g, "both", "choice and next")
bad(mk({
  main = { lines = { { kind = "say", text = "x" } }, next = "a" },
  a = { lines = {}, next = "b" },
  b = { lines = {}, next = "a" },
}), "cycle", "goto cycle")
bad(mk({ main = { lines = { { kind = "note", text = "n" } }, next = "a" }, a = { lines = { { kind = "note", text = "m" } } } }),
  "no sendable line", "no sendable reachable")
local nodes = { main = { lines = { { kind = "say", text = "x" } }, next = "n1" } }
for i = 1, S.MAX_NODES + 1 do nodes["n" .. i] = { lines = { { kind = "say", text = "x" } } } end
bad(mk(nodes), "too many sections", "too many nodes")
bad(mk({ main = { lines = { { kind = "say", text = "x" } } }, [5] = { lines = {} } }), "section", "non-string node name")

g = branching(); g.nodes.orphan = { lines = { { kind = "say", text = "o" } } }
local oko, _, warno = S.Validate(g)
T.ok(oko, "unreachable still valid")
T.ok(has(warno, "unreachable"), "unreachable warning")
g = branching(); g.nodes.a.next = nil
local okt, _, warnt = S.Validate(g)
T.ok(okt, "two terminals still valid")
T.ok(has(warnt, "ends without rejoining"), "ends without rejoining warning")

-- ===== Walk =====
local b = branching()
local rows, pendingRow, consumed = S.Walk(b, {})
T.eq(#rows, 4, "walk {} rows: 3 lines + choice")
T.eq(rows[4].kind, "choice", "last row is choice")
T.eq(rows[4].picked, nil, "choice unpicked")
T.eq(pendingRow, rows[4], "pending row returned")
T.eq(consumed, 0, "consumed 0")
T.eq(rows[4].text, "Which tale?", "choice text = prompt")
T.eq(rows[4].bytes, 0, "choice bytes 0")
T.eq(#rows[4].options, 2, "choice options")
T.eq(rows[4].options[2], "Beta", "option label")
T.eq(rows[1].node, "main", "line row node")

rows, pendingRow, consumed = S.Walk(b, { 2 })
T.eq(#rows, 6, "walk {2} rows")
T.eq(rows[4].picked, 2, "choice picked 2")
T.eq(rows[5].kind, "emote", "b rows after pick")
T.eq(rows[5].node, "b", "b node tag")
T.eq(rows[6].kind, "anim", "fin rows")
T.eq(pendingRow, nil, "no pending row")
T.eq(consumed, 1, "consumed 1")

rows, pendingRow, consumed = S.Walk(b, { 5 })
T.eq(#rows, 4, "out-of-range pick stops")
T.eq(consumed, 0, "out-of-range consumed 0")
T.ok(pendingRow ~= nil, "out-of-range pending")

-- cyclic walk terminates
local cyc = mk({
  main = { lines = { { kind = "say", text = "x" } }, next = "a" },
  a = { lines = { { kind = "say", text = "y" } }, next = "main" },
})
rows = S.Walk(cyc, {})
T.ok(#rows <= S.MAX_ROWS, "cyclic walk capped")

-- ===== Fingerprint =====
local st = ns.Library["b:starter"]
T.eq(S.GraphFingerprint(st), S.Fingerprint(S.LinearLines(st)), "linear graph fingerprint compat")
local f0 = S.GraphFingerprint(branching())
g = branching(); g.nodes.main.choice.options[1].label = "Alpha2"
T.ok(S.GraphFingerprint(g) ~= f0, "label changes fp")
g = branching(); g.nodes.main.choice.options[1].target = "b"
T.ok(S.GraphFingerprint(g) ~= f0, "target changes fp")
g = branching(); g.nodes.a.lines[1].text = "a1x"
T.ok(S.GraphFingerprint(g) ~= f0, "non-start line changes fp")
local reordered = mk({}, "main")
for _, name in ipairs({ "fin", "b", "a", "main" }) do reordered.nodes[name] = branching().nodes[name] end
T.eq(S.GraphFingerprint(reordered), f0, "fp independent of insertion order")

-- ===== Stats / playlist =====
local stats = S.Stats(branching())
T.eq(stats.branching, true, "stats branching")
T.eq(stats.sendable, 5, "stats sendable over all nodes")
T.eq(stats.nodes, 4, "stats nodes")
T.eq(S.Stats(st).branching, false, "starter not branching")
local pl = S.BuildPlaylist(st)
T.eq(pl[1].node, "main", "playlist rows carry node")
T.eq(S.IsAnimToken("BOW"), true, "IsAnimToken")
T.eq(S.KINDS.choice, nil, "choice not an authored kind")
local names = S.SortedNodeNames(branching())
T.eq(table.concat(names, ","), "a,b,fin,main", "sorted node names")

return T.failures()
