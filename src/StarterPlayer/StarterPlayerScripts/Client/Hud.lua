-- HUD: top-left currency display. Updated from the server's CurrencyUpdate events.

local Players = game:GetService("Players")

local HUD = {}

local doughLabel, gemsLabel

function HUD.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "HUD"
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	doughLabel = Instance.new("TextLabel")
	doughLabel.Size = UDim2.new(0, 280, 0, 36)
	doughLabel.Position = UDim2.new(0, 12, 0, 12)
	doughLabel.BackgroundTransparency = 1
	doughLabel.TextXAlignment = Enum.TextXAlignment.Left
	doughLabel.TextScaled = true
	doughLabel.Font = Enum.Font.GothamBold
	doughLabel.TextColor3 = Color3.fromRGB(255, 220, 120)
	doughLabel.Text = "Dough: 0"
	doughLabel.Parent = gui

	gemsLabel = Instance.new("TextLabel")
	gemsLabel.Size = UDim2.new(0, 280, 0, 36)
	gemsLabel.Position = UDim2.new(0, 12, 0, 48)
	gemsLabel.BackgroundTransparency = 1
	gemsLabel.TextXAlignment = Enum.TextXAlignment.Left
	gemsLabel.TextScaled = true
	gemsLabel.Font = Enum.Font.GothamBold
	gemsLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
	gemsLabel.Text = "Gems: 0"
	gemsLabel.Parent = gui
end

function HUD.update(dough, gems)
	if doughLabel then
		doughLabel.Text = "Dough: " .. tostring(dough)
	end
	if gemsLabel then
		gemsLabel.Text = "Gems: " .. tostring(gems)
	end
end

return HUD
