local TweenService = game:GetService("TweenService")

local KillFeed = {}

local container: Frame?
local MAX_ENTRIES = 5
local ENTRY_LIFETIME = 5

function KillFeed:Init(screenGui: ScreenGui)
	-- Container at top-right
	container = Instance.new("Frame")
	container.Name = "KillFeed"
	container.Size = UDim2.new(0, 300, 0, 150)
	container.Position = UDim2.new(1, -10, 0, 60)
	container.AnchorPoint = Vector2.new(1, 0)
	container.BackgroundTransparency = 1
	container.Parent = screenGui

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.Parent = container
end

function KillFeed:AddEntry(killerName: string, victimName: string, weaponName: string)
	if not container then
		return
	end

	-- Remove oldest if at capacity
	local children = {}
	for _, child in container:GetChildren() do
		if child:IsA("Frame") then
			table.insert(children, child)
		end
	end

	if #children >= MAX_ENTRIES then
		children[1]:Destroy()
	end

	-- Create entry frame
	local entry = Instance.new("Frame")
	entry.Name = "KillEntry"
	entry.Size = UDim2.new(1, 0, 0, 22)
	entry.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	entry.BackgroundTransparency = 0.5
	entry.BorderSizePixel = 0
	entry.LayoutOrder = tick()
	entry.Parent = container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 3)
	corner.Parent = entry

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.Parent = entry

	-- Kill text
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, 0, 1, 0)
	text.BackgroundTransparency = 1
	text.RichText = true
	text.Text = string.format(
		'<font color="rgb(100,180,255)">%s</font> <font color="rgb(180,180,180)">[%s]</font> <font color="rgb(255,100,100)">%s</font>',
		killerName,
		weaponName,
		victimName
	)
	text.TextColor3 = Color3.fromRGB(255, 255, 255)
	text.TextSize = 14
	text.Font = Enum.Font.GothamBold
	text.TextXAlignment = Enum.TextXAlignment.Right
	text.TextStrokeTransparency = 0.5
	text.Parent = entry

	-- Fade out and remove after lifetime
	task.delay(ENTRY_LIFETIME, function()
		if entry.Parent then
			local fadeOut = TweenService:Create(entry, TweenInfo.new(0.5), {
				BackgroundTransparency = 1,
			})
			local textFade = TweenService:Create(text, TweenInfo.new(0.5), {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			})
			fadeOut:Play()
			textFade:Play()
			fadeOut.Completed:Wait()
			entry:Destroy()
		end
	end)
end

return KillFeed
