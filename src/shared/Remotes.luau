local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local REMOTE_EVENTS = {
	"FireWeapon",
	"ReloadWeapon",
	"EquipWeapon",
	"PlayerDamaged",
	"PlayerKilled",
	"UpdateHealth",
	"UpdateAmmo",
	"RoundStateChanged",
	"SpawnPlayer",
	"RequestRespawn",
	"FireProjectile",
}

local REMOTE_FUNCTIONS = {
	"GetRoundState",
	"GetWeaponConfigs",
}

local Remotes = {}

local remotesFolder: Folder

if RunService:IsServer() then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage

	for _, name in REMOTE_EVENTS do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotesFolder
	end

	for _, name in REMOTE_FUNCTIONS do
		local remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = remotesFolder
	end
else
	remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
end

function Remotes:GetEvent(name: string): RemoteEvent
	return remotesFolder:FindFirstChild(name) :: RemoteEvent
end

function Remotes:GetFunction(name: string): RemoteFunction
	return remotesFolder:FindFirstChild(name) :: RemoteFunction
end

return Remotes
