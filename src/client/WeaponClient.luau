local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WeaponConfigs = require(Shared.WeaponConfigs)
local Remotes = require(Shared.Remotes)

local InputManager = require(script.Parent.InputManager)
local CameraController = require(script.Parent.CameraController)
local PlayerController = require(script.Parent.PlayerController)
local ViewmodelManager = require(script.Parent.ViewmodelManager)
local WeaponSounds = require(script.Parent.WeaponSounds)

local WeaponClient = {}

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Weapon state
local currentWeaponId = "AssaultRifle"
local currentSlot = 1
local ammoMag = 30
local ammoReserve = 120
local isReloading = false

-- Fire control
local lastFireTime = 0

-- Loadout
local LOADOUT = {
	[1] = "AssaultRifle",
	[2] = "Pistol",
	[3] = "RocketLauncher",
}

function WeaponClient:Init()
	ViewmodelManager:Init()
	WeaponSounds:Init()

	-- Listen for ammo updates from server
	Remotes:GetEvent("UpdateAmmo").OnClientEvent:Connect(function(data)
		ammoMag = data.Mag
		ammoReserve = data.Reserve
	end)

	-- Wire up input callbacks
	InputManager:SetOnReload(function()
		self:Reload()
	end)

	InputManager:SetOnWeaponSwap(function(slot: number)
		self:SwapWeapon(slot)
	end)

	-- Fire loop
	RunService.Heartbeat:Connect(function(dt)
		self:UpdateFiring(dt)
	end)

	-- Reset state on respawn
	localPlayer.CharacterAdded:Connect(function()
		isReloading = false
		currentSlot = 1
		currentWeaponId = LOADOUT[1]
		PlayerController:SetWeapon(currentWeaponId)
		ViewmodelManager:EquipWeapon(currentWeaponId)
	end)

	-- Equip initial viewmodel
	ViewmodelManager:EquipWeapon(currentWeaponId)
end

function WeaponClient:UpdateFiring(_dt: number)
	if not InputManager:IsFireHeld() then
		return
	end

	local config = WeaponConfigs[currentWeaponId]
	if not config then
		return
	end

	-- Check fire mode
	if config.WeaponType == "Semi" or config.WeaponType == "Projectile" then
		return -- Semi-auto and projectile are handled by onFireStart
	end

	self:TryFire()
end

function WeaponClient:TryFire()
	local config = WeaponConfigs[currentWeaponId]
	if not config then
		return
	end

	-- Can't fire while reloading
	if isReloading then
		return
	end

	-- Check ammo
	if ammoMag <= 0 then
		-- Auto reload
		self:Reload()
		return
	end

	-- Check fire rate
	local now = tick()
	local minInterval = 60 / config.FireRate
	if now - lastFireTime < minInterval then
		return
	end
	lastFireTime = now

	-- Get camera ray
	local origin = camera.CFrame.Position
	local direction = camera.CFrame.LookVector

	-- Apply client-side spread for visual feedback
	local spread = CameraController:IsADS() and config.SpreadADS or config.Spread
	if spread > 0 then
		local spreadRad = math.rad(spread)
		local spreadX = (math.random() - 0.5) * 2 * spreadRad
		local spreadY = (math.random() - 0.5) * 2 * spreadRad
		direction = (CFrame.new(Vector3.zero, direction) * CFrame.Angles(spreadX, spreadY, 0)).LookVector
	end

	-- Deduct local ammo (server will also track)
	ammoMag -= 1

	-- Branch by weapon type
	if config.WeaponType == "Projectile" then
		-- Projectile weapon (rocket launcher)
		Remotes:GetEvent("FireProjectile"):FireServer({
			origin = origin,
			direction = camera.CFrame.LookVector,
			weaponName = currentWeaponId,
			timestamp = now,
		})

		self:PlayMuzzleFlash()
		WeaponSounds:PlayFire(currentWeaponId)
		ViewmodelManager:PlayFireAnimation()
		CameraController:ApplyRecoil(0, 1.5)
		return
	end

	-- Hitscan fire remote
	Remotes:GetEvent("FireWeapon"):FireServer({
		origin = origin,
		direction = direction,
		weaponName = currentWeaponId,
		timestamp = now,
	})

	-- Visual effects
	self:PlayMuzzleFlash()
	WeaponSounds:PlayFire(currentWeaponId)
	ViewmodelManager:PlayFireAnimation()
	self:CreateBulletTracer(origin, direction, config.Range)

	-- Apply recoil
	local recoilIndex = (config.MagSize - ammoMag) % #config.RecoilPattern + 1
	local recoil = config.RecoilPattern[recoilIndex]
	CameraController:ApplyRecoil(recoil.X, recoil.Y)
end

function WeaponClient:PlayMuzzleFlash()
	-- Create a quick light flash at the camera
	local light = Instance.new("PointLight")
	light.Brightness = 3
	light.Range = 15
	light.Color = Color3.fromRGB(255, 200, 100)
	light.Parent = camera
	Debris:AddItem(light, 0.05)
end

function WeaponClient:CreateBulletTracer(origin: Vector3, direction: Vector3, range: number)
	local tracer = Instance.new("Part")
	tracer.Name = "BulletTracer"
	tracer.Size = Vector3.new(0.1, 0.1, 3)
	tracer.Color = Color3.fromRGB(255, 220, 100)
	tracer.Material = Enum.Material.Neon
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.CastShadow = false

	local endPos = origin + direction * range

	-- Raycast to find actual hit point
	local rayParams = RaycastParams.new()
	local character = localPlayer.Character
	if character then
		rayParams.FilterDescendantsInstances = { character }
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
	end

	local result = workspace:Raycast(origin, direction * range, rayParams)
	if result then
		endPos = result.Position
	end

	local mid = (origin + endPos) / 2
	local dist = (origin - endPos).Magnitude

	tracer.Size = Vector3.new(0.05, 0.05, math.min(dist, 3))
	tracer.CFrame = CFrame.lookAt(mid, endPos)
	tracer.Parent = workspace

	-- Animate tracer
	task.spawn(function()
		local speed = 500
		local travelTime = dist / speed
		local elapsed = 0

		while elapsed < travelTime do
			elapsed += task.wait()
			local alpha = math.min(elapsed / travelTime, 1)
			local pos = origin:Lerp(endPos, alpha)
			tracer.CFrame = CFrame.lookAt(pos, endPos)
			tracer.Transparency = alpha
		end

		tracer:Destroy()
	end)
end

function WeaponClient:Reload()
	if isReloading then
		return
	end

	local config = WeaponConfigs[currentWeaponId]
	if not config then
		return
	end

	if ammoMag >= config.MagSize or ammoReserve <= 0 then
		return
	end

	isReloading = true

	Remotes:GetEvent("ReloadWeapon"):FireServer({
		weaponName = currentWeaponId,
	})

	WeaponSounds:PlayReload(currentWeaponId)
	ViewmodelManager:PlayReloadAnimation(config.ReloadTime)

	-- Wait for reload time
	task.delay(config.ReloadTime, function()
		isReloading = false
	end)
end

function WeaponClient:SwapWeapon(slot: number)
	if slot == currentSlot then
		return
	end

	local weaponId = LOADOUT[slot]
	if not weaponId then
		return
	end

	isReloading = false
	currentSlot = slot
	currentWeaponId = weaponId

	PlayerController:SetWeapon(currentWeaponId)
	ViewmodelManager:EquipWeapon(currentWeaponId)

	Remotes:GetEvent("EquipWeapon"):FireServer({
		weaponName = currentWeaponId,
	})

	-- Server will send authoritative ammo via UpdateAmmo
end

-- Public getters for HUD
function WeaponClient:GetCurrentWeaponId(): string
	return currentWeaponId
end

function WeaponClient:GetAmmo(): (number, number)
	return ammoMag, ammoReserve
end

function WeaponClient:IsReloading(): boolean
	return isReloading
end

function WeaponClient:GetCurrentSlot(): number
	return currentSlot
end

-- Wire up semi-auto and projectile fire on click
InputManager:SetOnFireStart(function()
	local config = WeaponConfigs[currentWeaponId]
	if config and (config.WeaponType == "Semi" or config.WeaponType == "Projectile") then
		WeaponClient:TryFire()
	end
end)

return WeaponClient
