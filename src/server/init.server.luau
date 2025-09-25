-- Import modules
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local WorldMapGenerator = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WorldMapGenerator"))
local PortalManager = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PortalManager"))
local RankSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RankSystem"))
local PlayerDisplay = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PlayerDisplay"))
local MonsterSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterSystem"))
local WeaponSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponSystem"))
local SafeZoneSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SafeZoneSystem"))

-- Initialize systems
WorldMapGenerator.initialize()
RankSystem.initialize()
PlayerDisplay.initialize()
MonsterSystem.initialize()
WeaponSystem.initialize()
SafeZoneSystem.initialize()

-- Create three worlds
local naturalWorld = WorldMapGenerator.createWorld("World_Natural", Vector3.new(0, 0, 0), "Natural")
local desertWorld = WorldMapGenerator.createWorld("World_Desert", Vector3.new(800, 0, 0), "Desert")
local fireWorld = WorldMapGenerator.createWorld("World_Fire", Vector3.new(-800, 0, 0), "Fire")

-- Create spawn points in safezones
local function createSpawnPoint(world, position, name)
	-- Create main spawn platform (like the studded platform in the image)
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = name
	spawnLocation.Size = Vector3.new(12, 1, 12) -- Larger platform
	spawnLocation.Position = Vector3.new(position.X, position.Y - 24, position.Z) -- On the safezone platform
	spawnLocation.Material = Enum.Material.Neon
	spawnLocation.Color = Color3.fromRGB(0, 255, 0)
	spawnLocation.CanCollide = true
	spawnLocation.Anchored = true
	spawnLocation.Parent = world

	-- Add studded effect (like in the image)
	local studEffect = Instance.new("Part")
	studEffect.Name = "StudEffect"
	studEffect.Size = Vector3.new(10, 0.1, 10)
	studEffect.Position = Vector3.new(position.X, position.Y - 23.5, position.Z)
	studEffect.Material = Enum.Material.Neon
	studEffect.Color = Color3.fromRGB(0, 200, 0)
	studEffect.Transparency = 0.5
	studEffect.CanCollide = false
	studEffect.Anchored = true
	studEffect.Parent = world

	-- Add spawn effect
	local spawnEffect = Instance.new("Part")
	spawnEffect.Name = "SpawnEffect"
	spawnEffect.Size = Vector3.new(14, 0.2, 14)
	spawnEffect.Position = Vector3.new(position.X, position.Y - 23.8, position.Z)
	spawnEffect.Material = Enum.Material.ForceField
	spawnEffect.Color = Color3.fromRGB(0, 255, 0)
	spawnEffect.Transparency = 0.8
	spawnEffect.CanCollide = false
	spawnEffect.Anchored = true
	spawnEffect.Parent = world

	-- Add pulsing animation
	local pulseTween1 = TweenService:Create(
		spawnLocation,
		TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.7 }
	)
	pulseTween1:Play()

	local pulseTween2 = TweenService:Create(
		spawnEffect,
		TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.95 }
	)
	pulseTween2:Play()

	local pulseTween3 = TweenService:Create(
		studEffect,
		TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.8 }
	)
	pulseTween3:Play()

	return spawnLocation
end

-- Create spawn points for each world
createSpawnPoint(naturalWorld, Vector3.new(0, 1, 0), "NaturalSpawn")
createSpawnPoint(desertWorld, Vector3.new(800, 1, 0), "DesertSpawn")
createSpawnPoint(fireWorld, Vector3.new(-800, 1, 0), "FireSpawn")

-- Setup portals between worlds
PortalManager.setupWorldPortals(WorldMapGenerator, WorldMapGenerator.getThemeRemote())

-- Setup monster spawn areas for each world
MonsterSystem.addSpawnArea(naturalWorld, Vector3.new(0, 10, 0), 100)
MonsterSystem.addSpawnArea(desertWorld, Vector3.new(800, 10, 0), 100)
MonsterSystem.addSpawnArea(fireWorld, Vector3.new(-800, 10, 0), 100)

-- XP hanya dari membunuh monster, tidak dari berjalan

-- Send initial rank data to new players
local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid")
		wait(1) -- Wait for systems to initialize

		-- Send initial rank data for XP bar
		local rankData = RankSystem.getRankProgress(player)
		print("=== SENDING INITIAL RANK DATA ===")
		print("Player: " .. player.Name)
		print("Rank Data:", rankData)
		local rankDataRemote = ReplicatedStorage:FindFirstChild("RankDataEvent")
		if rankDataRemote then
			rankDataRemote:FireClient(player, rankData)
			print("Initial rank data sent successfully!")
		else
			print("RankDataEvent not found for initial data!")
		end
	end)
end)
