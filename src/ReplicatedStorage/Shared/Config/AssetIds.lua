-- AssetIds: single source of truth for every Robux asset id. Replace the
-- placeholder 0 values with the real ids from the Creator Dashboard before
-- release — this is the ONLY file you need to touch for monetization wiring.

local AssetIds = {
	GamePasses = {
		["2xDough"]     = 0,
		["2xLuck"]      = 0,
		["TripleHatch"] = 0,
		["AutoHatch"]   = 0,
		["AutoClick"]   = 0,
		["EquipSlots"]  = 0,
		["VIP"]         = 0,
		["FastHatch"]   = 0,
		["Teleporter"]  = 0,
	},
	Products = {
		GemPack1     = 0,
		GemPack2     = 0,
		GemPack3     = 0,
		GemPack4     = 0,
		GemPack5     = 0,
		LuckPotion   = 0,
		StarterPack  = 0,
		OfflineBoost = 0,
		BattlePass   = 0,
	},
}

-- True once every asset id is set to something other than the placeholder 0.
function AssetIds.IsConfigured()
	for _, id in pairs(AssetIds.GamePasses) do
		if id == 0 then
			return false
		end
	end
	for _, id in pairs(AssetIds.Products) do
		if id == 0 then
			return false
		end
	end
	return true
end

return AssetIds
