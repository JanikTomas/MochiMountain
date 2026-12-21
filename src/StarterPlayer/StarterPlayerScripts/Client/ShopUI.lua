-- ShopUI: gem pack + luck potion storefront. Reads the same Bundles config the
-- server uses, so displayed prices/gems always match the actual grant.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local Bundles = require(game.ReplicatedStorage.Shared.Config.Bundles)

local ShopUI = {}

local function makeButton(parent, text, yOffset, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 44)
	btn.Position = UDim2.new(0, 10, 0, 10 + yOffset * 54)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(60, 130, 80)
	btn.TextScaled = true
	btn.Parent = parent
	btn.Activated:Connect(callback)
	return btn
end

function ShopUI.start()
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "ShopUI"
	gui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(0.3, 0.7)
	frame.Position = UDim2.fromScale(0.68, 0.15)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.Parent = gui

	local y = 0
	for _, pack in ipairs(Bundles.GemPacks) do
		local total = pack.Gems + pack.Bonus
		local text = string.format("%s — %d gems %s", pack.Label, total, pack.Tag)
		makeButton(frame, text, y, function()
			MarketplaceService:PromptProductPurchase(player, pack.ProductId)
		end)
		y = y + 1
	end

	makeButton(frame, "Luck Potion (5x luck, 15 min)", y, function()
		MarketplaceService:PromptProductPurchase(player, Bundles.LuckPotion.ProductId)
	end)
end

return ShopUI
