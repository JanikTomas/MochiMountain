-- Mochi catalog. Each entry has:
--   Name    display name
--   Rarity  one of Constants.RARITIES
--   Power   multiplier to click income while equipped
--   Passive dough per second while equipped (before variant/rebirth/pass multipliers)

local Mochis = {}

-- Common
Mochis.mochi_fluffy   = { Name = "Fluffy",   Rarity = "Common",   Power = 1,   Passive = 0.5 }
Mochis.mochi_puff     = { Name = "Puff",     Rarity = "Common",   Power = 1,   Passive = 0.5 }
Mochis.mochi_blob     = { Name = "Blob",     Rarity = "Common",   Power = 1,   Passive = 0.5 }
Mochis.mochi_dumpling = { Name = "Dumpling", Rarity = "Common",   Power = 1,   Passive = 0.5 }
Mochis.mochi_jelly    = { Name = "Jelly",    Rarity = "Common",   Power = 1,   Passive = 0.5 }
Mochis.mochi_marsh    = { Name = "Marsh",    Rarity = "Common",   Power = 1,   Passive = 0.5 }

-- Uncommon
Mochis.mochi_berry    = { Name = "Berry",    Rarity = "Uncommon", Power = 1.5, Passive = 1 }
Mochis.mochi_cocoa    = { Name = "Cocoa",    Rarity = "Uncommon", Power = 1.5, Passive = 1 }
Mochis.mochi_matcha   = { Name = "Matcha",   Rarity = "Uncommon", Power = 1.5, Passive = 1 }
Mochis.mochi_lemon    = { Name = "Lemon",    Rarity = "Uncommon", Power = 1.5, Passive = 1 }
Mochis.mochi_taro     = { Name = "Taro",     Rarity = "Uncommon", Power = 1.5, Passive = 1 }

-- Rare
Mochis.mochi_sakura   = { Name = "Sakura",   Rarity = "Rare",     Power = 3,   Passive = 3 }
Mochis.mochi_mango    = { Name = "Mango",    Rarity = "Rare",     Power = 3,   Passive = 3 }
Mochis.mochi_blueberry= { Name = "Blueberry",Rarity = "Rare",     Power = 3,   Passive = 3 }
Mochis.mochi_honey    = { Name = "Honey",    Rarity = "Rare",     Power = 3,   Passive = 3 }
Mochis.mochi_mint     = { Name = "Mint",     Rarity = "Rare",     Power = 3,   Passive = 3 }

-- Epic
Mochis.mochi_galaxy   = { Name = "Galaxy",   Rarity = "Epic",     Power = 6,   Passive = 8 }
Mochis.mochi_phoenix  = { Name = "Phoenix",  Rarity = "Epic",     Power = 6,   Passive = 8 }
Mochis.mochi_crystal  = { Name = "Crystal",  Rarity = "Epic",     Power = 6,   Passive = 8 }
Mochis.mochi_aurora   = { Name = "Aurora",   Rarity = "Epic",     Power = 6,   Passive = 8 }

-- Legendary
Mochis.mochi_dragon   = { Name = "Dragon",   Rarity = "Legendary", Power = 15, Passive = 25 }
Mochis.mochi_titan    = { Name = "Titan",    Rarity = "Legendary", Power = 15, Passive = 25 }
Mochis.mochi_celestial= { Name = "Celestial",Rarity = "Legendary", Power = 15, Passive = 25 }

-- Mythic
Mochis.mochi_void     = { Name = "Void",     Rarity = "Mythic",   Power = 40, Passive = 80 }
Mochis.mochi_solar    = { Name = "Solar",    Rarity = "Mythic",   Power = 40, Passive = 80 }

-- Secret (whale bait: tiny odds, huge multiplier)
Mochis.mochi_omni     = { Name = "Omni",     Rarity = "Secret",   Power = 100, Passive = 250 }
Mochis.mochi_creator  = { Name = "Creator",  Rarity = "Secret",   Power = 100, Passive = 250 }

Mochis.Get = function(id)
	return Mochis[id]
end

-- Precompute a rarity -> { id, ... } lookup for fast random picks.
Mochis.ByRarity = {}
for id, def in pairs(Mochis) do
	if type(def) == "table" and def.Rarity then
		local list = Mochis.ByRarity[def.Rarity]
		if not list then
			list = {}
			Mochis.ByRarity[def.Rarity] = list
		end
		table.insert(list, id)
	end
end

Mochis.PickRandom = function(rarity, rng)
	local list = Mochis.ByRarity[rarity]
	if not list or #list == 0 then
		list = Mochis.ByRarity.Common or {}
	end
	if #list == 0 then
		return "mochi_fluffy"
	end
	return list[rng:NextInteger(1, #list)]
end

return Mochis
