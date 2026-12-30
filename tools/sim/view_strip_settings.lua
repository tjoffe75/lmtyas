-- The strip over Settings, which shows how see-through the prompter is, and a line in its text size.
ns.LibraryUI:DoTell("b:hogger")
ns.Style.SetOpacity(0.7)
ns.Style.SetTextSize("large")
ns.SlashHandlers.settings()
check("only Settings is open", LMTYASSettingsFrame:IsVisible() and not LMTYASMainFrame:IsVisible())
check("the strip is there", ns.Strip.frame:IsVisible())
