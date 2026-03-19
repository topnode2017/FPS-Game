local TweenService = game:GetService("TweenService")

local HealthBar = {}

local container: Frame?
local bar: Frame?
local label: TextLabel?

function HealthBar:Init(screenGui: ScreenGui)
	-- Container at bottom-left
	container = Instance.new("Frame")
	container.Name = "HealthBar"
	container.Size = UDim2.new(0, 250, 0, 30)
	container.Position = UDim2.new(0, 20, 1, -60)
	container.AnchorPoint = Vector2.new(0, 1)
	container.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	container.BackgroundTransparency = 0.3
	container.BorderSizePixel = 0
	container.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = container

	-- Health fill bar
	bar = Instance.new("Frame")
	bar.Name = "Fill"
	bar.Size = UDim2.new(1, -4, 1, -4)
	bar.Position = UDim2.new(0, 2, 0, 2)
	bar.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
	bar.BorderSizePixel = 0
	bar.Parent = container

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 3)
	barCorner.Parent = bar

	-- Health text
	label = Instance.new("TextLabel")
	label.Name = "HealthText"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "100"
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 16
	label.Font = Enum.Font.GothamBold
	label.TextStrokeTransparency = 0.5
	label.Parent = container
end

function HealthBar:SetHealth(current: number, max: number)
	if not bar or not label then
		return
	end

	local ratio = math.clamp(current / max, 0, 1)

	-- Tween the bar width
	TweenService:Create(bar, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
		Size = UDim2.new(ratio, -4, 1, -4),
	}):Play()

	-- Color based on health percentage
	local color
	if ratio > 0.6 then
		color = Color3.fromRGB(0, 200, 0) -- Green
	elseif ratio > 0.3 then
		color = Color3.fromRGB(255, 200, 0) -- Yellow
	else
		color = Color3.fromRGB(255, 50, 50) -- Red
	end

	TweenService:Create(bar, TweenInfo.new(0.2), {
		BackgroundColor3 = color,
	}):Play()

	label.Text = tostring(math.ceil(current))
end

return HealthBar
