--[[
	WorldMapGenerator Module
	Mengelola pembuatan dan pengaturan world map
]]

local WorldMapGenerator = {}

-- Dependencies
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Private variables
local rng = Random.new()
local worlds = nil
local themeRemote = nil

-- Initialize
local function initialize()
	-- Folder Root untuk semua world
	worlds = Workspace:FindFirstChild("Worlds")
	if not worlds then
		worlds = Instance.new("Folder")
		worlds.Name = "Worlds"
		worlds.Parent = Workspace
	end

	-- Remote untuk ubah langit/tema di client
	themeRemote = ReplicatedStorage:FindFirstChild("WorldThemeChanged")
	if not themeRemote then
		themeRemote = Instance.new("RemoteEvent")
		themeRemote.Name = "WorldThemeChanged"
		themeRemote.Parent = ReplicatedStorage
	end
end

-- Private functions
local function createBoundary(parent, center, size)
	local wallThickness = 4
	local walls = Instance.new("Folder")
	walls.Name = "Boundary"
	walls.Parent = parent

	local function wall(cframe, wsize)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = true
		p.CanQuery = true
		p.Transparency = 0
		p.Color = Color3.fromRGB(20, 20, 20)
		p.Material = Enum.Material.Slate
		p.Size = wsize
		p.CFrame = cframe
		p.Parent = walls
		return p
	end

	local halfX = size.X * 0.5
	local halfZ = size.Z * 0.5
	local height = size.Y
	wall(CFrame.new(center + Vector3.new(halfX, height * 0.5, 0)), Vector3.new(wallThickness, height, size.Z))
	wall(CFrame.new(center + Vector3.new(-halfX, height * 0.5, 0)), Vector3.new(wallThickness, height, size.Z))
	wall(CFrame.new(center + Vector3.new(0, height * 0.5, halfZ)), Vector3.new(size.X, height, wallThickness))
	wall(CFrame.new(center + Vector3.new(0, height * 0.5, -halfZ)), Vector3.new(size.X, height, wallThickness))
end

local function createThemeTrigger(parent, center, themeName)
	local trigger = Instance.new("Part")
	trigger.Name = "ThemeTrigger_" .. themeName
	trigger.Anchored = true
	trigger.CanCollide = false
	trigger.Transparency = 1
	trigger.Size = Vector3.new(200, 20, 200)
	trigger.CFrame = CFrame.new(center + Vector3.new(0, 25, 0))
	trigger.Parent = parent
	trigger.Touched:Connect(function(hit)
		local model = hit:FindFirstAncestorOfClass("Model")
		if not model then
			return
		end
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		local player = Players:GetPlayerFromCharacter(model)
		if not player then
			return
		end
		themeRemote:FireClient(player, themeName)
	end)
	return trigger
end

local function createTree(parent, position)
	local treeFolder = Instance.new("Folder")
	treeFolder.Name = "Tree"
	treeFolder.Parent = parent

	local trunk = Instance.new("Part")
	trunk.Name = "Trunk"
	trunk.Anchored = true
	trunk.Material = Enum.Material.Wood
	trunk.Color = Color3.fromRGB(121, 85, 72)
	trunk.Size = Vector3.new(2, 16, 2)
	trunk.CFrame = CFrame.new(position + Vector3.new(0, 8, 0))
	trunk.Parent = treeFolder

	local leaves = Instance.new("Part")
	leaves.Name = "Leaves"
	leaves.Anchored = true
	leaves.Material = Enum.Material.Grass
	leaves.Color = Color3.fromRGB(76, 175, 80)
	leaves.Shape = Enum.PartType.Ball
	leaves.Size = Vector3.new(14, 14, 14)
	leaves.CFrame = CFrame.new(position + Vector3.new(0, 18, 0))
	leaves.Parent = treeFolder

	return treeFolder
end

local function createCactus(parent, position)
	local cactus = Instance.new("Part")
	cactus.Name = "Cactus"
	cactus.Anchored = true
	cactus.Material = Enum.Material.Sand
	cactus.Color = Color3.fromRGB(67, 160, 71)
	cactus.Size = Vector3.new(2, 12, 2)
	cactus.CFrame = CFrame.new(position + Vector3.new(0, 6, 0))
	cactus.Parent = parent
	return cactus
end

local function createLavaRock(parent, position)
	local rock = Instance.new("Part")
	rock.Name = "LavaRock"
	rock.Anchored = true
	rock.Material = Enum.Material.Slate
	rock.Color = Color3.fromRGB(55, 71, 79)
	rock.Size = Vector3.new(6, 4, 6)
	rock.CFrame = CFrame.new(position + Vector3.new(0, 2, 0))
	rock.Parent = parent
	return rock
end

-- Public functions
function WorldMapGenerator.createWorld(name, center, theme)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = worlds

	-- Laut per-world
	local sea = Instance.new("Part")
	sea.Name = "Sea"
	sea.Anchored = true
	sea.CanCollide = true
	sea.Material = Enum.Material.SmoothPlastic
	sea.Color = Color3.fromRGB(33, 150, 243)
	sea.Size = Vector3.new(1000, 1, 1000)
	sea.Position = Vector3.new(center.X, 0, center.Z)
	sea.Parent = folder

	-- Pulau
	local island = Instance.new("Part")
	island.Name = "Island"
	island.Anchored = true
	island.CanCollide = true
	island.Size = Vector3.new(320, 20, 320)
	island.Position = center + Vector3.new(0, 10, 0)
	island.TopSurface = Enum.SurfaceType.Smooth
	island.BottomSurface = Enum.SurfaceType.Smooth
	island.Parent = folder

	if theme == "Natural" then
		island.Material = Enum.Material.Grass
		island.Color = Color3.fromRGB(124, 179, 66)
		for _ = 1, 60 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local r = math.sqrt(rng:NextNumber(0.05, 0.95)) * 140
			local pos = center
				+ Vector3.new(math.cos(angle) * r, island.Position.Y + island.Size.Y * 0.5, math.sin(angle) * r)
			createTree(folder, pos)
		end
	elseif theme == "Desert" then
		island.Material = Enum.Material.Sand
		island.Color = Color3.fromRGB(255, 224, 130)
		for _ = 1, 70 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local r = math.sqrt(rng:NextNumber(0.05, 0.95)) * 140
			local pos = center
				+ Vector3.new(math.cos(angle) * r, island.Position.Y + island.Size.Y * 0.5, math.sin(angle) * r)
			createCactus(folder, pos)
		end
	elseif theme == "Fire" then
		island.Material = Enum.Material.Rock
		island.Color = Color3.fromRGB(84, 110, 122)
		for _ = 1, 80 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local r = math.sqrt(rng:NextNumber(0.05, 0.95)) * 140
			local pos = center
				+ Vector3.new(math.cos(angle) * r, island.Position.Y + island.Size.Y * 0.5, math.sin(angle) * r)
			createLavaRock(folder, pos)
		end
	end

	-- Boundary tinggi dan gelap (menutup pandangan ke world lain)
	createBoundary(folder, center + Vector3.new(0, 10, 0), Vector3.new(360, 240, 360))

	-- Spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = island.Position + Vector3.new(0, island.Size.Y * 0.5 + 1, 0)
	spawn.Neutral = true
	spawn.Transparency = 0.25
	spawn.BrickColor = BrickColor.new("Bright green")
	spawn.Parent = folder

	-- Trigger tema
	createThemeTrigger(folder, center, theme)

	return folder
end

function WorldMapGenerator.getWorld(name)
	return worlds and worlds:FindFirstChild(name)
end

function WorldMapGenerator.getSpawn(wfolder)
	return wfolder and wfolder:FindFirstChild("Spawn")
end

function WorldMapGenerator.getThemeRemote()
	return themeRemote
end

function WorldMapGenerator.initialize()
	initialize()
end

return WorldMapGenerator
