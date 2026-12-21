-- BattlePassUI: renders the 50-tier season pass with free/premium claim buttons.
-- Claim intents go to the server, which validates tier + pass ownership.

local Remotes = require(game.ReplicatedStorage.Remotes)
local BattlePass = require(game.ReplicatedStorage.Shared.Config.BattlePass)

local BattlePassUI = {}

function BattlePassUI.start(snapshot)
	local player = game.Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "BattlePassUI"
	gui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("ScrollingFrame")
	frame.Size = UDim2.fromScale(0.28, 0.8)
	frame.Position = UDim2.fromScale(0.02, 0.1)
	frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	frame.CanvasSize = UDim2.new(0, 0, 0, BattlePass.MaxTier * 40)
	frame.ScrollBarThickness = 6
	frame.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.Parent = frame

	local bp = snapshot.BattlePass
	for tier = 1, BattlePass.MaxTier do
		local unlocked = tier <= bp.Tier

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 36)
		row.BackgroundColor3 = unlocked and Color3.fromRGB(40, 40, 55) or Color3.fromRGB(70, 70, 70)
		row.Parent = frame

		local freeBtn = Instance.new("TextButton")
		freeBtn.Size = UDim2.fromScale(0.5, 1)
		freeBtn.Text = "T" .. tier .. " Free"
		freeBtn.Enabled = unlocked and not bp.ClaimedFree[tier]
		freeBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 80)
		freeBtn.Parent = row
		freeBtn.Activated:Connect(function()
			Remotes.BattlePassClaim:FireServer(tier, "Free")
		end)

		local premiumBtn = Instance.new("TextButton")
		premiumBtn.Size = UDim2.fromScale(0.5, 1)
		premiumBtn.Position = UDim2.fromScale(0.5, 0)
		premiumBtn.Text = "Premium"
		premiumBtn.Enabled = unlocked and snapshot.Passes["BattlePass"] and not bp.ClaimedPremium[tier]
		premiumBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 30)
		premiumBtn.Parent = row
		premiumBtn.Activated:Connect(function()
			Remotes.BattlePassClaim:FireServer(tier, "Premium")
		end)
	end
end

return BattlePassUI
