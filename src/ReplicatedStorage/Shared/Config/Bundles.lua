-- Bundles: monetization catalog shared by client (shop UI) and server
-- (ProcessReceipt handlers). Product ids come from AssetIds.lua so displayed
-- prices/gems always match the actual grant.

local AssetIds = require(script.Parent.AssetIds)

local Bundles = {
	GemPacks = {
		{ ProductId = AssetIds.Products.GemPack1, Gems = 100,  Bonus = 0,   Label = "Handful", Tag = "" },
		{ ProductId = AssetIds.Products.GemPack2, Gems = 550,  Bonus = 0,   Label = "Pouch",   Tag = "" },
		{ ProductId = AssetIds.Products.GemPack3, Gems = 1200, Bonus = 50,  Label = "Chest",   Tag = "+4% BONUS" },
		{ ProductId = AssetIds.Products.GemPack4, Gems = 2600, Bonus = 220, Label = "Vault",   Tag = "+8% BONUS" },
		{ ProductId = AssetIds.Products.GemPack5, Gems = 6000, Bonus = 750, Label = "Trove",   Tag = "+14% BEST VALUE" },
	},
	LuckPotion = {
		ProductId = AssetIds.Products.LuckPotion,
		Multiplier = 5,
		DurationSeconds = 15 * 60,
	},
	StarterPack = {
		ProductId = AssetIds.Products.StarterPack,
		Gems = 400,
		Dough = 5000,
		LuckPotions = 3,
		Tag = "5x VALUE — ONE TIME ONLY",
	},
	OfflineBoost = { ProductId = AssetIds.Products.OfflineBoost },
}

return Bundles
