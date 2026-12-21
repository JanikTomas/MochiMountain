-- EconomyService: the single authority for adding/removing dough and gems.
-- Every income path (click, passive, offline, purchases) funnels through here so
-- validation, clamping, and multiplier math live in one place.

local DataService = require(script.Parent.DataService)
local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Mochis = require(game.ReplicatedStorage.Shared.Config.Mochis)

local EconomyService = {}

local function getProfile(player)
	return DataService.GetProfile(player)
end

-- -- Read / write currency ----------------------------------------------------

function EconomyService:Get(player, currency)
	local profile = getProfile(player)
	if not profile then
		return 0
	end
	return profile.Data[currency] or 0
end

function EconomyService:Add(player, currency, amount)
	local profile = getProfile(player)
	if not profile then
		return false
	end
	amount = math.floor(amount)
	if amount <= 0 then
		return false
	end
	profile.Data[currency] = (profile.Data[currency] or 0) + amount
	return true
end

function EconomyService:Remove(player, currency, amount)
	local profile = getProfile(player)
	if not profile then
		return false
	end
	amount = math.floor(amount)
	local current = profile.Data[currency] or 0
	if current < amount then
		return false
	end
	profile.Data[currency] = current - amount
	return true
end

function EconomyService:CanAfford(player, currency, amount)
	local profile = getProfile(player)
	if not profile then
		return false
	end
	return (profile.Data[currency] or 0) >= amount
end

-- -- Multipliers -------------------------------------------------------------

function EconomyService:GetRebirthMultiplier(profile)
	return 1 + Constants.REBIRTH_MULTIPLIER_PER * (profile.Data.Rebirths or 0)
end

function EconomyService:GetPassMultiplier(profile)
	local mult = 1
	if profile.Data.Passes and profile.Data.Passes["2xDough"] then
		mult = mult * 2
	end
	if profile.Data.Passes and profile.Data.Passes["VIP"] then
		mult = mult * 1.25
	end
	return mult
end

-- Total equipped power = sum of each equipped Mochi's Power * variant * level bonus.
function EconomyService:GetEquippedPower(profile)
	local total = 0
	for _, uuid in ipairs(profile.Data.Equipped or {}) do
		local mochi = profile.Data.Mochis[uuid]
		if mochi then
			local def = Mochis.Get(mochi.Id)
			if def then
				local variantMult = Constants.VARIANT_MULTIPLIERS[mochi.Variant] or 1
				local levelMult = 1 + 0.1 * ((mochi.Level or 1) - 1)
				total = total + def.Power * variantMult * levelMult
			end
		end
	end
	return total
end

function EconomyService:GetClickValue(player)
	local profile = getProfile(player)
	if not profile then
		return 1
	end
	local equip = EconomyService:GetEquippedPower(profile)
	local rebirth = EconomyService:GetRebirthMultiplier(profile)
	local pass = EconomyService:GetPassMultiplier(profile)
	return math.max(equip, 1) * rebirth * pass
end

-- Passive dough per second from equipped Mochis (before offline efficiency).
function EconomyService:GetPassivePerSecond(player)
	local profile = getProfile(player)
	if not profile then
		return 0
	end
	local total = 0
	for _, uuid in ipairs(profile.Data.Equipped or {}) do
		local mochi = profile.Data.Mochis[uuid]
		if mochi then
			local def = Mochis.Get(mochi.Id)
			if def then
				local variantMult = Constants.VARIANT_MULTIPLIERS[mochi.Variant] or 1
				total = total + (def.Passive or 0) * variantMult
			end
		end
	end
	return total * EconomyService:GetRebirthMultiplier(profile) * EconomyService:GetPassMultiplier(profile)
end

-- -- Offline earnings --------------------------------------------------------

function EconomyService:GrantOfflineEarnings(player)
	local profile = getProfile(player)
	if not profile then
		return 0
	end
	local lastSeen = profile.Data.Stats.LastSeen or os.time()
	local elapsed = math.clamp(os.time() - lastSeen, 0, Constants.OFFLINE_EARNINGS_CAP_HOURS * 3600)
	local perSecond = EconomyService:GetPassivePerSecond(player)
	local earnings = math.floor(perSecond * elapsed * Constants.OFFLINE_EARNINGS_EFFICIENCY)
	if earnings > 0 then
		EconomyService:Add(player, "Dough", earnings)
	end
	-- Reset LastSeen so offline earnings can only be claimed once per absence.
	profile.Data.Stats.LastSeen = os.time()
	return earnings
end

return EconomyService
