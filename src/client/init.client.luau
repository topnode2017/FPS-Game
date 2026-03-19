-- FPS Game Client Bootstrap
-- Initializes all client systems in the correct order.

local InputManager = require(script.InputManager)
local PlayerController = require(script.PlayerController)
local CameraController = require(script.CameraController)
local WeaponClient = require(script.WeaponClient)
local HudController = require(script.HudController)

-- Initialize in dependency order
InputManager:Init()
PlayerController:Init()
CameraController:Init()
WeaponClient:Init()
HudController:Init()

print("[FPS] Client initialized")
