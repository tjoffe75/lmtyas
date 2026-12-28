ns.Lists.AddTonight("b:hogger")
ns.Events:Fire("CAMPFIRE_REST", { x = 1, y = 1, map = 1 })
check("the box is open", LMTYASOfferFrame:IsShown())
