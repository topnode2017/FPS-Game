local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)

local MapManager = {}

local mapFolder: Folder?

function MapManager:Init()
	self:GenerateMap()
end

function MapManager:GenerateMap()
	-- Clean up existing map
	if mapFolder then
		mapFolder:Destroy()
	end

	mapFolder = Instance.new("Folder")
	mapFolder.Name = "Map"
	mapFolder.Parent = workspace

	-- Ground
	self:CreatePart(mapFolder, "Ground", {
		Size = Vector3.new(200, 1, 200),
		Position = Vector3.new(0, -0.5, 0),
		Color = Color3.fromRGB(100, 100, 100),
		Material = Enum.Material.Concrete,
	})

	-- Outer walls
	self:CreateWall(mapFolder, "WallNorth", Vector3.new(200, 20, 2), Vector3.new(0, 10, -100))
	self:CreateWall(mapFolder, "WallSouth", Vector3.new(200, 20, 2), Vector3.new(0, 10, 100))
	self:CreateWall(mapFolder, "WallEast", Vector3.new(2, 20, 200), Vector3.new(100, 10, 0))
	self:CreateWall(mapFolder, "WallWest", Vector3.new(2, 20, 200), Vector3.new(-100, 10, 0))

	-- Center structure (two-story building)
	self:CreatePart(mapFolder, "CenterFloor", {
		Size = Vector3.new(30, 1, 30),
		Position = Vector3.new(0, 0.5, 0),
		Color = Color3.fromRGB(140, 130, 120),
		Material = Enum.Material.Concrete,
	})
	self:CreateWall(mapFolder, "CenterWall1", Vector3.new(30, 8, 1), Vector3.new(0, 4, -15))
	self:CreateWall(mapFolder, "CenterWall2", Vector3.new(30, 8, 1), Vector3.new(0, 4, 15))
	self:CreateWall(mapFolder, "CenterWall3", Vector3.new(1, 8, 30), Vector3.new(-15, 4, 0))
	self:CreateWall(mapFolder, "CenterWall4", Vector3.new(1, 8, 30), Vector3.new(15, 4, 0))
	-- Second floor
	self:CreatePart(mapFolder, "CenterRoof", {
		Size = Vector3.new(30, 1, 30),
		Position = Vector3.new(0, 8.5, 0),
		Color = Color3.fromRGB(120, 120, 120),
		Material = Enum.Material.Concrete,
	})

	-- Cover crates scattered around the map
	local cratePositions = {
		Vector3.new(40, 2, 30),
		Vector3.new(-40, 2, -30),
		Vector3.new(30, 2, -50),
		Vector3.new(-30, 2, 50),
		Vector3.new(60, 2, 0),
		Vector3.new(-60, 2, 0),
		Vector3.new(0, 2, 60),
		Vector3.new(0, 2, -60),
		Vector3.new(50, 2, 50),
		Vector3.new(-50, 2, -50),
		Vector3.new(50, 2, -50),
		Vector3.new(-50, 2, 50),
		-- Additional crates for more cover
		Vector3.new(25, 2, 40),
		Vector3.new(-25, 2, -40),
		Vector3.new(70, 2, 30),
		Vector3.new(-70, 2, -30),
	}

	for i, pos in cratePositions do
		self:CreatePart(mapFolder, "Crate" .. i, {
			Size = Vector3.new(4, 4, 4),
			Position = pos,
			Color = Color3.fromRGB(139, 90, 43),
			Material = Enum.Material.Wood,
		})
	end

	-- Side buildings (Alpha side)
	self:CreateBuilding(mapFolder, "BuildingA1", Vector3.new(-60, 0, -40), Vector3.new(16, 10, 12))
	self:CreateBuilding(mapFolder, "BuildingA2", Vector3.new(-60, 0, 40), Vector3.new(12, 8, 16))

	-- Side buildings (Bravo side)
	self:CreateBuilding(mapFolder, "BuildingB1", Vector3.new(60, 0, -40), Vector3.new(16, 10, 12))
	self:CreateBuilding(mapFolder, "BuildingB2", Vector3.new(60, 0, 40), Vector3.new(12, 8, 16))

	-- Spawn points for Alpha team
	local alphaSpawns = {
		Vector3.new(-80, 0.5, -20),
		Vector3.new(-80, 0.5, 0),
		Vector3.new(-80, 0.5, 20),
		Vector3.new(-70, 0.5, -10),
		Vector3.new(-70, 0.5, 10),
	}

	for i, pos in alphaSpawns do
		self:CreateSpawnPoint(mapFolder, Constants.TEAM_A, pos, i)
	end

	-- Spawn points for Bravo team
	local bravoSpawns = {
		Vector3.new(80, 0.5, -20),
		Vector3.new(80, 0.5, 0),
		Vector3.new(80, 0.5, 20),
		Vector3.new(70, 0.5, -10),
		Vector3.new(70, 0.5, 10),
	}

	for i, pos in bravoSpawns do
		self:CreateSpawnPoint(mapFolder, Constants.TEAM_B, pos, i)
	end
end

function MapManager:CreatePart(
	parent: Instance,
	name: string,
	props: {
		Size: Vector3,
		Position: Vector3,
		Color: Color3?,
		Material: Enum.Material?,
	}
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = props.Size
	part.Position = props.Position
	part.Anchored = true
	part.Color = props.Color or Color3.fromRGB(163, 162, 165)
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

function MapManager:CreateWall(parent: Instance, name: string, size: Vector3, position: Vector3)
	self:CreatePart(parent, name, {
		Size = size,
		Position = position,
		Color = Color3.fromRGB(163, 162, 165),
		Material = Enum.Material.Brick,
	})
end

function MapManager:CreateBuilding(parent: Instance, name: string, basePos: Vector3, size: Vector3)
	local buildingFolder = Instance.new("Folder")
	buildingFolder.Name = name
	buildingFolder.Parent = parent

	-- Floor
	self:CreatePart(buildingFolder, "Floor", {
		Size = Vector3.new(size.X, 1, size.Z),
		Position = basePos + Vector3.new(0, 0.5, 0),
		Color = Color3.fromRGB(140, 130, 120),
		Material = Enum.Material.Concrete,
	})

	-- Walls (with a doorway gap on one side)
	local halfX = size.X / 2
	local halfZ = size.Z / 2
	local height = size.Y
	local cx, cz = basePos.X, basePos.Z
	local cy = basePos.Y + height / 2

	-- Back wall (full)
	self:CreateWall(buildingFolder, "BackWall", Vector3.new(size.X, height, 1), Vector3.new(cx, cy, cz - halfZ))
	-- Front wall (two halves with doorway)
	local doorWidth = 4
	local sideWidth = (size.X - doorWidth) / 2
	self:CreateWall(
		buildingFolder,
		"FrontWallL",
		Vector3.new(sideWidth, height, 1),
		Vector3.new(cx - doorWidth / 2 - sideWidth / 2, cy, cz + halfZ)
	)
	self:CreateWall(
		buildingFolder,
		"FrontWallR",
		Vector3.new(sideWidth, height, 1),
		Vector3.new(cx + doorWidth / 2 + sideWidth / 2, cy, cz + halfZ)
	)
	-- Side walls
	self:CreateWall(buildingFolder, "LeftWall", Vector3.new(1, height, size.Z), Vector3.new(cx - halfX, cy, cz))
	self:CreateWall(buildingFolder, "RightWall", Vector3.new(1, height, size.Z), Vector3.new(cx + halfX, cy, cz))
	-- Roof
	self:CreatePart(buildingFolder, "Roof", {
		Size = Vector3.new(size.X, 1, size.Z),
		Position = Vector3.new(cx, basePos.Y + height + 0.5, cz),
		Color = Color3.fromRGB(100, 100, 100),
		Material = Enum.Material.Concrete,
	})
end

function MapManager:CreateSpawnPoint(parent: Instance, team: string, position: Vector3, index: number)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn_" .. team .. "_" .. index
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = position
	spawn.Anchored = true
	spawn.Enabled = false -- We handle spawning manually
	spawn.Neutral = false
	spawn.CanCollide = false
	spawn.Transparency = 0.5

	if team == Constants.TEAM_A then
		spawn.Color = Color3.fromRGB(0, 100, 200)
	else
		spawn.Color = Color3.fromRGB(200, 50, 0)
	end

	CollectionService:AddTag(spawn, "SpawnPoint_" .. team)
	spawn.Parent = parent
end

function MapManager:Reset()
	self:GenerateMap()
end

return MapManager
