-- StarterPackUI: shows the one-time "Starter Pack" offer after ~10 minutes of
-- play, unless the player already bought it. A real one-time discount, gated
-- server-side by profile.Data.StarterPackClaimed.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local Bundles = require(game.ReplicatedStorage.Shared.Config.Bundles)

local StarterPackUI = {}

local SHOW_AFTER_SECONDS = 600 -- 10 minutes

function StarterPackUI.start(snapshot)
	if snapshot.StarterPackClaimed then
		return
	end

	task.delay(SHOW_AFTER_SECONDS, function()
		local player = Players.LocalPlayer
		if not player or not player.Parent then
			return
		end

		local gui = Instance.new("ScreenGui")
		gui.Name = "StarterPackPopup"
		gui.Parent = player:WaitForChild("PlayerGui")

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(0.4, 0.5)
		frame.Position = UDim2.fromScale(0.3, 0.25)
		frame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
		frame.Parent = gui

		local title = Instance.new("TextLabel")
		title.Size = UDim2.fromScale(1, 0.3)
		title.Text = "STARTER PACK\n" .. Bundles.StarterPack.Tag
		title.TextScaled = true
		title.Font = Enum.Font.GothamBlack
		title.Parent = frame

		local buy = Instance.new("TextButton")
		buy.Size = UDim2.new(1, -40, 0, 60)
		buy.Position = UDim2.fromScale(0, 0.7)
		buy.AnchorPoint = Vector2.new(0, 0)
		buy.Position = UDim2.new(0, 20, 0.7, 0)
		buy.Text = string.format("%d gems + %d dough + 3 luck potions",
			Bundles.StarterPack.Gems, Bundles.StarterPack.Dough)
		buy.TextScaled = true
		buy.BackgroundColor3 = Color3.fromRGB(220, 150, 30)
		buy.Parent = frame
		buy.Activated:Connect(function()
			MarketplaceService:PromptProductPurchase(player, Bundles.StarterPack.ProductId)
			gui:Destroy()
		end)

		local close = Instance.new("TextButton")
		close.Size = UDim2.fromScale(0.2, 0.15)
		close.Position = UDim2.fromScale(0.4, 0.84)
		close.Text = "No thanks"
		close.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
		close.Parent = frame
		close.Activated:Connect(function()
			gui:Destroy()
		end)
	end)
end

return StarterPackUI
