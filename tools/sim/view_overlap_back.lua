-- A question stands in front of the main window.
ns.LibraryUI:Open()
ns.Util.Ask("LMTYAS_DELETE", "Delete \"A tale\"?", nil, { id = "none" })
check("the question is asked", StaticPopup_Visible("LMTYAS_DELETE") ~= nil)
