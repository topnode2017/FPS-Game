local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Remotes)

local SpawnManager = {}

local teamAssignments: { [Player]: string } = {}

function SpawnManager:Init()
	Players.PlayerRemoving:Connect(function(player)
		teamAssignments[player] = nil
	end)
end

function SpawnManager:AssignTeams()
	local players = Players:GetPlayers()
	teamAssignments = {}

	for i, player in players do
		if i % 2 == 1 then
			teamAssignments[player] = Constants.TEAM_A
		else
			teamAssignments[player] = Constants.TEAM_B
		end
	end
end

function SpawnManager:GetTeam(player: Player): string
	return teamAssignments[player] or Constants.TEAM_A
end

function SpawnManager:SetTeam(player: Player, team: string)
	teamAssignments[player] = team
end

function SpawnManager:GetSpawnCFrame(player: Player): CFrame
	local team = self:GetTeam(player)
	local tag = "SpawnPoint_" .. team
	local spawnPoints = CollectionService:GetTagged(tag)

	if #spawnPoints == 0 then
		-- Fallback: use any SpawnLocation in workspace
		local fallbacks = {}
		for _, obj in workspace:GetDescendants() do
			if obj:IsA("SpawnLocation") then
				table.insert(fallbacks, obj)
			end
		end
		if #fallbacks > 0 then
			return fallbacks[math.random(#fallbacks)].CFrame + Vector3.new(0, 3, 0)
		end
		-- Last resort
		return CFrame.new(0, 10, 0)
	end

	-- Pick spawn farthest from enemies
	local bestSpawn = spawnPoints[1]
	local bestMinDist = 0

	for _, spawn in spawnPoints do
		local minEnemyDist = math.huge

		for _, otherPlayer in Players:GetPlayers() do
			if otherPlayer ~= player and self:GetTeam(otherPlayer) ~= team then
				local otherChar = otherPlayer.Character
				if otherChar then
					local rootPart = otherChar:FindFirstChild("HumanoidRootPart")
					if rootPart then
						local dist = (spawn.Position - rootPart.Position).Magnitude
						minEnemyDist = math.min(minEnemyDist, dist)
					end
				end
			end
		end

		if minEnemyDist > bestMinDist then
			bestMinDist = minEnemyDist
			bestSpawn = spawn
		end
	end

	return bestSpawn.CFrame + Vector3.new(0, 3, 0)
end

function SpawnManager:SpawnPlayer(player: Player)
	local spawnCFrame = self:GetSpawnCFrame(player)

	player:LoadCharacter()

	-- Wait for character to load
	local character = player.Character or player.CharacterAdded:Wait()
	local rootPart = character:WaitForChild("HumanoidRootPart", 5)
	if rootPart then
		rootPart.CFrame = spawnCFrame
	end

	-- Notify client of team and spawn info
	Remotes:GetEvent("SpawnPlayer"):FireClient(player, {
		SpawnCFrame = spawnCFrame,
		Team = self:GetTeam(player),
	})
end

function SpawnManager:SpawnAllPlayers()
	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:SpawnPlayer(player)
		end)
	end
end

function SpawnManager:GetTeamAssignments(): { [Player]: string }
	return teamAssignments
end

return SpawnManager
