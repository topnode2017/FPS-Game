local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Crosshair = {}

local container: Frame?
local lines: { Frame } = {}
local hitMarker: Frame?

local BASE_GAP = 8
local LINE_LENGTH = 12
local LINE_THICKNESS = 2

function Crosshair:Init(screenGui: ScreenGui)
	-- Center container
	container = Instance.new("Frame")
	container.Name = "Crosshair"
	container.Size = UDim2.new(0, 100, 0, 100)
	container.Position = UDim2.new(0.5, 0, 0.5, 0)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Parent = screenGui

	-- Create 4 crosshair lines (top, bottom, left, right)
	local directions = {
		{ offset = Vector2.new(0, -1), size = Vector2.new(LINE_THICKNESS, LINE_LENGTH) }, -- Top
		{ offset = Vector2.new(0, 1), size = Vector2.new(LINE_THICKNESS, LINE_LENGTH) }, -- Bottom
		{ offset = Vector2.new(-1, 0), size = Vector2.new(LINE_LENGTH, LINE_THICKNESS) }, -- Left
		{ offset = Vector2.new(1, 0), size = Vector2.new(LINE_LENGTH, LINE_THICKNESS) }, -- Right
	}

	for i, dir in directions do
		local line = Instance.new("Frame")
		line.Name = "Line" .. i
		line.Size = UDim2.new(0, dir.size.X, 0, dir.size.Y)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		line.BorderSizePixel = 0
		line.Parent = container

		local lineCorner = Instance.new("UICorner")
		lineCorner.CornerRadius = UDim.new(0, 1)
		lineCorner.Parent = line

		-- Outline/shadow
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(0, 0, 0)
		stroke.Thickness = 1
		stroke.Transparency = 0.5
		stroke.Parent = line

		table.insert(lines, line)
	end

	-- Hit marker (X shape, hidden by default)
	hitMarker = Instance.new("Frame")
	hitMarker.Name = "HitMarker"
	hitMarker.Size = UDim2.new(0, 30, 0, 30)
	hitMarker.Position = UDim2.new(0.5, 0, 0.5, 0)
	hitMarker.AnchorPoint = Vector2.new(0.5, 0.5)
	hitMarker.BackgroundTransparency = 1
	hitMarker.Visible = false
	hitMarker.Parent = screenGui

	-- Create X lines for hit marker
	for angle = 0, 1 do
		local hitLine = Instance.new("Frame")
		hitLine.Size = UDim2.new(0, 2, 0, 14)
		hitLine.Position = UDim2.new(0.5, 0, 0.5, 0)
		hitLine.AnchorPoint = Vector2.new(0.5, 0.5)
		hitLine.Rotation = 45 + angle * 90
		hitLine.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
		hitLine.BorderSizePixel = 0
		hitLine.Parent = hitMarker
	end

	-- Update crosshair spread based on movement
	RunService.RenderStepped:Connect(function()
		self:UpdateSpread()
	end)
end

function Crosshair:UpdateSpread()
	if not container or #lines < 4 then
		return
	end

	local localPlayer = Players.LocalPlayer
	local character = localPlayer.Character
	local gap = BASE_GAP

	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			-- Increase spread when moving
			local moveSpeed = humanoid.MoveDirection.Magnitude
			gap = BASE_GAP + moveSpeed * 10 + (humanoid.WalkSpeed - 16) * 0.3
		end
	end

	-- Position lines based on gap
	local center = 50 -- center of the 100x100 container

	-- Top
	lines[1].Position = UDim2.new(0, center, 0, center - gap - LINE_LENGTH / 2)
	-- Bottom
	lines[2].Position = UDim2.new(0, center, 0, center + gap + LINE_LENGTH / 2)
	-- Left
	lines[3].Position = UDim2.new(0, center - gap - LINE_LENGTH / 2, 0, center)
	-- Right
	lines[4].Position = UDim2.new(0, center + gap + LINE_LENGTH / 2, 0, center)
end

function Crosshair:ShowHitMarker()
	if not hitMarker then
		return
	end

	hitMarker.Visible = true

	task.delay(0.2, function()
		if hitMarker then
			hitMarker.Visible = false
		end
	end)
end

function Crosshair:SetVisible(visible: boolean)
	if container then
		container.Visible = visible
	end
end

return Crosshair
