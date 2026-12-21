-- Main.server.lua: entry point. Wires the services together, connects remote
-- handlers, and runs the per-player passive income loop.
--
-- Rule #1 of this project: the server is authoritative for every currency and RNG
-- decision. Clients only send intents; every handler validates inputs and rate-limits.

local Players = game:GetService("Players")

local DataService = require(script.Parent.Services.DataService)
local EconomyService = require(script.Parent.Services.EconomyService)
local HatchService = require(script.Parent.Services.HatchService)
local BoostService = require(script.Parent.Services.BoostService)
local PurchaseService = require(script.Parent.Services.PurchaseService)
local TradeService = require(script.Parent.Services.TradeService)
local EventService = require(script.Parent.Services.EventService)
local BattlePassService = require(script.Parent.Services.BattlePassService)
local Analytics = require(script.Parent.Services.Analytics)
local Constants = require(game.ReplicatedStorage.Shared.Constants)
local BattlePass = require(game.ReplicatedStorage.Shared.Config.BattlePass)
local Remotes = require(game.ReplicatedStorage.Remotes)

local PASSIVE_TICK = 1
local HARVEST_MIN_INTERVAL = 0.05 -- 20 clicks/sec max
local HARVEST_MAX_DISTANCE = 50     -- studs; harvest nodes must be within reach

PurchaseService:Init()

local function sendCurrency(player, profile)
	Remotes.CurrencyUpdate:FireClient(player, profile.Data.Dough, profile.Data.Gems)
end

local function maxEquipSlots(profile)
	local slots = Constants.STARTING_EQUIP_SLOTS
	if profile.Data.Passes and profile.Data.Passes["EquipSlots"] then
		slots = slots + Constants.EQUIP_SLOTS_FROM_PASS
	end
	slots = slots + (profile.Data.BattlePassSlots or 0)
	return slots
end

-- -- Profile snapshot (client reads this for UI) ---------------------------------

local function snapshot(profile)
	local bp = profile.Data.BattlePass
	return {
		Dough = profile.Data.Dough,
		Gems = profile.Data.Gems,
		Rebirths = profile.Data.Rebirths,
		Equipped = profile.Data.Equipped,
		Passes = profile.Data.Passes,
		StarterPackClaimed = profile.Data.StarterPackClaimed or false,
		OfflineBoost = profile.Data.OfflineBoost or false,
		BattlePass = {
			Xp = bp and bp.Xp or 0,
			Tier = BattlePassService:GetTier(profile),
			ClaimedFree = bp and bp.ClaimedFree or {},
			ClaimedPremium = bp and bp.ClaimedPremium or {},
			Progress = BattlePassService:GetProgress(profile),
		},
		Index = profile.Data.Index,
		LoginStreak = profile.Data.LoginStreak,
		Mochis = profile.Data.Mochis,
	}
end

Remotes.GetProfileSnapshot.OnServerInvoke = function(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return nil
	end
	return snapshot(profile)
end

-- -- Harvest (click income) ----------------------------------------------------

local lastHarvest = {} -- [player] = os.clock()

Remotes.Harvest.OnServerEvent:Connect(function(player, node)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end

	-- Authoritative node validation: the node must be a real tagged BasePart.
	if not node or not node:IsA("BasePart") or node:GetAttribute("HarvestNode") ~= true then
		return
	end

	-- Distance check — never trust the client about where the player is.
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and (root.Position - node.Position).Magnitude > HARVEST_MAX_DISTANCE then
		return
	end

	-- Rate limit.
	local now = os.clock()
	if lastHarvest[player] and now - lastHarvest[player] < HARVEST_MIN_INTERVAL then
		return
	end
	lastHarvest[player] = now

	EconomyService:Add(player, "Dough", EconomyService:GetClickValue(player))
	sendCurrency(player, profile)
end)

-- -- Hatch --------------------------------------------------------------------

Remotes.Hatch.OnServerEvent:Connect(function(player, eggId, amount)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	if type(eggId) ~= "string" then
		return
	end
	amount = tonumber(amount) or 1

	local results = HatchService:Hatch(player, eggId, amount)
	if not results then
		return
	end

	if profile.Data.Stats.TotalHatched == #results then
		Analytics.LogFunnel(player, "First_Hatch")
	end

	BattlePassService:AddXp(profile, BattlePass.XpPerHatch * amount)

	Remotes.HatchResult:FireClient(player, results)
	sendCurrency(player, profile)

	-- Server-wide announcement feeds the "I want that too" loop.
	for _, result in ipairs(results) do
		if result.Rarity == "Mythic" or result.Rarity == "Secret" then
			local variantPart = (result.Variant ~= "Normal") and (result.Variant .. " ") or ""
			local msg = string.format("%s hatched a %s%s Mochi!", player.Name, variantPart, result.Rarity)
			Remotes.Announcement:FireAllClients(msg)
		end
	end
end)

-- -- Equip / Unequip ----------------------------------------------------------

Remotes.Equip.OnServerEvent:Connect(function(player, mochiUuid)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	if type(mochiUuid) ~= "string" or not profile.Data.Mochis[mochiUuid] then
		return
	end
	if #profile.Data.Equipped >= maxEquipSlots(profile) then
		return
	end
	if table.find(profile.Data.Equipped, mochiUuid) then
		return
	end
	table.insert(profile.Data.Equipped, mochiUuid)
	Remotes.InventoryUpdate:FireClient(player, profile.Data.Equipped)
end)

Remotes.Unequip.OnServerEvent:Connect(function(player, mochiUuid)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	local index = table.find(profile.Data.Equipped, mochiUuid)
	if not index then
		return
	end
	table.remove(profile.Data.Equipped, index)
	Remotes.InventoryUpdate:FireClient(player, profile.Data.Equipped)
end)

-- -- Rebirth ------------------------------------------------------------------

Remotes.Rebirth.OnServerEvent:Connect(function(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	-- Gate rebirth behind a dough threshold that scales with current rebirths.
	local threshold = 10000 * (profile.Data.Rebirths + 1)
	if profile.Data.Dough < threshold then
		return
	end
	profile.Data.Rebirths = profile.Data.Rebirths + 1
	profile.Data.Dough = 0
	profile.Data.Gems = (profile.Data.Gems or 0) + 1 -- TODO: real Rebirth Token currency
	BattlePassService:AddXp(profile, BattlePass.XpPerRebirth)
	if profile.Data.Rebirths == 1 then
		Analytics.LogFunnel(player, "First_Rebirth")
	end
	sendCurrency(player, profile)
end)

-- -- Boosts -------------------------------------------------------------------

Remotes.BuyBoost.OnServerEvent:Connect(function(player, boostType)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	if boostType == "Luck" then
		local cost = 100 -- gems
		if not EconomyService:Remove(player, "Gems", cost) then
			return
		end
		BoostService:AddBoost(profile, "Luck", 5, 15 * 60)
		sendCurrency(player, profile)
	end
end)

-- -- Login streak & offline earnings -----------------------------------------

Remotes.ClaimLoginReward.OnServerEvent:Connect(function(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	local streak = profile.Data.LoginStreak
	local now = os.time()
	-- Missing a day resets the streak; claiming twice in one day is a no-op.
	if now - streak.LastClaim < 20 * 3600 then
		return
	end
	if now - streak.LastClaim > 44 * 3600 then
		streak.Day = 0
	end
	streak.Day = streak.Day + 1
	streak.LastClaim = now
	EconomyService:Add(player, "Gems", streak.Day == 7 and 50 or 5) -- Day 7 = big reward
	BattlePassService:AddXp(profile, BattlePass.XpPerDailyClaim)
	sendCurrency(player, profile)
end)

Remotes.ClaimOfflineEarnings.OnServerEvent:Connect(function(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	local earned = EconomyService:GrantOfflineEarnings(player)
	if earned > 0 and profile.Data.OfflineBoost then
		-- "Claim 2x" upsell: doubles the already-granted amount, once.
		EconomyService:Add(player, "Dough", earned)
		profile.Data.OfflineBoost = nil
	end
	sendCurrency(player, profile)
end)

-- -- Battle pass --------------------------------------------------------------

Remotes.BattlePassClaim.OnServerEvent:Connect(function(player, tier, track)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end
	if BattlePassService:Claim(player, tier, track) then
		sendCurrency(player, profile)
	end
end)

-- -- Trading ------------------------------------------------------------------

Remotes.TradeOffer.OnServerEvent:Connect(function(player, targetUserId, mochiUuid)
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or target == player then
		return
	end

	-- Range check: both players must be near each other.
	local char, tchar = player.Character, target.Character
	if char and tchar then
		local root = char:FindFirstChild("HumanoidRootPart")
		local troot = tchar:FindFirstChild("HumanoidRootPart")
		if root and troot and (root.Position - troot.Position).Magnitude > 30 then
			return
		end
	end

	local session = TradeService:FindSession(player)
	if not session then
		session = TradeService:Create(player, target)
	end

	if TradeService:Offer(player, mochiUuid) then
		Remotes.TradeUpdate:FireClient(player, session)
		Remotes.TradeUpdate:FireClient(target, session)
	end
end)

Remotes.TradeAccept.OnServerEvent:Connect(function(player)
	TradeService:Confirm(player)
end)

Remotes.TradeDecline.OnServerEvent:Connect(function(player)
	TradeService:Decline(player)
end)

-- -- Player lifecycle ---------------------------------------------------------

Players.PlayerAdded:Connect(function(player)
	local profile = DataService.LoadProfile(player)
	if not profile then
		return
	end

	-- Re-verify game passes (profile cache is a convenience, not the truth).
	PurchaseService:CheckPasses(player, profile)

	-- Tutorial: guarantee a Rare hatch on the first-ever join for a dopamine hit.
	if not profile.Data.TutorialDone then
		profile.Data.TutorialDone = true
		local result = HatchService:HatchGuaranteed(player, "Rare", "Normal")
		if result then
			Remotes.HatchResult:FireClient(player, { result })
		end
		Analytics.LogFunnel(player, "Tutorial_Complete")
	end

	-- Passive income loop. Note: EconomyService:Add floors to whole dough, so
	-- tune passive values to produce >= 1 dough/sec or accumulate fractionally.
	sendCurrency(player, profile)
	task.spawn(function()
		while DataService.GetProfile(player) do
			task.wait(PASSIVE_TICK)
			local perSecond = EconomyService:GetPassivePerSecond(player)
			if perSecond > 0 then
				EconomyService:Add(player, "Dough", perSecond * PASSIVE_TICK)
			end
		end
	end)
end)

print("[MochiMountain] Server started.")
