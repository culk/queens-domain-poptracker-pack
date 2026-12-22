Archipelago:AddClearHandler("clear handler", OnClear)
Archipelago:AddItemHandler("item handler", OnItem)
Archipelago:AddLocationHandler("location handler", OnLocation)

Archipelago:AddSetReplyHandler("notify handler", OnNotify)
Archipelago:AddRetrievedHandler("notify launch handler", OnNotifyLaunch)

-- TODO:
-- Code watches for settings to show/hide portions of the item tracker layout
ScriptHost:AddWatchForCode("name", "option_that_updates", ToggleItems)

ScriptHost:AddOnFrameHandler("tracker_layout_update", UpdateLayout)