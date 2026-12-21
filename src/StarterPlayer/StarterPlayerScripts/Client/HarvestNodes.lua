-- HarvestNodes: finds every BasePart tagged with the "HarvestNode" attribute in
-- Workspace and attaches a ProximityPrompt that fires the Harvest intent. Nodes
-- must be placed in the map with the "HarvestNode" attribute (server validates).

local Remotes = require(game.ReplicatedStorage.Remotes)

local HarvestNodes = {}

local function wire(part)
	if not part:IsA("BasePart") or part:GetAttribute("HarvestNode") ~= true then
		return
	end
	if part:GetAttribute("Wired") then
		return
	end
	part:SetAttribute("Wired", true)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Harvest"
	prompt.ObjectText = "Mochi Dough"
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	prompt.Triggered:Connect(function()
		Remotes.Harvest:FireServer(part)
	end)
end

function HarvestNodes.start()
	local workspace = game.Workspace
	for _, part in ipairs(workspace:GetDescendants()) do
		wire(part)
	end
	workspace.DescendantAdded:Connect(wire)
end

return HarvestNodes
