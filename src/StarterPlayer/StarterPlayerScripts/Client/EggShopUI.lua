-- EggShopUI: egg selection with odds disclosure. Roblox policy requires any egg
-- purchasable with Robux to show its drop rates — we render the real weights
-- from the same Eggs config the server rolls with, so display always matches reality.

local Remotes = require(game.ReplicatedStorage.Remotes)
local Eggs = require(game.ReplicatedStorage.Shared.Config.Eggs)

local EggShopUI = {}

local EGG_ORDER = { "Basic", "Candy", "Frost", "Lava", "Cloud", "Crystal", "Starlight", "Nebula", "MythicEgg", "SecretEgg" }
local RARITY_ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }

local function oddsText(weights)
	local total = 0
	for _, w in pairs(weights) do
		total = total + w
	end
	local parts = {}
	for _, rarity in ipairs(RARITY_ORDER) do
		local w = weights[rarity]
		if w then
			table.insert(parts, string.format("%s %.2f%%", rarity, w / total * 100))
		end
	end
	return table.concat(parts, "  |  ")
end

function EggShopUI.start()
	local player = game.Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "EggShopUI"
	gui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("ScrollingFrame")
	frame.Size = UDim2.fromScale(0.34, 0.9)
	frame.Position = UDim2.fromScale(0.33, 0.05)
	frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	frame.CanvasSize = UDim2.new(0, 0, 0, #EGG_ORDER * 92)
	frame.ScrollBarThickness = 6
	frame.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = frame

	for _, eggId in ipairs(EGG_ORDER) do
		local egg = Eggs.Get(eggId)
		if egg then
			local entry = Instance.new("Frame")
			entry.Size = UDim2.new(1, -8, 0, 84)
			entry.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
			entry.Parent = frame

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, 0, 0, 22)
			title.Text = string.format("%s — %d %s", egg.Name, egg.Cost, egg.Currency)
			title.TextScaled = true
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBold
			title.Parent = entry

			local odds = Instance.new("TextLabel")
			odds.Size = UDim2.new(1, 0, 0, 34)
			odds.Position = UDim2.new(0, 0, 0, 22)
			odds.Text = oddsText(egg.Weights)
			odds.TextScaled = true
			odds.BackgroundTransparency = 1
			odds.TextColor3 = Color3.fromRGB(200, 200, 200)
			odds.Parent = entry

			local hatchBtn = Instance.new("TextButton")
			hatchBtn.Size = UDim2.new(1, 0, 0, 26)
			hatchBtn.Position = UDim2.new(0, 0, 0, 56)
			hatchBtn.Text = "Hatch"
			hatchBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 80)
			hatchBtn.Parent = entry
			hatchBtn.Activated:Connect(function()
				Remotes.Hatch:FireServer(eggId, 1)
			end)
		end
	end
end

return EggShopUI
