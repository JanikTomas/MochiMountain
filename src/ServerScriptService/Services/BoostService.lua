-- BoostService: tracks timed boosts per player (e.g. Luck potions).
-- Boosts live in the profile so they persist across server hops within their expiry.

local DataService = require(script.Parent.DataService)

local BoostService = {}

-- Adds a boost. If the same type is already active, we stack duration and keep
-- the higher multiplier.
function BoostService:AddBoost(profile, boostType, multiplier, durationSeconds)
	local now = os.time()
	local existing = profile.Data.Boosts[boostType]
	if existing and existing.ExpiresAt > now then
		existing.Multiplier = math.max(existing.Multiplier, multiplier)
		existing.ExpiresAt = existing.ExpiresAt + durationSeconds
	else
		profile.Data.Boosts[boostType] = { Multiplier = multiplier, ExpiresAt = now + durationSeconds }
	end
end

-- Returns the active multiplier, or nil if no boost of that type is active.
function BoostService:GetBoostMultiplier(profile, boostType)
	local boost = profile.Data.Boosts[boostType]
	if not boost then
		return nil
	end
	if boost.ExpiresAt <= os.time() then
		profile.Data.Boosts[boostType] = nil
		return nil
	end
	return boost.Multiplier
end

function BoostService:GetActiveBoosts(profile)
	local now = os.time()
	local active = {}
	for boostType, boost in pairs(profile.Data.Boosts) do
		if boost.ExpiresAt > now then
			active[boostType] = boost
		end
	end
	return active
end

function BoostService:PruneExpired(profile)
	local now = os.time()
	for boostType, boost in pairs(profile.Data.Boosts) do
		if boost.ExpiresAt <= now then
			profile.Data.Boosts[boostType] = nil
		end
	end
end

return BoostService
