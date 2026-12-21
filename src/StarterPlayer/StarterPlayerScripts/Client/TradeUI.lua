-- TradeUI: minimal trading scaffold. Type a target's name, tap one of your
-- Mochis to offer it. The accept/decline prompt on the receiving side is a
-- scaffold — full two-sided trade UX (confirm dialogs, offer previews) is a
-- post-launch polish item. The server handshake is authoritative and complete.

local Players = game:GetService("Players")
local Remotes = require(game.ReplicatedStorage.Remotes)
local Mochis = require(game.ReplicatedStorage.Shared.Config.Mochis)

local TradeUI = {}

function TradeUI.start(snapshot)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "TradeUI"
	gui.Parent = player:WaitForChild("PlayerGui")

	local targetBox = Instance.new("TextBox")
	targetBox.Size = UDim2.new(0, 200, 0, 30)
	targetBox.Position = UDim2.new(0, 12, 0, 188)
	targetBox.PlaceholderText = "Player name to trade"
	targetBox.Parent = gui

	local frame = Instance.new("ScrollingFrame")
	frame.Size = UDim2.fromScale(0.28, 0.4)
	frame.Position = UDim2.fromScale(0.71, 0.55)
	frame.ScrollBarThickness = 6
	frame.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.Parent = frame

	for uuid, mochi in pairs(snapshot.Mochis) do
		local def = Mochis.Get(mochi.Id)
		if def then
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -8, 0, 36)
			btn.Text = "Offer: " .. def.Name .. " (" .. def.Rarity .. ")"
			btn.Parent = frame
			btn.Activated:Connect(function()
				local targetName = targetBox.Text
				if targetName == "" then
					return
				end
				local target = Players:FindFirstChild(targetName)
				if target then
					Remotes.TradeOffer:FireServer(target.UserId, uuid)
				end
			end)
		end
	end

	Remotes.TradeUpdate.OnClientEvent:Connect(function()
		-- Scaffold: show accept/decline. A real UI should preview both offers.
		local accept = Instance.new("TextButton")
		accept.Size = UDim2.new(0, 140, 0, 40)
		accept.Position = UDim2.new(0.4, 0, 0.5, 0)
		accept.Text = "Accept Trade"
		accept.Parent = gui
		accept.Activated:Connect(function()
			Remotes.TradeAccept:FireServer()
			accept:Destroy()
		end)

		local decline = Instance.new("TextButton")
		decline.Size = UDim2.new(0, 140, 0, 40)
		decline.Position = UDim2.new(0.4, 0, 0.5, 48)
		decline.Text = "Decline"
		decline.Parent = gui
		decline.Activated:Connect(function()
			Remotes.TradeDecline:FireServer()
			decline:Destroy()
			accept:Destroy()
		end)
	end)
end

return TradeUI
