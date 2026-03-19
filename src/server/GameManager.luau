local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local GameEnums = require(Shared.Enums)
local Remotes = require(Shared.Remotes)

local SpawnManager = require(script.Parent.SpawnManager)
local ScoreManager = require(script.Parent.ScoreManager)
local DamageHandler = require(script.Parent.DamageHandler)
local NPCManager = require(script.Parent.NPCManager)
local WeaponServer = require(script.Parent.WeaponServer)

local GameManager = {}

local currentPhase: string = GameEnums.GamePhase.Waiting
local timeRemaining: number = 0
local roundNumber: number = 0
local roundEndTriggered: boolean = false

function GameManager:Init()
	-- Wire up kill tracking
	DamageHandler:SetOnKill(function(killer: Player, victim: Player)
		local team = SpawnManager:GetTeam(killer)
		ScoreManager:AddKill(killer, team)
		ScoreManager:AddDeath(victim)
	end)

	-- Wire up NPC kill scoring
	WeaponServer.OnNPCKill = function(killer: Player)
		local team = SpawnManager:GetTeam(killer)
		ScoreManager:AddKill(killer, team)
	end

	-- Wire up score limit
	ScoreManager:SetOnScoreLimitReached(function()
		if currentPhase == GameEnums.GamePhase.Active and not roundEndTriggered then
			roundEndTriggered = true
			self:EndRound()
		end
	end)

	-- Handle late joiners
	Remotes:GetFunction("GetRoundState").OnServerInvoke = function()
		return {
			Phase = currentPhase,
			TimeRemaining = timeRemaining,
			Scores = ScoreManager:GetTeamScores(),
			RoundNumber = roundNumber,
		}
	end

	-- Start the game loop
	task.spawn(function()
		self:GameLoop()
	end)
end

function GameManager:GameLoop()
	while true do
		-- WAITING: Wait for enough players
		self:SetPhase(GameEnums.GamePhase.Waiting)

		while #Players:GetPlayers() < Constants.MIN_PLAYERS_TO_START do
			task.wait(1)
		end

		-- WARMUP
		roundNumber += 1
		roundEndTriggered = false
		ScoreManager:ResetAll()
		SpawnManager:AssignTeams()
		SpawnManager:SpawnAllPlayers()
		NPCManager:SpawnNPCs(Constants.NPC_COUNT)

		self:SetPhase(GameEnums.GamePhase.Warmup)
		self:RunTimer(Constants.WARMUP_DURATION)

		-- ACTIVE
		self:SetPhase(GameEnums.GamePhase.Active)
		self:RunTimer(Constants.ROUND_DURATION)

		-- ENDED
		if not roundEndTriggered then
			self:EndRound()
		end

		self:RunTimer(Constants.END_DURATION)
	end
end

function GameManager:EndRound()
	NPCManager:CleanupNPCs()
	self:SetPhase(GameEnums.GamePhase.Ended)

	-- Broadcast final scores
	self:BroadcastState()
end

function GameManager:SetPhase(phase: string)
	currentPhase = phase

	if phase == GameEnums.GamePhase.Warmup then
		timeRemaining = Constants.WARMUP_DURATION
	elseif phase == GameEnums.GamePhase.Active then
		timeRemaining = Constants.ROUND_DURATION
	elseif phase == GameEnums.GamePhase.Ended then
		timeRemaining = Constants.END_DURATION
	else
		timeRemaining = 0
	end

	self:BroadcastState()
end

function GameManager:BroadcastState()
	Remotes:GetEvent("RoundStateChanged"):FireAllClients({
		Phase = currentPhase,
		TimeRemaining = timeRemaining,
		Scores = ScoreManager:GetTeamScores(),
		RoundNumber = roundNumber,
	})
end

function GameManager:RunTimer(duration: number)
	timeRemaining = duration

	while timeRemaining > 0 do
		task.wait(1)
		timeRemaining -= 1

		-- Broadcast every second for timer updates
		self:BroadcastState()

		-- Early exit if round was ended by score limit
		if roundEndTriggered and currentPhase == GameEnums.GamePhase.Active then
			return
		end
	end
end

return GameManager
