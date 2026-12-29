-- Help was closed once: the way back is a button that looks like one.
ns.Import:Open()
paste("Come close, friends.")
ns.WriteHelp.SetOpen(false)
check("closed", not LMTYASWriteHelpFrame:IsVisible())
ns.WriteHelp.button:Click()
check("the button opens it", LMTYASWriteHelpFrame:IsVisible())
ns.WriteHelp.button:Click()
