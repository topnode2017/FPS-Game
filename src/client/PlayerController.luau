local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)
local WeaponConfigs = require(Shared.WeaponConfigs)

local InputManager = require(script.Parent.InputManager)

local PlayerController = {}

local localPlayer = Players.LocalPlayer
local currentWeaponId = "AssaultRifle"
local isCrouching = false
local originalHipHeight: number?

function PlayerController:Init()
	localPlayer.CharacterAdded:Connect(function(character)
		self:SetupCharacter(character)
	end)

	if localPlayer.Character then
		self:SetupCharacter(localPlayer.Character)
	end
end

function PlayerController:SetupCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	originalHipHeight = humanoid.HipHeight

	-- Update movement speed each frame
	RunService.Heartbeat:Connect(function()
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		self:UpdateMovement(humanoid)
	end)
end

function PlayerController:UpdateMovement(humanoid: Humanoid)
	local config = WeaponConfigs[currentWeaponId]
	local weaponMult = config and config.MovementSpeedMult or 1

	isCrouching = InputManager:IsCrouchHeld()

	if isCrouching then
		humanoid.WalkSpeed = Constants.CROUCH_SPEED * weaponMult
		-- Lower camera by reducing hip height
		if originalHipHeight then
			humanoid.HipHeight = originalHipHeight - 1
		end
	elseif InputManager:IsSprintHeld() and not InputManager:IsADSHeld() and not InputManager:IsFireHeld() then
		humanoid.WalkSpeed = Constants.SPRINT_SPEED * weaponMult
		if originalHipHeight then
			humanoid.HipHeight = originalHipHeight
		end
	else
		humanoid.WalkSpeed = Constants.WALK_SPEED * weaponMult
		if originalHipHeight then
			humanoid.HipHeight = originalHipHeight
		end
	end

	humanoid.JumpPower = Constants.JUMP_POWER
end

function PlayerController:SetWeapon(weaponId: string)
	currentWeaponId = weaponId
end

function PlayerController:IsCrouching(): boolean
	return isCrouching
end

return PlayerController
