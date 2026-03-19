local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Spring = require(Shared.Spring)

local InputManager = require(script.Parent.InputManager)

local CameraController = {}

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Spring for recoil
local recoilSpring = Spring.new(Vector3.zero)
recoilSpring.Speed = 15
recoilSpring.Damper = 0.7

-- Spring for weapon sway
local swaySpring = Spring.new(Vector3.zero)
swaySpring.Speed = 12
swaySpring.Damper = 0.6

-- FOV settings
local BASE_FOV = 70
local ADS_FOV = 40
local currentFOV = BASE_FOV
local targetFOV = BASE_FOV

-- Head bob
local bobTime = 0
local BOB_SPEED = 8
local BOB_AMOUNT = 0.1

local MOUSE_SENSITIVITY = 0.2 -- default Roblox is 1.0, lower = less sensitive

function CameraController:Init()
	UserInputService.MouseDeltaSensitivity = MOUSE_SENSITIVITY
	camera.FieldOfView = BASE_FOV

	RunService.RenderStepped:Connect(function(dt)
		self:Update(dt)
	end)
end

function CameraController:IsFirstPerson(): boolean
	local character = localPlayer.Character
	if not character then
		return true
	end
	local head = character:FindFirstChild("Head")
	if not head then
		return true
	end
	return (camera.CFrame.Position - head.Position).Magnitude < 1.5
end

function CameraController:Update(dt: number)
	local firstPerson = self:IsFirstPerson()

	-- FOV lerp for ADS (only in first person)
	if InputManager:IsADSHeld() and firstPerson then
		targetFOV = ADS_FOV
	else
		targetFOV = BASE_FOV
	end

	currentFOV = currentFOV + (targetFOV - currentFOV) * math.min(dt * 10, 1)
	camera.FieldOfView = currentFOV

	-- Recoil and head bob only in first person
	if firstPerson then
		-- Update recoil spring
		local recoilOffset = recoilSpring:Update(dt)

		-- Apply recoil to camera
		if recoilOffset.Magnitude > 0.001 then
			local recoilCFrame = CFrame.Angles(-recoilOffset.Y, -recoilOffset.X, 0)
			camera.CFrame = camera.CFrame * recoilCFrame
		end

		-- Head bob during movement
		local character = localPlayer.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.MoveDirection.Magnitude > 0.1 and humanoid.Health > 0 then
				bobTime += dt * BOB_SPEED * (humanoid.WalkSpeed / 16)
				local bobOffset =
					Vector3.new(math.sin(bobTime) * BOB_AMOUNT * 0.5, math.abs(math.cos(bobTime)) * BOB_AMOUNT, 0)
				camera.CFrame = camera.CFrame * CFrame.new(bobOffset)
			else
				bobTime = 0
			end
		end
	else
		-- Keep spring updated but don't apply to camera
		recoilSpring:Update(dt)
		bobTime = 0
	end
end

function CameraController:ApplyRecoil(recoilX: number, recoilY: number)
	recoilSpring:Impulse(Vector3.new(recoilX, recoilY, 0))
end

function CameraController:IsADS(): boolean
	return InputManager:IsADSHeld()
end

function CameraController:GetCurrentFOV(): number
	return currentFOV
end

return CameraController
