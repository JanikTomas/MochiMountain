-- DailyRewardUI: login streak claim + offline earnings claim. Offline earnings
-- show a "2x!" tag when the player has the one-time boost product.

local Remotes = require(game.ReplicatedStorage.Remotes)

local DailyRewardUI = {}

function DailyRewardUI.start(snapshot)
	local player = game.Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "DailyRewardUI"
	gui.Parent = player:WaitForChild("PlayerGui")

	local streak = snapshot.LoginStreak or { Day = 0 }

	local loginBtn = Instance.new("TextButton")
	loginBtn.Size = UDim2.new(0, 230, 0, 40)
	loginBtn.Position = UDim2.new(0, 12, 0, 96)
	loginBtn.Text = "Daily Reward (Day " .. (streak.Day + 1) .. ")"
	loginBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 80)
	loginBtn.TextScaled = true
	loginBtn.Parent = gui
	loginBtn.Activated:Connect(function()
		Remotes.ClaimLoginReward:FireServer()
	end)

	local offlineBtn = Instance.new("TextButton")
	offlineBtn.Size = UDim2.new(0, 230, 0, 40)
	offlineBtn.Position = UDim2.new(0, 12, 0, 142)
	offlineBtn.Text = "Claim Offline Earnings" .. (snapshot.OfflineBoost and " (2x!)" or "")
	offlineBtn.BackgroundColor3 = Color3.fromRGB(220, 150, 30)
	offlineBtn.TextScaled = true
	offlineBtn.Parent = gui
	offlineBtn.Activated:Connect(function()
		Remotes.ClaimOfflineEarnings:FireServer()
	end)
end

return DailyRewardUI
