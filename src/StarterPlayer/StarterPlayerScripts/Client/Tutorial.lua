-- Tutorial: brief onboarding banner. The guaranteed Rare hatch itself is driven
-- server-side (profile.Data.TutorialDone) and animates through HatchReveal.

local Tutorial = {}

function Tutorial.start()
	local player = game.Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "Tutorial"
	gui.Parent = player:WaitForChild("PlayerGui")

	local banner = Instance.new("TextLabel")
	banner.Size = UDim2.new(0, 420, 0, 52)
	banner.Position = UDim2.new(0.5, -210, 0.8, 0)
	banner.Text = "Tap the glowing nodes to harvest dough!"
	banner.TextScaled = true
	banner.Font = Enum.Font.GothamBold
	banner.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	banner.BackgroundTransparency = 0.3
	banner.Parent = gui

	task.delay(6, function()
		if banner and banner.Parent then
			banner:Destroy()
		end
	end)
end

return Tutorial
