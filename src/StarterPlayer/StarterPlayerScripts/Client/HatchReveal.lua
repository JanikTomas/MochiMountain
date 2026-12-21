-- HatchReveal: client-side reveal theater. The result was already decided
-- server-side; we play an anticipation sequence that lands on the REAL result.
-- Escalating rarity spin + color flash on Rare+ is the compulsion loop. No fake
-- "you almost got Legendary" — the reveal is honest, the outcome is real.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Constants = require(game.ReplicatedStorage.Shared.Constants)

local HatchReveal = {}

local RARITY_COLORS = {
	Common = Color3.fromRGB(180, 180, 180),
	Uncommon = Color3.fromRGB(80, 200, 120),
	Rare = Color3.fromRGB(70, 130, 240),
	Epic = Color3.fromRGB(170, 80, 240),
	Legendary = Color3.fromRGB(255, 170, 0),
	Mythic = Color3.fromRGB(255, 60, 60),
	Secret = Color3.fromRGB(255, 0, 220),
}

-- Assign a Sound asset id here to enable the escalating chime. Left nil means
-- no sound (visual shake/color only) until an asset is provided.
HatchReveal.ChimeSoundId = nil

local function buildOverlay()
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local screen = Instance.new("Frame")
	screen.Name = "HatchReveal"
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	screen.BackgroundTransparency = 0.55
	screen.ZIndex = 10
	screen.Parent = gui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.8, 0.3)
	label.Position = UDim2.fromScale(0.1, 0.35)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Parent = screen

	return screen, label
end

-- Decelerating spin through rarity names to build anticipation.
local function spin(label)
	local rarities = Constants.RARITIES
	local steps = 20
	for i = 1, steps do
		local rarity = rarities[(i % #rarities) + 1]
		label.Text = rarity
		label.TextColor3 = RARITY_COLORS[rarity] or Color3.fromRGB(255, 255, 255)
		task.wait(0.03 + 0.02 * i)
	end
end

local function isRareOrBetter(rarity)
	return rarity == "Rare" or rarity == "Epic" or rarity == "Legendary"
		or rarity == "Mythic" or rarity == "Secret"
end

local function revealOne(result)
	local screen, label = buildOverlay()
	spin(label)

	local color = RARITY_COLORS[result.Rarity] or Color3.fromRGB(255, 255, 255)
	label.Text = result.Rarity .. "!"
	label.TextColor3 = color

	if isRareOrBetter(result.Rarity) then
		local flash = Instance.new("Frame")
		flash.Size = UDim2.fromScale(1, 1)
		flash.BackgroundColor3 = color
		flash.BackgroundTransparency = 0.6
		flash.ZIndex = 11
		flash.Parent = screen
		TweenService:Create(flash, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
	end

	task.wait(1.2)
	screen:Destroy()
end

function HatchReveal.play(results)
	for _, result in ipairs(results) do
		revealOne(result)
	end
end

return HatchReveal
