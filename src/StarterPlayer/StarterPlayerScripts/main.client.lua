-- main.client.lua: client controller. Boots all UI modules and relays server
-- state to them. The client only sends intents; the server is authoritative.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Remotes)

local HUD = require(script.Parent.Client.Hud)
local HarvestNodes = require(script.Parent.Client.HarvestNodes)
local HatchReveal = require(script.Parent.Client.HatchReveal)
local EggShopUI = require(script.Parent.Client.EggShopUI)
local InventoryUI = require(script.Parent.Client.InventoryUI)
local ShopUI = require(script.Parent.Client.ShopUI)
local StarterPackUI = require(script.Parent.Client.StarterPackUI)
local BattlePassUI = require(script.Parent.Client.BattlePassUI)
local DailyRewardUI = require(script.Parent.Client.DailyRewardUI)
local TradeUI = require(script.Parent.Client.TradeUI)
local Tutorial = require(script.Parent.Client.Tutorial)

local player = Players.LocalPlayer
local currentSnapshot = nil

Remotes.CurrencyUpdate.OnClientEvent:Connect(function(dough, gems)
	HUD.update(dough, gems)
end)

Remotes.HatchResult.OnClientEvent:Connect(function(results)
	HatchReveal.play(results)
end)

Remotes.InventoryUpdate.OnClientEvent:Connect(function(equipped)
	if currentSnapshot then
		currentSnapshot.Equipped = equipped
		InventoryUI.refresh(currentSnapshot)
	end
end)

Remotes.Announcement.OnClientEvent:Connect(function(message)
	print("[Announcement]", message)
	-- TODO: render a server-wide chat/system banner.
end)

currentSnapshot = Remotes.GetProfileSnapshot:InvokeServer()
if currentSnapshot then
	HUD.start()
	HUD.update(currentSnapshot.Dough, currentSnapshot.Gems)
	HarvestNodes.start()
	EggShopUI.start()
	InventoryUI.start(currentSnapshot)
	ShopUI.start()
	DailyRewardUI.start(currentSnapshot)
	StarterPackUI.start(currentSnapshot)
	BattlePassUI.start(currentSnapshot)
	TradeUI.start(currentSnapshot)
	Tutorial.start()
end
