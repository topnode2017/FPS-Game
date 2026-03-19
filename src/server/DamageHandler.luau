local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Remotes)

local DamageHandler = {}

local respawnTimers: { [Player]: thread } = {}

function DamageHandler:Init()
	-- Listen for respawn requests
	Remotes:GetEvent("RequestRespawn").OnServerEvent:Connect(function(player)
		self:RespawnPlayer(player)
	end)
end

function DamageHandler:ApplyDamage(attacker: Player, victim: Player, damage: number, weaponName: string)
	local character = victim.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	humanoid.Health -= damage

	-- Notify victim of damage
	Remotes:GetEvent("UpdateHealth"):FireClient(victim, {
		Health = humanoid.Health,
		MaxHealth = humanoid.MaxHealth,
	})

	-- Notify attacker (hit marker)
	Remotes:GetEvent("PlayerDamaged"):FireClient(attacker, {
		Damage = damage,
		VictimName = victim.Name,
	})

	if humanoid.Health <= 0 then
		self:HandleKill(attacker, victim, weaponName)
	end
end

function DamageHandler:HandleKill(killer: Player, victim: Player, weaponName: string)
	-- Broadcast kill to all players (kill feed)
	Remotes:GetEvent("PlayerKilled"):FireAllClients({
		KillerName = killer.Name,
		VictimName = victim.Name,
		WeaponName = weaponName,
	})

	-- Notify ScoreManager (will be wired up by GameManager)
	if self.OnKill then
		self.OnKill(killer, victim)
	end

	-- Start respawn timer
	self:StartRespawnTimer(victim)
end

function DamageHandler:StartRespawnTimer(player: Player)
	-- Cancel any existing timer
	if respawnTimers[player] then
		task.cancel(respawnTimers[player])
	end

	respawnTimers[player] = task.delay(Constants.RESPAWN_TIME, function()
		respawnTimers[player] = nil
		self:RespawnPlayer(player)
	end)
end

function DamageHandler:RespawnPlayer(player: Player)
	if respawnTimers[player] then
		task.cancel(respawnTimers[player])
		respawnTimers[player] = nil
	end

	player:LoadCharacter()
end

function DamageHandler:SetOnKill(callback: (Player, Player) -> ())
	self.OnKill = callback
end

-- Cleanup on player leave
function DamageHandler:CleanupPlayer(player: Player)
	if respawnTimers[player] then
		task.cancel(respawnTimers[player])
		respawnTimers[player] = nil
	end
end

return DamageHandler
