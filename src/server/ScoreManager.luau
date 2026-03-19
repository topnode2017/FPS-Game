local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)

local ScoreManager = {}

local playerStats: { [Player]: { Kills: number, Deaths: number } } = {}
local teamScores: { [string]: number } = {}
local onScoreLimitReached: (() -> ())?

function ScoreManager:Init()
	teamScores[Constants.TEAM_A] = 0
	teamScores[Constants.TEAM_B] = 0

	Players.PlayerAdded:Connect(function(player)
		self:InitPlayer(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		playerStats[player] = nil
	end)

	for _, player in Players:GetPlayers() do
		self:InitPlayer(player)
	end
end

function ScoreManager:InitPlayer(player: Player)
	playerStats[player] = { Kills = 0, Deaths = 0 }

	-- Create leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = leaderstats

	local deaths = Instance.new("IntValue")
	deaths.Name = "Deaths"
	deaths.Value = 0
	deaths.Parent = leaderstats
end

function ScoreManager:AddKill(player: Player, team: string)
	local stats = playerStats[player]
	if not stats then
		return
	end

	stats.Kills += 1
	teamScores[team] = (teamScores[team] or 0) + 1

	-- Update leaderstats
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local killsVal = leaderstats:FindFirstChild("Kills")
		if killsVal then
			killsVal.Value = stats.Kills
		end
	end

	-- Check score limit
	if teamScores[team] >= Constants.SCORE_TO_WIN and onScoreLimitReached then
		onScoreLimitReached()
	end
end

function ScoreManager:AddDeath(player: Player)
	local stats = playerStats[player]
	if not stats then
		return
	end

	stats.Deaths += 1

	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local deathsVal = leaderstats:FindFirstChild("Deaths")
		if deathsVal then
			deathsVal.Value = stats.Deaths
		end
	end
end

function ScoreManager:GetTeamScores(): { [string]: number }
	return table.clone(teamScores)
end

function ScoreManager:GetPlayerStats(player: Player): { Kills: number, Deaths: number }?
	return playerStats[player]
end

function ScoreManager:ResetAll()
	teamScores[Constants.TEAM_A] = 0
	teamScores[Constants.TEAM_B] = 0

	for player, stats in playerStats do
		stats.Kills = 0
		stats.Deaths = 0

		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local killsVal = leaderstats:FindFirstChild("Kills")
			if killsVal then
				killsVal.Value = 0
			end
			local deathsVal = leaderstats:FindFirstChild("Deaths")
			if deathsVal then
				deathsVal.Value = 0
			end
		end
	end
end

function ScoreManager:SetOnScoreLimitReached(callback: () -> ())
	onScoreLimitReached = callback
end

function ScoreManager:GetWinningTeam(): string?
	local bestTeam = nil
	local bestScore = -1

	for team, score in teamScores do
		if score > bestScore then
			bestScore = score
			bestTeam = team
		end
	end

	return bestTeam
end

return ScoreManager
