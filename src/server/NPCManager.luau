local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared.Constants)

local NPCManager = {}

local npcFolder: Folder?
local npcList: { Model } = {}
local aiThreads: { thread } = {}

local NPC_NAMES = { "Bot Alpha", "Bot Bravo", "Bot Charlie", "Bot Delta", "Bot Echo", "Bot Foxtrot" }

function NPCManager:Init()
	npcFolder = Instance.new("Folder")
	npcFolder.Name = "NPCs"
	npcFolder.Parent = workspace
end

function NPCManager:SpawnNPCs(count: number)
	self:CleanupNPCs()

	local spawnPoints = CollectionService:GetTagged("SpawnPoint_" .. Constants.TEAM_B)

	for i = 1, count do
		local spawnPart = spawnPoints[((i - 1) % #spawnPoints) + 1]
		local spawnCFrame = spawnPart and (spawnPart.CFrame + Vector3.new(0, 3, 0)) or CFrame.new(70, 5, 0)
		local name = NPC_NAMES[((i - 1) % #NPC_NAMES) + 1]

		local npc = self:BuildNPCRig(name, spawnCFrame)
		CollectionService:AddTag(npc, "NPC")
		npc.Parent = npcFolder
		table.insert(npcList, npc)

		-- Start patrol AI
		local thread = task.spawn(function()
			self:PatrolAI(npc)
		end)
		table.insert(aiThreads, thread)

		-- Handle NPC death and respawn
		local humanoid = npc:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Died:Connect(function()
				self:HandleNPCDeath(npc, i)
			end)
		end
	end
end

function NPCManager:BuildNPCRig(name: string, spawnCFrame: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name

	-- HumanoidRootPart (invisible, anchored initially)
	local rootPart = Instance.new("Part")
	rootPart.Name = "HumanoidRootPart"
	rootPart.Size = Vector3.new(2, 2, 1)
	rootPart.Transparency = 1
	rootPart.CanCollide = false
	rootPart.Anchored = false
	rootPart.CFrame = spawnCFrame
	rootPart.Parent = model

	-- Head
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.2, 1.2, 1.2)
	head.Shape = Enum.PartType.Ball
	head.Color = Color3.fromRGB(204, 142, 105)
	head.Material = Enum.Material.SmoothPlastic
	head.CanCollide = true
	head.Parent = model

	-- Face decal
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = head

	-- UpperTorso
	local upperTorso = Instance.new("Part")
	upperTorso.Name = "UpperTorso"
	upperTorso.Size = Vector3.new(2, 1.6, 1)
	upperTorso.Color = Color3.fromRGB(200, 50, 0) -- Red team color
	upperTorso.Material = Enum.Material.SmoothPlastic
	upperTorso.CanCollide = true
	upperTorso.Parent = model

	-- LowerTorso
	local lowerTorso = Instance.new("Part")
	lowerTorso.Name = "LowerTorso"
	lowerTorso.Size = Vector3.new(2, 0.4, 1)
	lowerTorso.Color = Color3.fromRGB(200, 50, 0)
	lowerTorso.Material = Enum.Material.SmoothPlastic
	lowerTorso.CanCollide = true
	lowerTorso.Parent = model

	-- Arms
	for _, side in { "Left", "Right" } do
		local upperArm = Instance.new("Part")
		upperArm.Name = side .. "UpperArm"
		upperArm.Size = Vector3.new(0.6, 1.2, 0.6)
		upperArm.Color = Color3.fromRGB(200, 50, 0)
		upperArm.Material = Enum.Material.SmoothPlastic
		upperArm.CanCollide = false
		upperArm.Parent = model

		local lowerArm = Instance.new("Part")
		lowerArm.Name = side .. "LowerArm"
		lowerArm.Size = Vector3.new(0.6, 1.2, 0.6)
		lowerArm.Color = Color3.fromRGB(204, 142, 105)
		lowerArm.Material = Enum.Material.SmoothPlastic
		lowerArm.CanCollide = false
		lowerArm.Parent = model

		local hand = Instance.new("Part")
		hand.Name = side .. "Hand"
		hand.Size = Vector3.new(0.6, 0.4, 0.6)
		hand.Color = Color3.fromRGB(204, 142, 105)
		hand.Material = Enum.Material.SmoothPlastic
		hand.CanCollide = false
		hand.Parent = model
	end

	-- Legs
	for _, side in { "Left", "Right" } do
		local upperLeg = Instance.new("Part")
		upperLeg.Name = side .. "UpperLeg"
		upperLeg.Size = Vector3.new(0.6, 1.4, 0.6)
		upperLeg.Color = Color3.fromRGB(40, 40, 80)
		upperLeg.Material = Enum.Material.SmoothPlastic
		upperLeg.CanCollide = false
		upperLeg.Parent = model

		local lowerLeg = Instance.new("Part")
		lowerLeg.Name = side .. "LowerLeg"
		lowerLeg.Size = Vector3.new(0.6, 1.4, 0.6)
		lowerLeg.Color = Color3.fromRGB(40, 40, 80)
		lowerLeg.Material = Enum.Material.SmoothPlastic
		lowerLeg.CanCollide = false
		lowerLeg.Parent = model

		local foot = Instance.new("Part")
		foot.Name = side .. "Foot"
		foot.Size = Vector3.new(0.6, 0.4, 1)
		foot.Color = Color3.fromRGB(30, 30, 30)
		foot.Material = Enum.Material.SmoothPlastic
		foot.CanCollide = false
		foot.Parent = model
	end

	-- Weld all parts to HumanoidRootPart with offsets
	local offsets: { [string]: CFrame } = {
		Head = CFrame.new(0, 2.4, 0),
		UpperTorso = CFrame.new(0, 1.2, 0),
		LowerTorso = CFrame.new(0, 0.2, 0),
		LeftUpperArm = CFrame.new(-1.3, 1.2, 0),
		LeftLowerArm = CFrame.new(-1.3, 0, 0),
		LeftHand = CFrame.new(-1.3, -0.8, 0),
		RightUpperArm = CFrame.new(1.3, 1.2, 0),
		RightLowerArm = CFrame.new(1.3, 0, 0),
		RightHand = CFrame.new(1.3, -0.8, 0),
		LeftUpperLeg = CFrame.new(-0.4, -0.7, 0),
		LeftLowerLeg = CFrame.new(-0.4, -2.1, 0),
		LeftFoot = CFrame.new(-0.4, -3.0, 0),
		RightUpperLeg = CFrame.new(0.4, -0.7, 0),
		RightLowerLeg = CFrame.new(0.4, -2.1, 0),
		RightFoot = CFrame.new(0.4, -3.0, 0),
	}

	for partName, offset in offsets do
		local part = model:FindFirstChild(partName)
		if part then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = rootPart
			weld.Part1 = part
			weld.Parent = rootPart

			part.CFrame = spawnCFrame * offset
		end
	end

	-- Humanoid
	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = Constants.NPC_HEALTH
	humanoid.Health = Constants.NPC_HEALTH
	humanoid.WalkSpeed = Constants.NPC_WALK_SPEED
	humanoid.DisplayName = name
	humanoid.Parent = model

	-- Set PrimaryPart
	model.PrimaryPart = rootPart

	return model
end

function NPCManager:PatrolAI(npc: Model)
	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	-- Map bounds for patrol
	local mapMin = Vector3.new(-80, 0, -80)
	local mapMax = Vector3.new(80, 0, 80)

	while humanoid and humanoid.Health > 0 do
		-- Pick a random destination within map bounds
		local targetX = math.random(mapMin.X, mapMax.X)
		local targetZ = math.random(mapMin.Z, mapMax.Z)
		local target = Vector3.new(targetX, 0, targetZ)

		humanoid:MoveTo(target)

		-- Wait for arrival or timeout
		humanoid.MoveToFinished:Wait()

		-- Brief pause before next move
		task.wait(math.random() * 2 + 0.5)
	end
end

function NPCManager:HandleNPCDeath(npc: Model, index: number)
	-- Wait, then respawn
	task.delay(Constants.NPC_RESPAWN_TIME, function()
		-- Check if we're still in a round (npcFolder exists)
		if not npcFolder or not npcFolder.Parent then
			return
		end

		local spawnPoints = CollectionService:GetTagged("SpawnPoint_" .. Constants.TEAM_B)
		local spawnPart = spawnPoints[math.random(#spawnPoints)]
		local spawnCFrame = spawnPart and (spawnPart.CFrame + Vector3.new(0, 3, 0)) or CFrame.new(70, 5, 0)

		-- Remove old NPC
		local oldName = npc.Name
		npc:Destroy()

		-- Remove from list
		local listIndex = table.find(npcList, npc)
		if listIndex then
			table.remove(npcList, listIndex)
		end

		-- Spawn replacement
		local newNpc = self:BuildNPCRig(oldName, spawnCFrame)
		CollectionService:AddTag(newNpc, "NPC")
		newNpc.Parent = npcFolder
		table.insert(npcList, newNpc)

		-- Start new patrol
		local thread = task.spawn(function()
			self:PatrolAI(newNpc)
		end)
		table.insert(aiThreads, thread)

		-- Wire up death again
		local humanoid = newNpc:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Died:Connect(function()
				self:HandleNPCDeath(newNpc, index)
			end)
		end
	end)
end

function NPCManager:CleanupNPCs()
	-- Cancel all AI threads
	for _, thread in aiThreads do
		task.cancel(thread)
	end
	aiThreads = {}

	-- Destroy all NPCs
	for _, npc in npcList do
		npc:Destroy()
	end
	npcList = {}
end

return NPCManager
