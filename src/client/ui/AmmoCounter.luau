local AmmoCounter = {}

local container: Frame?
local magLabel: TextLabel?
local reserveLabel: TextLabel?

function AmmoCounter:Init(screenGui: ScreenGui)
	-- Container at bottom-right
	container = Instance.new("Frame")
	container.Name = "AmmoCounter"
	container.Size = UDim2.new(0, 160, 0, 50)
	container.Position = UDim2.new(1, -20, 1, -60)
	container.AnchorPoint = Vector2.new(1, 1)
	container.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	container.BackgroundTransparency = 0.3
	container.BorderSizePixel = 0
	container.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = container

	-- Magazine count (large)
	magLabel = Instance.new("TextLabel")
	magLabel.Name = "MagCount"
	magLabel.Size = UDim2.new(0.6, 0, 1, 0)
	magLabel.Position = UDim2.new(0, 10, 0, 0)
	magLabel.BackgroundTransparency = 1
	magLabel.Text = "30"
	magLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	magLabel.TextSize = 28
	magLabel.Font = Enum.Font.GothamBold
	magLabel.TextXAlignment = Enum.TextXAlignment.Right
	magLabel.TextStrokeTransparency = 0.5
	magLabel.Parent = container

	-- Separator
	local sep = Instance.new("TextLabel")
	sep.Name = "Separator"
	sep.Size = UDim2.new(0, 20, 1, 0)
	sep.Position = UDim2.new(0.6, 10, 0, 0)
	sep.BackgroundTransparency = 1
	sep.Text = "|"
	sep.TextColor3 = Color3.fromRGB(150, 150, 150)
	sep.TextSize = 24
	sep.Font = Enum.Font.Gotham
	sep.TextStrokeTransparency = 0.5
	sep.Parent = container

	-- Reserve count (smaller)
	reserveLabel = Instance.new("TextLabel")
	reserveLabel.Name = "ReserveCount"
	reserveLabel.Size = UDim2.new(0.3, 0, 1, 0)
	reserveLabel.Position = UDim2.new(0.7, 10, 0, 0)
	reserveLabel.BackgroundTransparency = 1
	reserveLabel.Text = "120"
	reserveLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	reserveLabel.TextSize = 20
	reserveLabel.Font = Enum.Font.Gotham
	reserveLabel.TextXAlignment = Enum.TextXAlignment.Left
	reserveLabel.TextStrokeTransparency = 0.5
	reserveLabel.Parent = container
end

function AmmoCounter:SetAmmo(mag: number, reserve: number)
	if not magLabel or not reserveLabel then
		return
	end

	magLabel.Text = tostring(mag)
	reserveLabel.Text = tostring(reserve)

	-- Flash red when empty
	if mag <= 0 then
		magLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
	else
		magLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
end

return AmmoCounter
