saveTwo()
ns.Own.Save("The Third", "One line.")
ns.CopyText:ShowAll()
local text = copiedText()
LMTYASCopyTextFrame:Hide()
local _, lantern = own("The Lantern of Åsa")
ns.Own.Delete(lantern)
local _, third = own("The Third")
ns.Own.Save("The Third", "One changed line.", third)
paste(text)
local result = {}
for i, item in ipairs(ns.Import.plan or {}) do result[i] = item.title .. "=" .. item.result end
table.sort(result)
check("the list has the right results", table.concat(result, "; ") == "The Lantern of Åsa=new; The Third=renamed; [Story] A tricky title=here")
ns.Import.saveButton:Click()
check("the deleted story is back", own("The Lantern of Åsa") ~= nil and own("The Lantern of Åsa").source == LANTERN)
check("the changed story is untouched", own("The Third").source == "One changed line.")
check("four stories are saved", ns.Own.Count() == 4)
paste(text)
local again = 0
for _, item in ipairs(ns.Import.plan or {}) do if item.saveAs then again = again + 1 end end
check("a second paste has nothing new", ns.Import.plan ~= nil and again == 0)
