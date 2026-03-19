local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)

local RoundHud = {}

local container: Frame?
local phaseLabel: TextLabel?
local timerLabel: TextLabel?
local scoreAlphaLabel: TextLabel?
local scoreBravoLabel: TextLabel?

function RoundHud:Init(screenGui: ScreenGui)
	-- Container at top-center
	container = Instance.new("Frame")
	container.Name = "RoundHud"
	container.Size = UDim2.new(0, 300, 0, 50)
	container.Position = UDim2.new(0.5, 0, 0, 10)
	container.AnchorPoint = Vector2.new(0.5, 0)
	container.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	container.BackgroundTransparency = 0.3
	container.BorderSizePixel = 0
	container.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = container

	-- Alpha team score (left)
	scoreAlphaLabel = Instance.new("TextLabel")
	scoreAlphaLabel.Name = "AlphaScore"
	scoreAlphaLabel.Size = UDim2.new(0, 50, 1, 0)
	scoreAlphaLabel.Position = UDim2.new(0, 10, 0, 0)
	scoreAlphaLabel.BackgroundTransparency = 1
	scoreAlphaLabel.Text = "0"
	scoreAlphaLabel.TextColor3 = Color3.fromRGB(80, 160, 255)
	scoreAlphaLabel.TextSize = 24
	scoreAlphaLabel.Font = Enum.Font.GothamBold
	scoreAlphaLabel.TextXAlignment = Enum.TextXAlignment.Center
	scoreAlphaLabel.TextStrokeTransparency = 0.5
	scoreAlphaLabel.Parent = container

	-- Team name under score
	local alphaName = Instance.new("TextLabel")
	alphaName.Size = UDim2.new(0, 50, 0, 14)
	alphaName.Position = UDim2.new(0, 10, 1, -14)
	alphaName.BackgroundTransparency = 1
	alphaName.Text = Constants.TEAM_A
	alphaName.TextColor3 = Color3.fromRGB(80, 160, 255)
	alphaName.TextSize = 10
	alphaName.Font = Enum.Font.Gotham
	alphaName.TextXAlignment = Enum.TextXAlignment.Center
	alphaName.Parent = container

	-- Timer (center)
	timerLabel = Instance.new("TextLabel")
	timerLabel.Name = "Timer"
	timerLabel.Size = UDim2.new(0, 80, 0, 30)
	timerLabel.Position = UDim2.new(0.5, 0, 0, 2)
	timerLabel.AnchorPoint = Vector2.new(0.5, 0)
	timerLabel.BackgroundTransparency = 1
	timerLabel.Text = "5:00"
	timerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	timerLabel.TextSize = 22
	timerLabel.Font = Enum.Font.GothamBold
	timerLabel.TextStrokeTransparency = 0.5
	timerLabel.Parent = container

	-- Phase label (under timer)
	phaseLabel = Instance.new("TextLabel")
	phaseLabel.Name = "Phase"
	phaseLabel.Size = UDim2.new(0, 120, 0, 16)
	phaseLabel.Position = UDim2.new(0.5, 0, 1, -16)
	phaseLabel.AnchorPoint = Vector2.new(0.5, 0)
	phaseLabel.BackgroundTransparency = 1
	phaseLabel.Text = "WAITING"
	phaseLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	phaseLabel.TextSize = 11
	phaseLabel.Font = Enum.Font.GothamBold
	phaseLabel.TextStrokeTransparency = 0.5
	phaseLabel.Parent = container

	-- Bravo team score (right)
	scoreBravoLabel = Instance.new("TextLabel")
	scoreBravoLabel.Name = "BravoScore"
	scoreBravoLabel.Size = UDim2.new(0, 50, 1, 0)
	scoreBravoLabel.Position = UDim2.new(1, -60, 0, 0)
	scoreBravoLabel.BackgroundTransparency = 1
	scoreBravoLabel.Text = "0"
	scoreBravoLabel.TextColor3 = Color3.fromRGB(255, 80, 50)
	scoreBravoLabel.TextSize = 24
	scoreBravoLabel.Font = Enum.Font.GothamBold
	scoreBravoLabel.TextXAlignment = Enum.TextXAlignment.Center
	scoreBravoLabel.TextStrokeTransparency = 0.5
	scoreBravoLabel.Parent = container

	-- Team name under score
	local bravoName = Instance.new("TextLabel")
	bravoName.Size = UDim2.new(0, 50, 0, 14)
	bravoName.Position = UDim2.new(1, -60, 1, -14)
	bravoName.BackgroundTransparency = 1
	bravoName.Text = Constants.TEAM_B
	bravoName.TextColor3 = Color3.fromRGB(255, 80, 50)
	bravoName.TextSize = 10
	bravoName.Font = Enum.Font.Gotham
	bravoName.TextXAlignment = Enum.TextXAlignment.Center
	bravoName.Parent = container
end

function RoundHud:Update(phase: string, timeRemaining: number, scores: { [string]: number })
	if not timerLabel or not phaseLabel then
		return
	end

	-- Format timer as mm:ss
	local minutes = math.floor(timeRemaining / 60)
	local seconds = timeRemaining % 60
	timerLabel.Text = string.format("%d:%02d", minutes, seconds)

	-- Phase text
	phaseLabel.Text = string.upper(phase)

	-- Color timer based on urgency
	if timeRemaining <= 10 and phase == "Active" then
		timerLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
	else
		timerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	-- Update scores
	if scores and scoreAlphaLabel and scoreBravoLabel then
		scoreAlphaLabel.Text = tostring(scores[Constants.TEAM_A] or 0)
		scoreBravoLabel.Text = tostring(scores[Constants.TEAM_B] or 0)
	end
end

return RoundHud
