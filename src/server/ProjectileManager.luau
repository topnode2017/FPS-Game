local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)

local ProjectileManager = {}

local DamageHandler: any = nil
local OnNPCKill: ((Player) -> ())? = nil

-- Active projectiles
local activeProjectiles: {
	{
		part: Part,
		direction: Vector3,
		distance: number,
		maxRange: number,
		speed: number,
		owner: Player,
		damage: number,
		explosionRadius: number,
		weaponName: string,
	}
} = {}

function ProjectileManager:Init(damageHandler: any, onNPCKillCallback: ((Player) -> ())?)
	DamageHandler = damageHandler
	OnNPCKill = onNPCKillCallback

	RunService.Heartbeat:Connect(function(dt)
		self:UpdateProjectiles(dt)
	end)
end

function ProjectileManager:FireRocket(player: Player, origin: Vector3, direction: Vector3, config: any)
	local rocket = Instance.new("Part")
	rocket.Name = "Rocket"
	rocket.Size = Vector3.new(0.5, 0.5, 1.5)
	rocket.Color = Color3.fromRGB(80, 80, 80)
	rocket.Material = Enum.Material.Metal
	rocket.Anchored = true
	rocket.CanCollide = false
	rocket.CastShadow = false
	rocket.CFrame = CFrame.lookAt(origin, origin + direction)
	rocket.Parent = workspace

	-- Flame trail light
	local flame = Instance.new("PointLight")
	flame.Brightness = 2
	flame.Range = 10
	flame.Color = Color3.fromRGB(255, 100, 0)
	flame.Parent = rocket

	table.insert(activeProjectiles, {
		part = rocket,
		direction = direction.Unit,
		distance = 0,
		maxRange = config.Range or 500,
		speed = config.ProjectileSpeed or 120,
		owner = player,
		damage = config.Damage or 100,
		explosionRadius = config.ExplosionRadius or 20,
		weaponName = config.Name or "Rocket Launcher",
	})
end

function ProjectileManager:UpdateProjectiles(dt: number)
	local toRemove = {}

	for i, proj in activeProjectiles do
		-- Check if the rocket part still exists
		if not proj.part or not proj.part.Parent then
			table.insert(toRemove, i)
			continue
		end

		local step = proj.speed * dt
		local currentPos = proj.part.Position

		-- Raycast for this step
		local params = RaycastParams.new()
		local filterList = { proj.part }
		local character = proj.owner.Character
		if character then
			table.insert(filterList, character)
		end
		params.FilterDescendantsInstances = filterList
		params.FilterType = Enum.RaycastFilterType.Exclude

		local result = workspace:Raycast(currentPos, proj.direction * step, params)

		if result then
			-- Hit something — explode at hit point
			self:Explode(result.Position, proj)
			proj.part:Destroy()
			table.insert(toRemove, i)
		elseif proj.distance + step >= proj.maxRange then
			-- Max range — explode at current position
			local finalPos = currentPos + proj.direction * step
			self:Explode(finalPos, proj)
			proj.part:Destroy()
			table.insert(toRemove, i)
		else
			-- Move forward
			proj.distance += step
			local nextPos = currentPos + proj.direction * step
			proj.part.CFrame = CFrame.lookAt(nextPos, nextPos + proj.direction)
		end
	end

	-- Remove finished projectiles (reverse order)
	for i = #toRemove, 1, -1 do
		table.remove(activeProjectiles, toRemove[i])
	end
end

function ProjectileManager:Explode(position: Vector3, proj: any)
	-- Visual explosion (auto-replicates to all clients)
	local explosion = Instance.new("Explosion")
	explosion.Position = position
	explosion.BlastRadius = proj.explosionRadius
	explosion.BlastPressure = 0 -- We handle damage ourselves
	explosion.DestroyJointRadiusPercent = 0
	explosion.Parent = workspace

	local radius = proj.explosionRadius

	-- Damage players in radius
	for _, player in Players:GetPlayers() do
		if player == proj.owner then
			continue
		end
		if not player.Character then
			continue
		end

		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart or humanoid.Health <= 0 then
			continue
		end

		local dist = (rootPart.Position - position).Magnitude
		if dist > radius then
			continue
		end

		-- Line-of-sight check (skip if wall blocks)
		local losParams = RaycastParams.new()
		losParams.FilterDescendantsInstances = { proj.owner.Character, player.Character }
		losParams.FilterType = Enum.RaycastFilterType.Exclude
		local losResult = workspace:Raycast(position, (rootPart.Position - position).Unit * dist, losParams)
		if losResult then
			continue
		end

		-- Damage with linear falloff (minimum 20%)
		local falloff = 1 - (dist / radius)
		local damage = proj.damage * math.max(falloff, 0.2)
		DamageHandler:ApplyDamage(proj.owner, player, damage, proj.weaponName)
	end

	-- Damage NPCs in radius
	local npcFolder = workspace:FindFirstChild("NPCs")
	if npcFolder then
		for _, npc in npcFolder:GetChildren() do
			local humanoid = npc:FindFirstChildOfClass("Humanoid")
			local rootPart = npc:FindFirstChild("HumanoidRootPart")
			if not humanoid or not rootPart or humanoid.Health <= 0 then
				continue
			end
			if not CollectionService:HasTag(npc, "NPC") then
				continue
			end

			local dist = (rootPart.Position - position).Magnitude
			if dist > radius then
				continue
			end

			-- Line-of-sight check
			local losParams = RaycastParams.new()
			losParams.FilterDescendantsInstances = { npc }
			losParams.FilterType = Enum.RaycastFilterType.Exclude
			local losResult = workspace:Raycast(position, (rootPart.Position - position).Unit * dist, losParams)
			if losResult then
				continue
			end

			local falloff = 1 - (dist / radius)
			local damage = proj.damage * math.max(falloff, 0.2)
			humanoid.Health -= damage

			-- Hit marker for attacker
			Remotes:GetEvent("PlayerDamaged"):FireClient(proj.owner, {
				Damage = damage,
				VictimName = npc.Name,
			})

			if humanoid.Health <= 0 then
				Remotes:GetEvent("PlayerKilled"):FireAllClients({
					KillerName = proj.owner.Name,
					VictimName = npc.Name,
					WeaponName = proj.weaponName,
				})

				if OnNPCKill then
					OnNPCKill(proj.owner)
				end
			end
		end
	end
end

return ProjectileManager
