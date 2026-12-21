-- BattlePassService: season XP, tier progression, and reward claims.
-- XP is granted server-side from hatch/rebirth/daily-claim events. Reward claims
-- are validated here (tier must be reached; premium requires the pass; no double claims).

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local BoostService = require(script.Parent.BoostService)
local HatchService = require(script.Parent.HatchService)
local BattlePass = require(game.ReplicatedStorage.Shared.Config.BattlePass)

local BattlePassService = {}

function BattlePassService:EnsureState(profile)
	local bp = profile.Data.BattlePass
	if not bp then
		bp = { Xp = 0, ClaimedFree = {}, ClaimedPremium = {} }
		profile.Data.BattlePass = bp
	end
	return bp
end

function BattlePassService:GetTier(profile)
	local bp = BattlePassService:EnsureState(profile)
	local tier = 0
	for t = 1, BattlePass.MaxTier do
		if bp.Xp >= BattlePass.XpForTier(t) then
			tier = t
		end
	end
	return tier
end

function BattlePassService:GetProgress(profile)
	local bp = BattlePassService:EnsureState(profile)
	local tier = BattlePassService:GetTier(profile)
	if tier >= BattlePass.MaxTier then
		return { Tier = tier, XpInto = 0, XpNeeded = 0, Percent = 1 }
	end
	local current = BattlePass.XpForTier(tier)
	local nextCum = BattlePass.XpForTier(tier + 1)
	local xpInto = bp.Xp - current
	local xpNeeded = nextCum - current
	return { Tier = tier, XpInto = xpInto, XpNeeded = xpNeeded, Percent = math.clamp(xpInto / xpNeeded, 0, 1) }
end

function BattlePassService:AddXp(profile, amount)
	local bp = BattlePassService:EnsureState(profile)
	bp.Xp = bp.Xp + amount
end

function BattlePassService:Claim(player, tier, track)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false
	end
	local bp = BattlePassService:EnsureState(profile)

	if type(tier) ~= "number" or tier < 1 or tier > BattlePass.MaxTier then
		return false
	end
	if tier > BattlePassService:GetTier(profile) then
		return false
	end

	local rewards
	if track == "Free" then
		if bp.ClaimedFree[tier] then
			return false
		end
		rewards = BattlePass.Tiers[tier].Free
		bp.ClaimedFree[tier] = true
	elseif track == "Premium" then
		if not profile.Data.Passes["BattlePass"] then
			return false
		end
		if bp.ClaimedPremium[tier] then
			return false
		end
		rewards = BattlePass.Tiers[tier].Premium
		bp.ClaimedPremium[tier] = true
	else
		return false
	end

	BattlePassService:GrantRewards(player, profile, rewards)
	return true
end

function BattlePassService:GrantRewards(player, profile, rewards)
	for key, value in pairs(rewards) do
		if key == "Dough" then
			EconomyService:Add(player, "Dough", value)
		elseif key == "Gems" then
			EconomyService:Add(player, "Gems", value)
		elseif key == "LuckPotions" then
			for _ = 1, value do
				BoostService:AddBoost(profile, "Luck", 5, 15 * 60)
			end
		elseif key == "EquipSlots" then
			profile.Data.BattlePassSlots = (profile.Data.BattlePassSlots or 0) + value
		elseif key == "MochiId" then
			HatchService:GrantMochi(profile, value, "Normal")
		end
	end
end

return BattlePassService
