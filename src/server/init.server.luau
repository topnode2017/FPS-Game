-- FPS Game Server Bootstrap
-- Initializes all server systems in the correct order.

local MapManager = require(script.MapManager)
local SpawnManager = require(script.SpawnManager)
local ScoreManager = require(script.ScoreManager)
local DamageHandler = require(script.DamageHandler)
local WeaponServer = require(script.WeaponServer)
local NPCManager = require(script.NPCManager)
local GameManager = require(script.GameManager)

-- Initialize in dependency order
MapManager:Init()
SpawnManager:Init()
ScoreManager:Init()
DamageHandler:Init()
WeaponServer:Init()
NPCManager:Init()
GameManager:Init()

print("[FPS] Server initialized")
