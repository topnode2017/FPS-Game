local UserInputService = game:GetService("UserInputService")

local InputManager = {}

-- State tracking
local sprintHeld = false
local crouchHeld = false
local fireHeld = false
local adsHeld = false

-- Callbacks
local onReload: (() -> ())?
local onWeaponSwap: ((slot: number) -> ())?
local onFireStart: (() -> ())?
local onFireStop: (() -> ())?

function InputManager:Init()
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		self:HandleInputBegan(input)
	end)

	UserInputService.InputEnded:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		self:HandleInputEnded(input)
	end)
end

function InputManager:HandleInputBegan(input: InputObject)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = true
	elseif input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftControl then
		crouchHeld = not crouchHeld -- Toggle crouch
	elseif input.KeyCode == Enum.KeyCode.R then
		if onReload then
			onReload()
		end
	elseif input.KeyCode == Enum.KeyCode.One then
		if onWeaponSwap then
			onWeaponSwap(1)
		end
	elseif input.KeyCode == Enum.KeyCode.Two then
		if onWeaponSwap then
			onWeaponSwap(2)
		end
	elseif input.KeyCode == Enum.KeyCode.Three then
		if onWeaponSwap then
			onWeaponSwap(3)
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		fireHeld = true
		if onFireStart then
			onFireStart()
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		adsHeld = true
	end
end

function InputManager:HandleInputEnded(input: InputObject)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		fireHeld = false
		if onFireStop then
			onFireStop()
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		adsHeld = false
	end
end

-- State queries
function InputManager:IsSprintHeld(): boolean
	return sprintHeld
end

function InputManager:IsCrouchHeld(): boolean
	return crouchHeld
end

function InputManager:IsFireHeld(): boolean
	return fireHeld
end

function InputManager:IsADSHeld(): boolean
	return adsHeld
end

-- Callback setters
function InputManager:SetOnReload(callback: () -> ())
	onReload = callback
end

function InputManager:SetOnWeaponSwap(callback: (slot: number) -> ())
	onWeaponSwap = callback
end

function InputManager:SetOnFireStart(callback: () -> ())
	onFireStart = callback
end

function InputManager:SetOnFireStop(callback: () -> ())
	onFireStop = callback
end

return InputManager
