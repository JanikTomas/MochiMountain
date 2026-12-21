-- PurchaseService: handles MarketplaceService.ProcessReceipt and game pass checks.
-- Critical invariants:
--   * Idempotent — a receipt is never granted twice (tracked in profile.Data.Receipts).
--   * PurchaseGranted is returned only after the data is safely written.
--   * Passes are cached in the profile but always re-verified with UserOwnsGamePassAsync.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local BoostService = require(script.Parent.BoostService)
local Bundles = require(game.ReplicatedStorage.Shared.Config.Bundles)
local BattlePass = require(game.ReplicatedStorage.Shared.Config.BattlePass)
local AssetIds = require(game.ReplicatedStorage.Shared.Config.AssetIds)
local Analytics = require(script.Parent.Analytics)

local PurchaseService = {}

-- Pass ids come from AssetIds.lua; prices are the R$ amounts shown in the shop.
local GAME_PASS_CONFIG = {
	["2xDough"]     = { PassId = AssetIds.GamePasses["2xDough"],     Price = 399 },
	["2xLuck"]      = { PassId = AssetIds.GamePasses["2xLuck"],      Price = 499 },
	["TripleHatch"] = { PassId = AssetIds.GamePasses["TripleHatch"], Price = 599 },
	["AutoHatch"]   = { PassId = AssetIds.GamePasses["AutoHatch"],   Price = 349 },
	["AutoClick"]   = { PassId = AssetIds.GamePasses["AutoClick"],   Price = 249 },
	["EquipSlots"]  = { PassId = AssetIds.GamePasses["EquipSlots"],  Price = 799 },
	["VIP"]         = { PassId = AssetIds.GamePasses["VIP"],         Price = 699 },
	["FastHatch"]   = { PassId = AssetIds.GamePasses["FastHatch"],   Price = 199 },
	["Teleporter"]  = { PassId = AssetIds.GamePasses["Teleporter"],  Price = 149 },
}

-- Build developer-product handlers from the shared Bundles config so the client
-- shop UI and the server grants always agree.
local PRODUCT_HANDLERS = {}

for _, pack in ipairs(Bundles.GemPacks) do
	PRODUCT_HANDLERS[pack.ProductId] = function(player, profile)
		EconomyService:Add(player, "Gems", pack.Gems + pack.Bonus)
	end
end

PRODUCT_HANDLERS[Bundles.LuckPotion.ProductId] = function(player, profile)
	BoostService:AddBoost(profile, "Luck", Bundles.LuckPotion.Multiplier, Bundles.LuckPotion.DurationSeconds)
end

PRODUCT_HANDLERS[Bundles.StarterPack.ProductId] = function(player, profile)
	if profile.Data.StarterPackClaimed then
		return
	end
	profile.Data.StarterPackClaimed = true
	EconomyService:Add(player, "Gems", Bundles.StarterPack.Gems)
	EconomyService:Add(player, "Dough", Bundles.StarterPack.Dough)
	for _ = 1, Bundles.StarterPack.LuckPotions do
		BoostService:AddBoost(profile, "Luck", Bundles.LuckPotion.Multiplier, Bundles.LuckPotion.DurationSeconds)
	end
end

PRODUCT_HANDLERS[Bundles.OfflineBoost.ProductId] = function(player, profile)
	profile.Data.OfflineBoost = true
end

PRODUCT_HANDLERS[BattlePass.PremiumPassId] = function(player, profile)
	profile.Data.Passes["BattlePass"] = true
end

function PurchaseService:ProcessReceipt(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- Idempotency: never grant the same receipt twice.
	if profile.Data.Receipts[info.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local handler = PRODUCT_HANDLERS[info.ProductId]
	if not handler then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local firstPurchase = next(profile.Data.Receipts) == nil
	handler(player, profile)
	profile.Data.Receipts[info.PurchaseId] = true
	if firstPurchase then
		Analytics.LogFunnel(player, "First_Purchase")
	end
	profile:Save()
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function PurchaseService:CheckPasses(player, profile)
	for key, config in pairs(GAME_PASS_CONFIG) do
		if config.PassId ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, config.PassId)
			end)
			if ok and owns then
				profile.Data.Passes[key] = true
			end
		end
	end
end

function PurchaseService:Init()
	MarketplaceService.ProcessReceipt = function(info)
		return PurchaseService:ProcessReceipt(info)
	end
end

return PurchaseService
