-- Egg tables. "Weights" are relative odds; they do not need to sum to 100.
-- Higher-tier eggs shift weight away from Common and toward Legendary+.
--
-- Roblox policy: any egg purchasable with Robux must disclose these odds in the
-- UI. The client reads this same table to render the drop-rate display.

local Eggs = {
	Basic = {
		Name = "Basic Egg",
		Cost = 10,
		Currency = "Dough",
		Zone = 1,
		Weights = { Common = 60, Uncommon = 25, Rare = 10, Epic = 4, Legendary = 0.9, Mythic = 0.099, Secret = 0.001 },
	},
	Candy = {
		Name = "Candy Egg",
		Cost = 250,
		Currency = "Dough",
		Zone = 2,
		Weights = { Common = 55, Uncommon = 27, Rare = 12, Epic = 4.9, Legendary = 1.0, Mythic = 0.099, Secret = 0.001 },
	},
	Frost = {
		Name = "Frost Egg",
		Cost = 2500,
		Currency = "Dough",
		Zone = 3,
		Weights = { Common = 50, Uncommon = 28, Rare = 14, Epic = 6, Legendary = 1.8, Mythic = 0.199, Secret = 0.001 },
	},
	Lava = {
		Name = "Lava Egg",
		Cost = 25000,
		Currency = "Dough",
		Zone = 4,
		Weights = { Common = 44, Uncommon = 30, Rare = 16, Epic = 7, Legendary = 2.8, Mythic = 0.199, Secret = 0.001 },
	},
	Cloud = {
		Name = "Cloud Egg",
		Cost = 250000,
		Currency = "Dough",
		Zone = 5,
		Weights = { Common = 38, Uncommon = 32, Rare = 18, Epic = 8, Legendary = 3.8, Mythic = 0.199, Secret = 0.001 },
	},
	Crystal = {
		Name = "Crystal Egg",
		Cost = 2500000,
		Currency = "Dough",
		Zone = 6,
		Weights = { Common = 32, Uncommon = 34, Rare = 20, Epic = 9, Legendary = 4.8, Mythic = 0.199, Secret = 0.001 },
	},
	Starlight = {
		Name = "Starlight Egg",
		Cost = 25000000,
		Currency = "Dough",
		Zone = 7,
		Weights = { Common = 26, Uncommon = 34, Rare = 22, Epic = 11, Legendary = 6.7, Mythic = 0.299, Secret = 0.001 },
	},
	Nebula = {
		Name = "Nebula Egg",
		Cost = 250000000,
		Currency = "Dough",
		Zone = 8,
		Weights = { Common = 20, Uncommon = 34, Rare = 24, Epic = 13, Legendary = 8.6, Mythic = 0.399, Secret = 0.001 },
	},

	-- Premium eggs (Gem currency). GuaranteedFloor means the roll can never land below it.
	MythicEgg = {
		Name = "Mythic Egg",
		Cost = 1200,
		Currency = "Gems",
		Zone = 0,
		GuaranteedFloor = "Mythic",
		Weights = { Mythic = 99, Secret = 1 },
	},
	SecretEgg = {
		Name = "Secret Egg",
		Cost = 6000,
		Currency = "Gems",
		Zone = 0,
		GuaranteedFloor = "Secret",
		Weights = { Mythic = 90, Secret = 10 },
	},
}

Eggs.Get = function(eggId)
	return Eggs[eggId]
end

return Eggs
