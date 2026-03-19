local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Spring = require(Shared.Spring)

local CameraController = require(script.Parent.CameraController)
local InputManager = require(script.Parent.InputManager)

local ViewmodelManager = {}

local camera = workspace.CurrentCamera

-- State
local currentModel: Model? = nil
local muzzlePart: Part? = nil

-- Offsets
local BASE_OFFSET = CFrame.new(0.5, -0.5, -1.5)
local ADS_OFFSET = CFrame.new(0, -0.35, -1.2)
local currentOffset = BASE_OFFSET

-- Springs
local kickSpring = Spring.new(Vector3.zero)
kickSpring.Speed = 20
kickSpring.Damper = 0.6

local swaySpring = Spring.new(Vector3.zero)
swaySpring.Speed = 12
swaySpring.Damper = 0.5

-- Reload animation state
local reloadAnimating = false
local reloadAlpha = 0
local reloadDuration = 0

-- Helper: weld a part to a root part
local function weldPart(root: Part, part: Part)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = part
	weld.Parent = root
end

-- Helper: create a Part with common settings
local function makePart(parent: Model, name: string, size: Vector3, color: Color3, offset: CFrame, root: Part): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.CFrame = root.CFrame * offset
	part.Parent = parent
	weldPart(root, part)
	return part
end

--== WEAPON BUILDERS ==--

local BUILDERS: { [string]: () -> Model } = {}

function BUILDERS.AssaultRifle(): Model
	local model = Instance.new("Model")
	model.Name = "VM_AssaultRifle"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(0.25, 0.3, 2.0)
	body.Color = Color3.fromRGB(60, 60, 60)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.CastShadow = false
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	makePart(model, "Barrel", Vector3.new(0.15, 0.15, 1.5), Color3.fromRGB(30, 30, 30), CFrame.new(0, 0, -1.75), body)
	makePart(model, "Magazine", Vector3.new(0.15, 0.5, 0.15), Color3.fromRGB(40, 40, 40), CFrame.new(0, -0.35, 0.2), body)
	makePart(model, "Stock", Vector3.new(0.2, 0.25, 0.6), Color3.fromRGB(80, 60, 40), CFrame.new(0, 0, 1.3), body)

	local muzzle = Instance.new("Part")
	muzzle.Name = "Muzzle"
	muzzle.Size = Vector3.new(0.1, 0.1, 0.1)
	muzzle.Transparency = 1
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CastShadow = false
	muzzle.CFrame = body.CFrame * CFrame.new(0, 0, -2.5)
	muzzle.Parent = model
	weldPart(body, muzzle)

	return model
end

function BUILDERS.SMG(): Model
	local model = Instance.new("Model")
	model.Name = "VM_SMG"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(0.2, 0.25, 1.5)
	body.Color = Color3.fromRGB(40, 40, 40)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.CastShadow = false
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	makePart(model, "Barrel", Vector3.new(0.12, 0.12, 0.8), Color3.fromRGB(25, 25, 25), CFrame.new(0, 0, -1.15), body)
	makePart(model, "Magazine", Vector3.new(0.12, 0.4, 0.12), Color3.fromRGB(35, 35, 35), CFrame.new(0, -0.3, 0.1), body)

	local muzzle = Instance.new("Part")
	muzzle.Name = "Muzzle"
	muzzle.Size = Vector3.new(0.1, 0.1, 0.1)
	muzzle.Transparency = 1
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CastShadow = false
	muzzle.CFrame = body.CFrame * CFrame.new(0, 0, -1.55)
	muzzle.Parent = model
	weldPart(body, muzzle)

	return model
end

function BUILDERS.Shotgun(): Model
	local model = Instance.new("Model")
	model.Name = "VM_Shotgun"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(0.3, 0.3, 1.8)
	body.Color = Color3.fromRGB(100, 70, 40)
	body.Material = Enum.Material.Wood
	body.Anchored = true
	body.CanCollide = false
	body.CastShadow = false
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	makePart(model, "Barrel", Vector3.new(0.2, 0.2, 1.2), Color3.fromRGB(50, 50, 50), CFrame.new(0, 0.05, -1.5), body)
	makePart(model, "Pump", Vector3.new(0.22, 0.18, 0.4), Color3.fromRGB(80, 55, 30), CFrame.new(0, -0.05, -0.8), body)
	makePart(model, "Stock", Vector3.new(0.25, 0.2, 0.5), Color3.fromRGB(90, 65, 35), CFrame.new(0, 0, 1.15), body)

	local muzzle = Instance.new("Part")
	muzzle.Name = "Muzzle"
	muzzle.Size = Vector3.new(0.1, 0.1, 0.1)
	muzzle.Transparency = 1
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CastShadow = false
	muzzle.CFrame = body.CFrame * CFrame.new(0, 0.05, -2.1)
	muzzle.Parent = model
	weldPart(body, muzzle)

	return model
end

function BUILDERS.Sniper(): Model
	local model = Instance.new("Model")
	model.Name = "VM_Sniper"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(0.2, 0.25, 2.5)
	body.Color = Color3.fromRGB(60, 70, 50)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.CastShadow = false
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	makePart(model, "Barrel", Vector3.new(0.1, 0.1, 2.0), Color3.fromRGB(35, 35, 35), CFrame.new(0, 0, -2.25), body)
	makePart(model, "Scope", Vector3.new(0.18, 0.2, 0.3), Color3.fromRGB(20, 20, 20), CFrame.new(0, 0.22, -0.3), body)
	makePart(model, "Stock", Vector3.new(0.18, 0.2, 0.7), Color3.fromRGB(70, 80, 55), CFrame.new(0, 0, 1.6), body)

	local muzzle = Instance.new("Part")
	muzzle.Name = "Muzzle"
	muzzle.Size = Vector3.new(0.1, 0.1, 0.1)
	muzzle.Transparency = 1
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CastShadow = false
	muzzle.CFrame = body.CFrame * CFrame.new(0, 0, -3.25)
	muzzle.Parent = model
	weldPart(body, muzzle)

	return model
end

function BUILDERS.Pistol(): Model
	local model = Instance.new("Model")
	model.Name = "VM_Pistol"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(0.15, 0.2, 0.8)
	body.Color = Color3.fromRGB(30, 30, 30)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.CastShadow = false
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	makePart(model, "Barrel", Vector3.new(0.1, 0.1, 0.5), Color3.fromRGB(20, 20, 20), CFrame.new(0, 0.02, -0.65), body)
	makePart(model, "Grip", Vector3.new(0.12, 0.35, 0.15), Color3.fromRGB(25, 25, 25), CFrame.new(0, -0.25, 0.2), body)

	local muzzle = Instance.new("Part")
	muzzle.Name = "Muzzle"
	muzzle.Size = Vector3.new(0.1, 0.1, 0.1)
	muzzle.Transparency = 1
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CastShadow = false
	muzzle.CFrame = body.CFrame * CFrame.new(0, 0.02, -0.9)
	muzzle.Parent = model
	weldPart(body, muzzle)

	return model
end

function BUILDERS.RocketLauncher(): Model
	local model = Instance.new("Model")
	model.Name = "VM_RocketLauncher"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(0.4, 0.4, 2.0)
	body.Color = Color3.fromRGB(70, 85, 55)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.CastShadow = false
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	makePart(model, "Grip", Vector3.new(0.15, 0.3, 0.15), Color3.fromRGB(40, 40, 40), CFrame.new(0, -0.3, 0.3), body)
	makePart(model, "Sight", Vector3.new(0.1, 0.15, 0.2), Color3.fromRGB(50, 50, 50), CFrame.new(0, 0.28, -0.2), body)
	makePart(model, "RearCap", Vector3.new(0.35, 0.35, 0.1), Color3.fromRGB(55, 70, 45), CFrame.new(0, 0, 1.05), body)

	local muzzle = Instance.new("Part")
	muzzle.Name = "Muzzle"
	muzzle.Size = Vector3.new(0.1, 0.1, 0.1)
	muzzle.Transparency = 1
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CastShadow = false
	muzzle.CFrame = body.CFrame * CFrame.new(0, 0, -1.0)
	muzzle.Parent = model
	weldPart(body, muzzle)

	return model
end

--== MODULE FUNCTIONS ==--

function ViewmodelManager:Init()
	RunService:BindToRenderStep("Viewmodel", Enum.RenderPriority.Camera.Value + 1, function(dt)
		self:Update(dt)
	end)
end

function ViewmodelManager:EquipWeapon(weaponId: string)
	-- Destroy old model
	if currentModel then
		currentModel:Destroy()
		currentModel = nil
		muzzlePart = nil
	end

	local builder = BUILDERS[weaponId]
	if not builder then
		return
	end

	local model = builder()
	model.Parent = camera
	currentModel = model
	muzzlePart = model:FindFirstChild("Muzzle") :: Part?

	-- Reset springs
	kickSpring:Reset()
	swaySpring:Reset()
	reloadAnimating = false
end

function ViewmodelManager:Update(dt: number)
	if not currentModel or not currentModel.PrimaryPart then
		return
	end

	-- Hide in third person
	if not CameraController:IsFirstPerson() then
		if currentModel.Parent ~= nil then
			currentModel.Parent = nil
		end
		kickSpring:Update(dt)
		swaySpring:Update(dt)
		return
	end

	-- Show in first person
	if currentModel.Parent ~= camera then
		currentModel.Parent = camera
	end

	-- ADS offset lerp
	local targetOffset = if InputManager:IsADSHeld() then ADS_OFFSET else BASE_OFFSET
	currentOffset = currentOffset:Lerp(targetOffset, math.min(dt * 10, 1))

	-- Weapon sway from mouse movement
	local mouseDelta = UserInputService:GetMouseDelta()
	swaySpring:Impulse(Vector3.new(-mouseDelta.X * 0.002, -mouseDelta.Y * 0.002, 0))
	local swayOffset = swaySpring:Update(dt)

	-- Kick spring (fire recoil)
	local kickOffset = kickSpring:Update(dt)

	-- Reload tilt
	local reloadCFrame = CFrame.new()
	if reloadAnimating then
		reloadAlpha += dt / reloadDuration
		if reloadAlpha >= 1 then
			reloadAnimating = false
			reloadAlpha = 0
		else
			-- Smooth down and up tilt
			local tilt = math.sin(reloadAlpha * math.pi) * 0.5
			reloadCFrame = CFrame.Angles(tilt, 0, 0) * CFrame.new(0, -tilt * 0.3, 0)
		end
	end

	-- Final CFrame
	local finalCFrame = camera.CFrame
		* currentOffset
		* CFrame.new(swayOffset.X, swayOffset.Y, 0)
		* CFrame.new(0, kickOffset.Y * 0.1, kickOffset.Z * 0.1)
		* reloadCFrame

	currentModel.PrimaryPart.CFrame = finalCFrame
end

function ViewmodelManager:PlayFireAnimation()
	kickSpring:Impulse(Vector3.new(0, -0.3, 0.5))
end

function ViewmodelManager:PlayReloadAnimation(reloadTime: number)
	reloadAnimating = true
	reloadAlpha = 0
	reloadDuration = reloadTime
end

function ViewmodelManager:GetMuzzleCFrame(): CFrame
	if muzzlePart then
		return muzzlePart.CFrame
	end
	return camera.CFrame * CFrame.new(0, 0, -2)
end

return ViewmodelManager
