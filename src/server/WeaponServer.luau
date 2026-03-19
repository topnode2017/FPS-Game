local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local WeaponConfigs = require(Shared.WeaponConfigs)
local Remotes = require(Shared.Remotes)
local Util = require(Shared.Util)

local WeaponServer = {}

-- Per-player state
local playerWeapons: { [Player]: { equipped: string, ammo: { [string]: { mag: number, reserve: number } } } } = {}
local lastFireTime: { [Player]: number } = {}
local reloading: { [Player]: boolean } = {}

local DamageHandler: any = nil
local ProjectileManager: any = nil

function WeaponServer:Init()
	DamageHandler = require(script.Parent.DamageHandler)
	ProjectileManager = require(script.Parent.ProjectileManager)
	ProjectileManager:Init(DamageHandler, function(killer: Player)
		if self.OnNPCKill then
			self.OnNPCKill(killer)
		end
	end)

	Remotes:GetEvent("FireWeapon").OnServerEvent:Connect(function(player, data)
		self:HandleFire(player, data)
	end)

	Remotes:GetEvent("FireProjectile").OnServerEvent:Connect(function(player, data)
		self:HandleFireProjectile(player, data)
	end)

	Remotes:GetEvent("ReloadWeapon").OnServerEvent:Connect(function(player, data)
		self:HandleReload(player, data)
	end)

	Remotes:GetEvent("EquipWeapon").OnServerEvent:Connect(function(player, data)
		self:HandleEquip(player, data)
	end)

	Remotes:GetFunction("GetWeaponConfigs").OnServerInvoke = function()
		return WeaponConfigs
	end

	Players.PlayerAdded:Connect(function(player)
		self:InitPlayer(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:CleanupPlayer(player)
	end)

	-- Init existing players (for late server script start)
	for _, player in Players:GetPlayers() do
		self:InitPlayer(player)
	end
end

function WeaponServer:InitPlayer(player: Player)
	playerWeapons[player] = {
		equipped = "AssaultRifle",
		ammo = {},
	}

	-- Give default loadout
	for weaponId, config in WeaponConfigs do
		playerWeapons[player].ammo[weaponId] = {
			mag = config.MagSize,
			reserve = config.ReserveAmmo,
		}
	end

	lastFireTime[player] = 0

	-- Send initial ammo state when character loads
	player.CharacterAdded:Connect(function()
		task.wait(0.1)
		self:ResetAmmo(player)
		self:SendAmmoUpdate(player)
	end)
end

function WeaponServer:ResetAmmo(player: Player)
	if not playerWeapons[player] then
		return
	end
	for weaponId, config in WeaponConfigs do
		playerWeapons[player].ammo[weaponId] = {
			mag = config.MagSize,
			reserve = config.ReserveAmmo,
		}
	end
end

function WeaponServer:CleanupPlayer(player: Player)
	playerWeapons[player] = nil
	lastFireTime[player] = nil
	reloading[player] = nil
end

function WeaponServer:HandleFire(player: Player, data: { origin: Vector3, direction: Vector3, weaponName: string })
	-- Validate player state
	local weaponState = playerWeapons[player]
	if not weaponState then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	-- Validate weapon
	local weaponId = data.weaponName
	local config = WeaponConfigs[weaponId]
	if not config then
		return
	end

	if weaponState.equipped ~= weaponId then
		return
	end

	-- Check if reloading
	if reloading[player] then
		return
	end

	-- Validate fire rate
	local now = tick()
	local minInterval = (60 / config.FireRate) / Constants.FIRE_RATE_TOLERANCE
	if now - lastFireTime[player] < minInterval then
		return
	end
	lastFireTime[player] = now

	-- Check ammo
	local ammoState = weaponState.ammo[weaponId]
	if not ammoState or ammoState.mag <= 0 then
		return
	end

	-- Validate origin is near player's head
	local head = character:FindFirstChild("Head")
	if head then
		local distance = (data.origin - head.Position).Magnitude
		if distance > Constants.HIT_VALIDATION_TOLERANCE then
			return
		end
	end

	-- Deduct ammo
	ammoState.mag -= 1
	self:SendAmmoUpdate(player)

	-- Server raycast
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = { character }
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local pellets = config.PelletCount or 1
	for _ = 1, pellets do
		local direction = data.direction.Unit * config.Range

		-- Add server-side spread for shotguns
		if pellets > 1 then
			local spreadRad = math.rad(config.Spread)
			local spreadX = (math.random() - 0.5) * 2 * spreadRad
			local spreadY = (math.random() - 0.5) * 2 * spreadRad
			direction = (CFrame.new(Vector3.zero, direction) * CFrame.Angles(spreadX, spreadY, 0)).LookVector
				* config.Range
		end

		local result = workspace:Raycast(data.origin, direction, raycastParams)
		if result then
			local hitPart = result.Instance
			local hitModel, hitPlayer = Util.GetCharacterFromPart(hitPart)

			if hitPlayer and hitPlayer ~= player then
				-- Hit a real player
				local region = Util.GetHitRegion(hitPart.Name)
				local damage = Util.CalculateDamage(config.Damage, config.HeadshotMultiplier, region)
				DamageHandler:ApplyDamage(player, hitPlayer, damage, config.Name)
			elseif hitModel and not hitPlayer and CollectionService:HasTag(hitModel, "NPC") then
				-- Hit an NPC
				local npcHumanoid = hitModel:FindFirstChildOfClass("Humanoid")
				if npcHumanoid and npcHumanoid.Health > 0 then
					local region = Util.GetHitRegion(hitPart.Name)
					local damage = Util.CalculateDamage(config.Damage, config.HeadshotMultiplier, region)
					npcHumanoid.Health -= damage

					-- Hit marker for attacker
					Remotes:GetEvent("PlayerDamaged"):FireClient(player, {
						Damage = damage,
						VictimName = hitModel.Name,
					})

					if npcHumanoid.Health <= 0 then
						-- Kill feed + score
						Remotes:GetEvent("PlayerKilled"):FireAllClients({
							KillerName = player.Name,
							VictimName = hitModel.Name,
							WeaponName = config.Name,
						})

						if self.OnNPCKill then
							self.OnNPCKill(player)
						end
					end
				end
			end
		end
	end
end

function WeaponServer:HandleFireProjectile(
	player: Player,
	data: { origin: Vector3, direction: Vector3, weaponName: string }
)
	local weaponState = playerWeapons[player]
	if not weaponState then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local weaponId = data.weaponName
	local config = WeaponConfigs[weaponId]
	if not config then
		return
	end
	if config.WeaponType ~= "Projectile" then
		return
	end
	if weaponState.equipped ~= weaponId then
		return
	end
	if reloading[player] then
		return
	end

	local now = tick()
	local minInterval = (60 / config.FireRate) / Constants.FIRE_RATE_TOLERANCE
	if now - lastFireTime[player] < minInterval then
		return
	end
	lastFireTime[player] = now

	local ammoState = weaponState.ammo[weaponId]
	if not ammoState or ammoState.mag <= 0 then
		return
	end

	-- Validate origin near player head
	local head = character:FindFirstChild("Head")
	if head then
		if (data.origin - head.Position).Magnitude > Constants.HIT_VALIDATION_TOLERANCE then
			return
		end
	end

	-- Deduct ammo
	ammoState.mag -= 1
	self:SendAmmoUpdate(player)

	-- Fire the projectile
	ProjectileManager:FireRocket(player, data.origin, data.direction, config)
end

function WeaponServer:HandleReload(player: Player, data: { weaponName: string })
	local weaponState = playerWeapons[player]
	if not weaponState then
		return
	end

	local weaponId = data.weaponName
	local config = WeaponConfigs[weaponId]
	if not config then
		return
	end

	local ammoState = weaponState.ammo[weaponId]
	if not ammoState then
		return
	end

	-- Already full or no reserve ammo
	if ammoState.mag >= config.MagSize or ammoState.reserve <= 0 then
		return
	end

	-- Already reloading
	if reloading[player] then
		return
	end

	reloading[player] = true

	task.delay(config.ReloadTime, function()
		reloading[player] = false

		-- Re-validate player still exists
		if not playerWeapons[player] then
			return
		end
		local currentAmmo = playerWeapons[player].ammo[weaponId]
		if not currentAmmo then
			return
		end

		local needed = config.MagSize - currentAmmo.mag
		local toLoad = math.min(needed, currentAmmo.reserve)
		currentAmmo.mag += toLoad
		currentAmmo.reserve -= toLoad

		self:SendAmmoUpdate(player)
	end)
end

function WeaponServer:HandleEquip(player: Player, data: { weaponName: string })
	local weaponState = playerWeapons[player]
	if not weaponState then
		return
	end

	local weaponId = data.weaponName
	if not WeaponConfigs[weaponId] then
		return
	end

	weaponState.equipped = weaponId
	reloading[player] = false
	self:SendAmmoUpdate(player)
end

function WeaponServer:SendAmmoUpdate(player: Player)
	local weaponState = playerWeapons[player]
	if not weaponState then
		return
	end

	local weaponId = weaponState.equipped
	local ammoState = weaponState.ammo[weaponId]
	if not ammoState then
		return
	end

	Remotes:GetEvent("UpdateAmmo"):FireClient(player, {
		Mag = ammoState.mag,
		Reserve = ammoState.reserve,
		WeaponName = weaponId,
	})
end

return WeaponServer
