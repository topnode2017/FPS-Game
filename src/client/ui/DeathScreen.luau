local TweenService = game:GetService("TweenService")

local DeathScreen = {}

local overlay: Frame?
local killerLabel: TextLabel?
local timerLabel: TextLabel?
local countdownThread: thread?

function DeathScreen:Init(screenGui: ScreenGui)
	-- Full-screen overlay
	overlay = Instance.new("Frame")
	overlay.Name = "DeathScreen"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
	overlay.BackgroundTransparency = 1
	overlay.BorderSizePixel = 0
	overlay.Visible = false
	overlay.ZIndex = 10
	overlay.Parent = screenGui

	-- "You were eliminated" text
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, 0, 0, 40)
	titleLabel.Position = UDim2.new(0.5, 0, 0.4, 0)
	titleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "YOU WERE ELIMINATED"
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.TextSize = 28
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextStrokeTransparency = 0.3
	titleLabel.ZIndex = 11
	titleLabel.Parent = overlay

	-- Killer name
	killerLabel = Instance.new("TextLabel")
	killerLabel.Name = "Killer"
	killerLabel.Size = UDim2.new(1, 0, 0, 30)
	killerLabel.Position = UDim2.new(0.5, 0, 0.4, 40)
	killerLabel.AnchorPoint = Vector2.new(0.5, 0)
	killerLabel.BackgroundTransparency = 1
	killerLabel.Text = ""
	killerLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
	killerLabel.TextSize = 20
	killerLabel.Font = Enum.Font.Gotham
	killerLabel.TextStrokeTransparency = 0.3
	killerLabel.ZIndex = 11
	killerLabel.Parent = overlay

	-- Respawn timer
	timerLabel = Instance.new("TextLabel")
	timerLabel.Name = "Timer"
	timerLabel.Size = UDim2.new(1, 0, 0, 30)
	timerLabel.Position = UDim2.new(0.5, 0, 0.4, 80)
	timerLabel.AnchorPoint = Vector2.new(0.5, 0)
	timerLabel.BackgroundTransparency = 1
	timerLabel.Text = ""
	timerLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	timerLabel.TextSize = 18
	timerLabel.Font = Enum.Font.Gotham
	timerLabel.TextStrokeTransparency = 0.3
	timerLabel.ZIndex = 11
	timerLabel.Parent = overlay
end

function DeathScreen:Show(killerName: string, respawnTime: number)
	if not overlay or not killerLabel or not timerLabel then
		return
	end

	killerLabel.Text = "by " .. killerName

	overlay.Visible = true
	overlay.BackgroundTransparency = 1

	-- Fade in
	TweenService:Create(overlay, TweenInfo.new(0.3), {
		BackgroundTransparency = 0.6,
	}):Play()

	-- Countdown
	if countdownThread then
		task.cancel(countdownThread)
	end

	countdownThread = task.spawn(function()
		local remaining = respawnTime
		while remaining > 0 do
			timerLabel.Text = string.format("Respawning in %d...", remaining)
			task.wait(1)
			remaining -= 1
		end
		timerLabel.Text = "Respawning..."
	end)
end

function DeathScreen:Hide()
	if not overlay then
		return
	end

	if countdownThread then
		task.cancel(countdownThread)
		countdownThread = nil
	end

	-- Fade out
	local fadeOut = TweenService:Create(overlay, TweenInfo.new(0.3), {
		BackgroundTransparency = 1,
	})
	fadeOut:Play()
	fadeOut.Completed:Once(function()
		if overlay then
			overlay.Visible = false
		end
	end)
end

return DeathScreen
