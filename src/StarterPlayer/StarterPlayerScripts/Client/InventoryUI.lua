-- InventoryUI: equip/unequip Mochis and trigger Rebirth. Equipping is how the
-- player boosts income, so this is core to the loop.

local Remotes = require(game.ReplicatedStorage.Remotes)
local Mochis = require(game.ReplicatedStorage.Shared.Config.Mochis)

local InventoryUI = {}

local frame, layout

local function isEquipped(snapshot, uuid)
	for _, e in ipairs(snapshot.Equipped) do
		if e == uuid then
			return true
		end
	end
	return false
end

local function render(snapshot)
	-- Clear existing rows but keep the layout.
	for _, child in ipairs(frame:GetChildren()) do
		if child ~= layout then
			child:Destroy()
		end
	end

	local count = 1 -- rebirth button

	local rebirthBtn = Instance.new("TextButton")
	rebirthBtn.Size = UDim2.new(1, -8, 0, 44)
	rebirthBtn.Text = string.format("Rebirth (%.1fx -> %.1fx)", 1 + (snapshot.Rebirths) * 0.5, 1 + (snapshot.Rebirths + 1) * 0.5)
	rebirthBtn.BackgroundColor3 = Color3.fromRGB(120, 80, 180)
	rebirthBtn.Parent = frame
	rebirthBtn.Activated:Connect(function()
		Remotes.Rebirth:FireServer()
	end)

	for uuid, mochi in pairs(snapshot.Mochis) do
		count = count + 1
		local def = Mochis.Get(mochi.Id)
		if def then
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 40)
			row.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
			row.Parent = frame

			local name = Instance.new("TextLabel")
			name.Size = UDim2.fromScale(0.6, 1)
			name.Text = string.format("%s (%s)", def.Name, mochi.Variant)
			name.TextScaled = true
			name.BackgroundTransparency = 1
			name.Parent = row

			local equipped = isEquipped(snapshot, uuid)
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromScale(0.4, 1)
			btn.Position = UDim2.fromScale(0.6, 0)
			btn.Text = equipped and "Unequip" or "Equip"
			btn.BackgroundColor3 = equipped and Color3.fromRGB(180, 120, 40) or Color3.fromRGB(60, 130, 80)
			btn.Parent = row
			btn.Activated:Connect(function()
				if equipped then
					Remotes.Unequip:FireServer(uuid)
				else
					Remotes.Equip:FireServer(uuid)
				end
			end)
		end
	end

	frame.CanvasSize = UDim2.new(0, 0, 0, count * 46)
end

function InventoryUI.start(snapshot)
	local player = game.Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "InventoryUI"
	gui.Parent = player:WaitForChild("PlayerGui")

	frame = Instance.new("ScrollingFrame")
	frame.Size = UDim2.fromScale(0.28, 0.8)
	frame.Position = UDim2.fromScale(0.71, 0.05)
	frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	frame.ScrollBarThickness = 6
	frame.Parent = gui

	layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.Parent = frame

	render(snapshot)
end

function InventoryUI.refresh(snapshot)
	if frame then
		render(snapshot)
	end
end

return InventoryUI
