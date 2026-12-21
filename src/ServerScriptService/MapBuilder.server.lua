-- MapBuilder: procedural world generation. Builds 8 floating zone islands with
-- harvest nodes, bridges, decorations, zone signs, and a spawn. Runs once on
-- server start. Every harvest node carries the "HarvestNode" attribute (server
-- and client both key off it).
--
-- This is a complete playable map generated in code. To upgrade to authored
-- Studio art later, build geometry in the same positions or replace this script —
-- just keep `HarvestNode = true` on any harvest part.

local Players = game:GetService("Players")
local workspace = game.Workspace

local ZONE_THEMES = {
	{ Name = "Meadow",           Grass = Color3.fromRGB(120, 200, 120), Dirt = Color3.fromRGB(90, 70, 50),    Node = Color3.fromRGB(255, 220, 120), Accent = Color3.fromRGB(90, 200, 90) },
	{ Name = "Candy Cliffs",     Grass = Color3.fromRGB(255, 170, 200), Dirt = Color3.fromRGB(120, 70, 90),   Node = Color3.fromRGB(255, 130, 170), Accent = Color3.fromRGB(255, 120, 150) },
	{ Name = "Frost Peak",       Grass = Color3.fromRGB(200, 230, 255), Dirt = Color3.fromRGB(120, 140, 160), Node = Color3.fromRGB(150, 220, 255), Accent = Color3.fromRGB(120, 200, 255) },
	{ Name = "Lava Lagoon",      Grass = Color3.fromRGB(120, 90, 70),   Dirt = Color3.fromRGB(60, 45, 40),    Node = Color3.fromRGB(255, 120, 60),  Accent = Color3.fromRGB(255, 90, 40) },
	{ Name = "Cloud Garden",     Grass = Color3.fromRGB(230, 235, 245), Dirt = Color3.fromRGB(180, 185, 195), Node = Color3.fromRGB(255, 255, 255), Accent = Color3.fromRGB(200, 210, 230) },
	{ Name = "Crystal Caverns",  Grass = Color3.fromRGB(160, 130, 210), Dirt = Color3.fromRGB(80, 70, 110),   Node = Color3.fromRGB(200, 160, 255), Accent = Color3.fromRGB(170, 120, 240) },
	{ Name = "Starlight Summit", Grass = Color3.fromRGB(70, 80, 140),   Dirt = Color3.fromRGB(40, 45, 80),    Node = Color3.fromRGB(160, 180, 255), Accent = Color3.fromRGB(120, 140, 255) },
	{ Name = "Mochi Nebula",     Grass = Color3.fromRGB(120, 60, 140),  Dirt = Color3.fromRGB(70, 40, 80),    Node = Color3.fromRGB(255, 120, 255), Accent = Color3.fromRGB(230, 80, 230) },
}

local ISLAND_SIZE = Vector3.new(56, 4, 56)
local ISLAND_GAP = 90
local NODES_PER_ISLAND = 7
local DECOR_PER_ISLAND = 5

local rng = Random.new()

local function makePart(name, size, position, color, opts)
	opts = opts or {}
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.Material = opts.Material or Enum.Material.SmoothPlastic
	part.Shape = opts.Shape or Enum.PartType.Block
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if opts.Transparency then
		part.Transparency = opts.Transparency
	end
	if opts.CanCollide ~= nil then
		part.CanCollide = opts.CanCollide
	end
	return part
end

local function buildIsland(index, theme)
	local centerX = (index - 1) * ISLAND_GAP
	local y = 0

	local island = makePart("Island_" .. theme.Name, ISLAND_SIZE, Vector3.new(centerX, y, 0), theme.Dirt, { Material = Enum.Material.Slate })
	island.Parent = workspace

	local grass = makePart("Grass", Vector3.new(ISLAND_SIZE.X, 0.6, ISLAND_SIZE.Z), Vector3.new(centerX, y + 2.3, 0), theme.Grass, { Material = Enum.Material.Grass })
	grass.Parent = workspace

	for i = 1, NODES_PER_ISLAND do
		local node = makePart("HarvestNode_" .. index .. "_" .. i, Vector3.new(5, 5, 5),
			Vector3.new(centerX + rng:NextNumber(-22, 22), y + 5, rng:NextNumber(-22, 22)),
			theme.Node, { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball })
		node:SetAttribute("HarvestNode", true)
		node.Parent = workspace
	end

	for i = 1, DECOR_PER_ISLAND do
		local deco = makePart("Deco", Vector3.new(3, 3, 3),
			Vector3.new(centerX + rng:NextNumber(-24, 24), y + 4, rng:NextNumber(-24, 24)),
			theme.Accent, { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball })
		deco.Parent = workspace
	end

	local signPart = makePart("Sign", Vector3.new(10, 6, 1), Vector3.new(centerX, y + 7, ISLAND_SIZE.Z / 2 - 2), Color3.fromRGB(70, 55, 40), { Material = Enum.Material.Wood })
	signPart.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(1, 1)
	billboard.Adornee = signPart
	billboard.Parent = signPart

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = theme.Name
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = theme.Accent
	label.Parent = billboard
end

local function buildBridge(fromX, toX)
	local gap = ISLAND_GAP - ISLAND_SIZE.X
	local midX = (fromX + toX) / 2
	local bridge = makePart("Bridge", Vector3.new(gap, 1, 8), Vector3.new(midX, 2.6, 0), Color3.fromRGB(150, 120, 90), { Material = Enum.Material.WoodPlanks })
	bridge.Parent = workspace
end

local function build()
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Size = Vector3.new(8, 2, 8)
	spawn.Position = Vector3.new(0, 5, 0)
	spawn.Anchored = true
	spawn.Parent = workspace

	local previousX = nil
	for index, theme in ipairs(ZONE_THEMES) do
		local x = (index - 1) * ISLAND_GAP
		buildIsland(index, theme)
		if previousX then
			buildBridge(previousX, x)
		end
		previousX = x
	end
end

Players.PlayerAdded:Connect(function(player)
	player:LoadCharacter()
end)

build()
