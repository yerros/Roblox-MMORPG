--[[
	MonsterSystem Module
	Sistem monster untuk MMORPG
]]

local MonsterSystem = {}

-- Dependencies
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Import RankSystem at module level to avoid circular dependency
local RankSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RankSystem"))
local SafeZoneSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SafeZoneSystem"))
local RunService = game:GetService("RunService")

-- Monster definitions
local MONSTER_TYPES = {
	{
		name = "Goblin",
		display = "Goblin",
		health = 50,
		damage = 10,
		xpReward = 25,
		color = Color3.fromRGB(100, 200, 100),
		size = Vector3.new(4, 6, 2),
		speed = 8,
		spawnChance = 0.7,
	},
	{
		name = "Orc",
		display = "Orc",
		health = 100,
		damage = 20,
		xpReward = 50,
		color = Color3.fromRGB(150, 100, 100),
		size = Vector3.new(5, 8, 3),
		speed = 6,
		spawnChance = 0.3,
	},
	{
		name = "Dragon",
		display = "Dragon",
		health = 300,
		damage = 50,
		xpReward = 150,
		color = Color3.fromRGB(200, 50, 50),
		size = Vector3.new(8, 12, 6),
		speed = 4,
		spawnChance = 0.1,
	},
}

-- Private variables
local activeMonsters = {}
local spawnAreas = {}
local lastSpawnTime = {}

-- Private functions
local function getRandomMonsterType()
	local totalChance = 0
	for _, monster in ipairs(MONSTER_TYPES) do
		totalChance = totalChance + monster.spawnChance
	end

	local random = math.random() * totalChance
	local currentChance = 0

	for _, monster in ipairs(MONSTER_TYPES) do
		currentChance = currentChance + monster.spawnChance
		if random <= currentChance then
			return monster
		end
	end

	return MONSTER_TYPES[1] -- Default to Goblin
end

local function createMonster(monsterType, position, worldFolder)
	local monster = Instance.new("Model")
	monster.Name = monsterType.name .. "_" .. tick()
	monster.Parent = worldFolder

	-- Humanoid for AI
	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = monsterType.health
	humanoid.Health = monsterType.health
	humanoid.WalkSpeed = monsterType.speed
	humanoid.Parent = monster

	-- Root part
	local rootPart = Instance.new("Part")
	rootPart.Name = "HumanoidRootPart"
	rootPart.Size = monsterType.size
	rootPart.Material = Enum.Material.Neon
	rootPart.Color = monsterType.color
	rootPart.CanCollide = true
	rootPart.Anchored = false
	rootPart.CFrame = CFrame.new(position)
	rootPart.Parent = monster

	-- HumanoidRootPart setup
	monster.PrimaryPart = rootPart

	-- Monster head
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(2, 2, 2)
	head.Material = Enum.Material.Neon
	head.Color = monsterType.color
	head.CanCollide = false
	head.Anchored = false
	head.CFrame = rootPart.CFrame * CFrame.new(0, monsterType.size.Y / 2 + 1, 0)
	head.Parent = monster

	-- Weld head to root
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = rootPart
	weld.Part1 = head
	weld.Parent = rootPart

	-- Monster data
	local monsterData = {
		model = monster,
		type = monsterType,
		lastAttackTime = 0,
		target = nil,
		spawnTime = tick(),
	}

	activeMonsters[monster] = monsterData

	-- Death connection
	humanoid.Died:Connect(function()
		print("=== MONSTER DIED ===")
		print("Monster: " .. monster.Name)
		print("XP Reward: " .. monsterType.xpReward)

		-- Give XP to nearby players
		for _, player in pairs(Players:GetPlayers()) do
			if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
				local distance = (player.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude
				if distance <= 50 then -- Within 50 studs
					print("Player " .. player.Name .. " is within range, giving XP...")

					-- Add XP to player through RankSystem
					RankSystem.addXP(player, monsterType.xpReward)

					-- Fire XP reward event for popup
					local xpRemote = ReplicatedStorage:FindFirstChild("XpGainedEvent")
					if xpRemote then
						xpRemote:FireClient(player, monsterType.xpReward)
					end
				else
					print("Player " .. player.Name .. " is too far: " .. distance)
				end
			end
		end

		-- Remove monster
		activeMonsters[monster] = nil
		monster:Destroy()
	end)

	return monster, monsterData
end

local function findNearestPlayer(monsterPosition)
	local nearestPlayer = nil
	local nearestDistance = math.huge

	for _, player in pairs(Players:GetPlayers()) do
		if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local distance = (player.Character.HumanoidRootPart.Position - monsterPosition).Magnitude
			if distance < nearestDistance and distance <= 100 then -- Within 100 studs
				-- Check if player is in safezone - monsters can't target players in safezone
				if SafeZoneSystem.canMonsterAttackPlayer(player) then
					nearestDistance = distance
					nearestPlayer = player
				end
			end
		end
	end

	return nearestPlayer, nearestDistance
end

local function updateMonsterAI(monster, monsterData)
	local humanoid = monster:FindFirstChildOfClass("Humanoid")
	local rootPart = monster:FindFirstChild("HumanoidRootPart")

	if not humanoid or not rootPart or humanoid.Health <= 0 then
		return
	end

	local nearestPlayer, distance = findNearestPlayer(rootPart.Position)

	if nearestPlayer and nearestPlayer.Character and nearestPlayer.Character:FindFirstChild("HumanoidRootPart") then
		local targetPosition = nearestPlayer.Character.HumanoidRootPart.Position

		-- Check if target position is in safezone - monsters won't move into safezone
		if not SafeZoneSystem.isPositionInSafeZone(targetPosition) then
			-- Move towards player
			humanoid:MoveTo(targetPosition)

			-- Attack if close enough and player is not in safezone
			if
				distance <= 10
				and tick() - monsterData.lastAttackTime >= 2
				and SafeZoneSystem.canMonsterAttackPlayer(nearestPlayer)
			then
				local targetHumanoid = nearestPlayer.Character:FindFirstChildOfClass("Humanoid")
				if targetHumanoid then
					targetHumanoid:TakeDamage(monsterData.type.damage)
					monsterData.lastAttackTime = tick()
				end
			end
		else
			-- Player is in safezone, move away from safezone
			local awayDirection = (rootPart.Position - targetPosition).Unit
			local awayPosition = rootPart.Position + awayDirection * 30
			humanoid:MoveTo(awayPosition)
		end
	else
		-- Random movement if no player nearby
		if tick() - monsterData.spawnTime > 5 then -- Wait 5 seconds before random movement
			local randomDirection = Vector3.new(math.random(-1, 1), 0, math.random(-1, 1)).Unit
			local randomPosition = rootPart.Position + randomDirection * 20

			-- Make sure random position is not in safezone
			if not SafeZoneSystem.isPositionInSafeZone(randomPosition) then
				humanoid:MoveTo(randomPosition)
			end
		end
	end
end

-- Public functions
function MonsterSystem.addSpawnArea(worldFolder, center, radius)
	spawnAreas[worldFolder] = {
		center = center,
		radius = radius,
	}
	lastSpawnTime[worldFolder] = 0
end

function MonsterSystem.spawnMonster(worldFolder)
	if not spawnAreas[worldFolder] then
		warn("No spawn area set for world:", worldFolder.Name)
		return
	end

	local spawnArea = spawnAreas[worldFolder]
	local monsterType = getRandomMonsterType()

	-- Random position in spawn area
	local angle = math.random() * math.pi * 2
	local distance = math.random() * spawnArea.radius
	local spawnPosition = spawnArea.center
		+ Vector3.new(
			math.cos(angle) * distance,
			10, -- Spawn above ground
			math.sin(angle) * distance
		)

	createMonster(monsterType, spawnPosition, worldFolder)
end

function MonsterSystem.updateMonsters()
	for monster, monsterData in pairs(activeMonsters) do
		updateMonsterAI(monster, monsterData)
	end
end

function MonsterSystem.autoSpawn()
	for worldFolder, _ in pairs(spawnAreas) do
		local now = tick()
		if now - lastSpawnTime[worldFolder] >= 10 then -- Spawn every 10 seconds
			MonsterSystem.spawnMonster(worldFolder)
			lastSpawnTime[worldFolder] = now
		end
	end
end

function MonsterSystem.initialize()
	-- Start AI update loop
	RunService.Heartbeat:Connect(function()
		MonsterSystem.updateMonsters()
		MonsterSystem.autoSpawn()
	end)
end

function MonsterSystem.getActiveMonsters()
	print("=== MONSTER SYSTEM DEBUG ===")
	print("Active monsters count: " .. #activeMonsters)
	for monsterId, monsterData in pairs(activeMonsters) do
		if monsterData.monster and monsterData.monster.Parent then
			print("Monster " .. tostring(monsterId) .. ": " .. monsterData.monster.Name .. " (alive)")
		else
			print("Monster " .. tostring(monsterId) .. ": " .. tostring(monsterData.monster) .. " (dead/removed)")
		end
	end
	return activeMonsters
end

function MonsterSystem.killAllMonsters()
	for monster, _ in pairs(activeMonsters) do
		monster:Destroy()
	end
	activeMonsters = {}
end

return MonsterSystem
