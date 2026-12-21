-- Zone progression. Each zone gates its egg behind a dough cost wall that is
-- intended to take roughly 2x longer than the previous zone.

local Zones = {
	[1] = { Name = "Meadow",           Egg = "Basic",     UnlockCost = 0 },
	[2] = { Name = "Candy Cliffs",     Egg = "Candy",     UnlockCost = 1000 },
	[3] = { Name = "Frost Peak",       Egg = "Frost",     UnlockCost = 10000 },
	[4] = { Name = "Lava Lagoon",      Egg = "Lava",      UnlockCost = 100000 },
	[5] = { Name = "Cloud Garden",     Egg = "Cloud",     UnlockCost = 1000000 },
	[6] = { Name = "Crystal Caverns",  Egg = "Crystal",   UnlockCost = 10000000 },
	[7] = { Name = "Starlight Summit", Egg = "Starlight", UnlockCost = 100000000 },
	[8] = { Name = "Mochi Nebula",     Egg = "Nebula",    UnlockCost = 1000000000 },
}

Zones.Get = function(zoneIndex)
	return Zones[zoneIndex]
end

Zones.GetUnlockedIndex = function(dough)
	local highest = 1
	for index, zone in ipairs(Zones) do
		if dough >= zone.UnlockCost then
			highest = index
		end
	end
	return highest
end

return Zones
