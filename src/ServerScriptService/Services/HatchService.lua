-- HatchService: server-authoritative RNG rolls. The client only sends an intent
-- ("hatch this egg"); the outcome is rolled here and sent back for the animation.
-- The animation is theater — the result is already decided.

local HttpService = game:GetService("HttpService")

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local BoostService = require(script.Parent.BoostService)
local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Eggs = require(game.ReplicatedStorage.Shared.Config.Eggs)
local Mochis = require(game.ReplicatedStorage.Shared.Config.Mochis)

local HatchService = {}

local rng = Random.new()

-- Weighted roll. Luck scales only the non-Common weights, so Common odds shrink
-- as luck rises while the relative ordering of rarer tiers is preserved.
function HatchService.RollRarity(weights, luckMultiplier)
	local adjusted = {}
	local total = 0
	for rarity, weight in pairs(weights) do
		local mult = (rarity ~= "Common") and (luckMultiplier or 1) or 1
		adjusted[rarity] = weight * mult
		total = total + adjusted[rarity]
	end

	local roll = rng:NextNumber() * total
	for rarity, weight in pairs(adjusted) do
		roll = roll - weight
		if roll <= 0 then
			return rarity
		end
	end
	return "Common"
end

-- Variant roll: Golden is rarer than Shiny, checked first.
function HatchService.RollVariant()
	local roll = rng:NextNumber()
	if roll < Constants.GOLDEN_CHANCE then
		return "Golden"
	elseif roll < Constants.SHINY_CHANCE then
		return "Shiny"
	end
	return "Normal"
end

-- Pity timer: after enough non-Legendary rolls, force Legendary-or-better.
local function applyPity(rarity, profile)
	local counters = profile.Data.PityCounters
	if rarity == "Legendary" or rarity == "Mythic" or rarity == "Secret" then
		counters.Legendary = 0
		return rarity
	end
	counters.Legendary = (counters.Legendary or 0) + 1
	if counters.Legendary >= Constants.LEGENDARY_PITY_THRESHOLD then
		counters.Legendary = 0
		return "Legendary"
	end
	return rarity
end

local function enforceFloor(rarity, guaranteedFloor)
	if not guaranteedFloor then
		return rarity
	end
	local order = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6, Secret = 7 }
	if (order[rarity] or 1) < (order[guaranteedFloor] or 1) then
		return guaranteedFloor
	end
	return rarity
end

-- Grants a Mochi into the profile and returns its unique id. Auto-equips if a slot is free.
function HatchService:GrantMochi(profile, mochiId, variant)
	local uuid = HttpService:GenerateGUID(false)
	profile.Data.Mochis[uuid] = {
		Id = mochiId,
		Variant = variant,
		Level = 1,
		Locked = false,
	}
	profile.Data.Index[mochiId] = true
	profile.Data.Stats.TotalHatched = (profile.Data.Stats.TotalHatched or 0) + 1

	local maxSlots = Constants.STARTING_EQUIP_SLOTS
	if profile.Data.Passes and profile.Data.Passes["EquipSlots"] then
		maxSlots = maxSlots + Constants.EQUIP_SLOTS_FROM_PASS
	end
	if #profile.Data.Equipped < maxSlots then
		table.insert(profile.Data.Equipped, uuid)
	end

	return uuid
end

-- Hatches `amount` eggs of `eggId` for the player. Returns an array of results
-- or nil if the player can't afford it / the egg is invalid.
function HatchService:Hatch(player, eggId, amount)
	local profile = DataService.GetProfile(player)
	if not profile then
		return nil
	end

	local egg = Eggs.Get(eggId)
	if not egg then
		return nil
	end

	amount = math.clamp(amount or 1, 1, 50)
	local cost = egg.Cost * amount
	if not EconomyService:CanAfford(player, egg.Currency, cost) then
		return nil
	end
	EconomyService:Remove(player, egg.Currency, cost)

	local luck = BoostService:GetBoostMultiplier(profile, "Luck") or 1
	luck = math.min(luck, Constants.MAX_LUCK_MULTIPLIER)

	local results = {}
	for _ = 1, amount do
		local rarity = HatchService.RollRarity(egg.Weights, luck)
		rarity = enforceFloor(rarity, egg.GuaranteedFloor)
		rarity = applyPity(rarity, profile)

		local variant = HatchService.RollVariant()
		local mochiId = Mochis.PickRandom(rarity, rng)
		local uuid = HatchService:GrantMochi(profile, mochiId, variant)

		table.insert(results, {
			MochiId = mochiId,
			Rarity = rarity,
			Variant = variant,
			Uuid = uuid,
		})
	end

	return results
end

-- Guaranteed-rarity hatch (used by the tutorial's scripted first hatch).
function HatchService:HatchGuaranteed(player, rarity, variant)
	local profile = DataService.GetProfile(player)
	if not profile then
		return nil
	end
	rarity = rarity or "Rare"
	variant = variant or "Normal"
	local mochiId = Mochis.PickRandom(rarity, rng)
	local uuid = HatchService:GrantMochi(profile, mochiId, variant)
	return { MochiId = mochiId, Rarity = rarity, Variant = variant, Uuid = uuid }
end

return HatchService
