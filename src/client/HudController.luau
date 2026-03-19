local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local Remotes = require(Shared.Remotes)

local HealthBar = require(script.Parent.ui.HealthBar)
local AmmoCounter = require(script.Parent.ui.AmmoCounter)
local Crosshair = require(script.Parent.ui.Crosshair)
local KillFeed = require(script.Parent.ui.KillFeed)
local RoundHud = require(script.Parent.ui.RoundHud)
local DeathScreen = require(script.Parent.ui.DeathScreen)

local HudController = {}

local localPlayer = Players.LocalPlayer
local screenGui: ScreenGui?

function HudController:Init()
	-- Create main ScreenGui
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "FPSHud"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = localPlayer.PlayerGui

	-- Initialize all HUD components
	HealthBar:Init(screenGui)
	AmmoCounter:Init(screenGui)
	Crosshair:Init(screenGui)
	KillFeed:Init(screenGui)
	RoundHud:Init(screenGui)
	DeathScreen:Init(screenGui)

	-- Listen for server events
	Remotes:GetEvent("UpdateHealth").OnClientEvent:Connect(function(data)
		HealthBar:SetHealth(data.Health, data.MaxHealth)
	end)

	Remotes:GetEvent("UpdateAmmo").OnClientEvent:Connect(function(data)
		AmmoCounter:SetAmmo(data.Mag, data.Reserve)
	end)

	Remotes:GetEvent("PlayerKilled").OnClientEvent:Connect(function(data)
		KillFeed:AddEntry(data.KillerName, data.VictimName, data.WeaponName)

		-- Show death screen if we are the victim
		if data.VictimName == localPlayer.Name then
			DeathScreen:Show(data.KillerName, Constants.RESPAWN_TIME)
		end
	end)

	Remotes:GetEvent("RoundStateChanged").OnClientEvent:Connect(function(data)
		RoundHud:Update(data.Phase, data.TimeRemaining, data.Scores)
	end)

	Remotes:GetEvent("PlayerDamaged").OnClientEvent:Connect(function(_data)
		Crosshair:ShowHitMarker()
	end)

	-- Character setup for health tracking
	localPlayer.CharacterAdded:Connect(function(character)
		DeathScreen:Hide()
		HealthBar:SetHealth(Constants.MAX_HEALTH, Constants.MAX_HEALTH)

		local humanoid = character:WaitForChild("Humanoid")
		humanoid.HealthChanged:Connect(function(newHealth)
			HealthBar:SetHealth(newHealth, humanoid.MaxHealth)
		end)
	end)

	-- Fetch initial round state
	task.spawn(function()
		local state = Remotes:GetFunction("GetRoundState"):InvokeServer()
		if state then
			RoundHud:Update(state.Phase, state.TimeRemaining, state.Scores)
		end
	end)
end

return HudController
