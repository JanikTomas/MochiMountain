-- Battle pass: season config + deterministic 50-tier reward table.
-- Free track is deliberately sparse; premium track carries the gems, luck
-- potions, an equip slot, and the exclusive Mochi at tier 50.

local AssetIds = require(script.Parent.AssetIds)

local BattlePass = {
	SeasonId = "S1",
	MaxTier = 50,
	BaseXpPerTier = 100,
	XpGrowthPerTier = 20,
	XpPerHatch = 5,
	XpPerRebirth = 500,
	XpPerDailyClaim = 50,
	PremiumPassId = AssetIds.Products.BattlePass,
	PremiumMochiId = "mochi_creator",
}

-- Cumulative XP required to reach `tier` (linear growth per tier).
function BattlePass.XpForTier(tier)
	if tier <= 0 then
		return 0
	end
	return BattlePass.BaseXpPerTier * tier + BattlePass.XpGrowthPerTier * tier * (tier - 1) / 2
end

BattlePass.Tiers = {}
for tier = 1, BattlePass.MaxTier do
	local free, premium
	if tier % 10 == 0 then
		free = { Dough = 5000 * (tier / 10) }
		premium = { Gems = 250 * (tier / 10) }
	elseif tier % 5 == 0 then
		free = { Dough = 2000 * (tier / 5) }
		premium = { Gems = 100 * (tier / 5), LuckPotions = 1 }
	else
		free = { Dough = 500 * tier }
		premium = { Gems = 40 * tier }
	end
	BattlePass.Tiers[tier] = { Free = free, Premium = premium }
end

-- Curated milestone rewards.
BattlePass.Tiers[25].Premium = { Gems = 500, EquipSlots = 1 }
BattlePass.Tiers[50].Premium = { MochiId = BattlePass.PremiumMochiId }

return BattlePass
