-- Shared tuning constants. These live in ReplicatedStorage so both the client
-- (for odds disclosure UI) and server (for authoritative rolls) read the same numbers.

local Constants = {}

Constants.RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }

-- Multiplier applied to click/passive income for a Mochi of each rarity.
Constants.RARITY_MULTIPLIERS = {
	Common = 1,
	Uncommon = 1.5,
	Rare = 3,
	Epic = 6,
	Legendary = 15,
	Mythic = 40,
	Secret = 100,
}

-- Variant multipliers multiply a Mochi's power on top of its rarity.
Constants.VARIANT_MULTIPLIERS = {
	Normal = 1,
	Shiny = 2,
	Golden = 5,
}

Constants.SHINY_CHANCE = 0.01   -- 1 / 100
Constants.GOLDEN_CHANCE = 0.001 -- 1 / 1000

-- Hard cap on total luck multiplier (protects the rarity economy).
Constants.MAX_LUCK_MULTIPLIER = 10

-- Equip slots: base count, and how many the "+3 Equip Slots" pass grants.
Constants.STARTING_EQUIP_SLOTS = 3
Constants.EQUIP_SLOTS_FROM_PASS = 3

-- Offline earnings are capped so people can't farm forever away from the game.
Constants.OFFLINE_EARNINGS_CAP_HOURS = 8
Constants.OFFLINE_EARNINGS_EFFICIENCY = 0.5

-- Rebirth multiplier: 1 + 0.5 * rebirths.
Constants.REBIRTH_MULTIPLIER_PER = 0.5

-- Pity timer: force a Legendary-or-better after this many non-Legendary hatches.
Constants.LEGENDARY_PITY_THRESHOLD = 200

return Constants
