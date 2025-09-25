--[[
	Sistem SafeZone untuk MMORPG
	- Area aman untuk player spawn dan healing
	- HP regeneration saat berada di safezone
	- Visual indicator untuk safezone
]]

local SafeZoneSystem = {}

-- Dependencies
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- SafeZone configuration
local SAFEZONE_CONFIG = {
	healRate = 2, -- HP per second
	healInterval = 0.5, -- Heal every 0.5 seconds
	visualUpdateInterval = 0.1, -- Visual update every 0.1 seconds
}

-- SafeZone data
local safeZones = {}
local playersInSafeZone = {}
local healConnections = {}

-- Create SafeZone
function SafeZoneSystem.createSafeZone(position, size, worldName)
	print("=== CREATING SAFEZONE ===")
	print("Position: " .. tostring(position))
	print("Size: " .. tostring(size))
	print("World: " .. worldName)

	-- Create main safezone area (base platform)
	local safeZone = Instance.new("Part")
	safeZone.Name = "SafeZone_" .. worldName
	safeZone.Size = Vector3.new(size.X, 2, size.Z) -- Flat platform
	safeZone.Position = Vector3.new(position.X, position.Y - size.Y / 2 + 1, position.Z)
	safeZone.Material = Enum.Material.Neon
	safeZone.Color = Color3.fromRGB(0, 255, 0)
	safeZone.Transparency = 0.3
	safeZone.CanCollide = true
	safeZone.Anchored = true
	safeZone.Parent = workspace

	-- Create tall glowing structure (like in the image)
	local tallStructure = Instance.new("Part")
	tallStructure.Name = "SafeZoneTower_" .. worldName
	tallStructure.Size = Vector3.new(8, size.Y, 8) -- Tall rectangular structure
	tallStructure.Position = Vector3.new(position.X, position.Y, position.Z)
	tallStructure.Material = Enum.Material.ForceField
	tallStructure.Color = Color3.fromRGB(0, 255, 0)
	tallStructure.Transparency = 0.7
	tallStructure.CanCollide = false
	tallStructure.Anchored = true
	tallStructure.Parent = workspace

	-- Add irregular shape to the tower (like in the image)
	local topPart = Instance.new("Part")
	topPart.Name = "SafeZoneTop_" .. worldName
	topPart.Size = Vector3.new(6, 4, 6)
	topPart.Position = Vector3.new(position.X + 1, position.Y + size.Y / 2 - 2, position.Z)
	topPart.Material = Enum.Material.ForceField
	topPart.Color = Color3.fromRGB(0, 255, 0)
	topPart.Transparency = 0.8
	topPart.CanCollide = false
	topPart.Anchored = true
	topPart.Parent = workspace

	-- Add visual indicator
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "SafeZoneIndicator"
	billboardGui.Size = UDim2.fromScale(3, 1.5)
	billboardGui.StudsOffset = Vector3.new(0, size.Y / 2 + 3, 0)
	billboardGui.Parent = tallStructure

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	frame.BackgroundTransparency = 0.2
	frame.BorderSizePixel = 0
	frame.Parent = billboardGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Position = UDim2.fromScale(0, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = "SAFE ZONE\nHP +" .. SAFEZONE_CONFIG.healRate .. "/sec\nMonsters Can't Attack"
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextStrokeTransparency = 0.3
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 18
	textLabel.TextScaled = true
	textLabel.Parent = frame

	-- Add pulsing animation to all parts
	local pulseTween1 = TweenService:Create(
		safeZone,
		TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.6 }
	)
	pulseTween1:Play()

	local pulseTween2 = TweenService:Create(
		tallStructure,
		TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.9 }
	)
	pulseTween2:Play()

	local pulseTween3 = TweenService:Create(
		topPart,
		TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.95 }
	)
	pulseTween3:Play()

	-- Store safezone data
	safeZones[safeZone] = {
		part = safeZone,
		tower = tallStructure,
		top = topPart,
		position = position,
		size = size,
		worldName = worldName,
		pulseTween = { pulseTween1, pulseTween2, pulseTween3 },
	}

	print("SafeZone created successfully!")
	return safeZone
end

-- Check if player is in safezone
function SafeZoneSystem.isPlayerInSafeZone(player)
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
		return false
	end

	local playerPosition = player.Character.HumanoidRootPart.Position

	for safeZone, data in pairs(safeZones) do
		local safeZonePosition = data.position
		local safeZoneSize = data.size

		-- Check if player is within safezone bounds
		local distanceX = math.abs(playerPosition.X - safeZonePosition.X)
		local distanceZ = math.abs(playerPosition.Z - safeZonePosition.Z)

		if distanceX <= safeZoneSize.X / 2 and distanceZ <= safeZoneSize.Z / 2 then
			return true
		end
	end

	return false
end

-- Check if position is in safezone (for monster AI)
function SafeZoneSystem.isPositionInSafeZone(position)
	for safeZone, data in pairs(safeZones) do
		local safeZonePosition = data.position
		local safeZoneSize = data.size

		-- Check if position is within safezone bounds
		local distanceX = math.abs(position.X - safeZonePosition.X)
		local distanceZ = math.abs(position.Z - safeZonePosition.Z)

		if distanceX <= safeZoneSize.X / 2 and distanceZ <= safeZoneSize.Z / 2 then
			return true
		end
	end

	return false
end

-- Start healing player
function SafeZoneSystem.startHealing(player)
	if healConnections[player.UserId] then
		return -- Already healing
	end

	print("=== STARTING HEALING ===")
	print("Player: " .. player.Name)

	healConnections[player.UserId] = RunService.Heartbeat:Connect(function()
		if not player.Character or not player.Character:FindFirstChild("Humanoid") then
			SafeZoneSystem.stopHealing(player)
			return
		end

		local isInSafeZone = SafeZoneSystem.isPlayerInSafeZone(player)
		if not isInSafeZone then
			SafeZoneSystem.stopHealing(player)
			return
		end

		local humanoid = player.Character.Humanoid
		if humanoid.Health < humanoid.MaxHealth then
			local healAmount = SAFEZONE_CONFIG.healRate * SAFEZONE_CONFIG.healInterval
			local newHealth = math.min(humanoid.Health + healAmount, humanoid.MaxHealth)
			humanoid.Health = newHealth

			-- Show healing effect
			SafeZoneSystem.showHealingEffect(player.Character.HumanoidRootPart)

			-- Fire healing event for client popup
			local healingRemote = ReplicatedStorage:FindFirstChild("HealingEvent")
			if healingRemote then
				healingRemote:FireClient(player, healAmount)
			end
		end
	end)

	playersInSafeZone[player.UserId] = true
end

-- Stop healing player
function SafeZoneSystem.stopHealing(player)
	if healConnections[player.UserId] then
		healConnections[player.UserId]:Disconnect()
		healConnections[player.UserId] = nil
	end

	playersInSafeZone[player.UserId] = nil
	print("=== STOPPED HEALING ===")
	print("Player: " .. player.Name)
end

-- Show healing effect
function SafeZoneSystem.showHealingEffect(rootPart)
	local healingEffect = Instance.new("Part")
	healingEffect.Name = "HealingEffect"
	healingEffect.Size = Vector3.new(0.5, 0.5, 0.5)
	healingEffect.Material = Enum.Material.Neon
	healingEffect.Color = Color3.fromRGB(0, 255, 0)
	healingEffect.CanCollide = false
	healingEffect.Anchored = true
	healingEffect.CFrame = rootPart.CFrame * CFrame.new(0, 2, 0)
	healingEffect.Parent = workspace

	-- Animate healing effect
	local healingTween = TweenService:Create(
		healingEffect,
		TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Transparency = 1, Size = Vector3.new(1, 1, 1), CFrame = healingEffect.CFrame * CFrame.new(0, 2, 0) }
	)
	healingTween:Play()

	-- Remove healing effect
	game:GetService("Debris"):AddItem(healingEffect, 0.6)
end

-- Initialize SafeZone system
function SafeZoneSystem.initialize()
	print("=== SAFEZONE SYSTEM INITIALIZING ===")

	-- Create safezones for each world
	local worlds = workspace:FindFirstChild("Worlds")
	if worlds then
		for _, world in pairs(worlds:GetChildren()) do
			if world:IsA("Model") then
				local worldName = world.Name
				local worldSize = Vector3.new(100, 50, 100) -- Large safezone
				local worldPosition = Vector3.new(0, 25, 0) -- Center of world

				-- Adjust position based on world
				if worldName == "World_Natural" then
					worldPosition = Vector3.new(0, 25, 0)
				elseif worldName == "World_Desert" then
					worldPosition = Vector3.new(800, 25, 0)
				elseif worldName == "World_Fire" then
					worldPosition = Vector3.new(-800, 25, 0)
				end

				SafeZoneSystem.createSafeZone(worldPosition, worldSize, worldName)
			end
		end
	end

	-- Monitor players for safezone entry/exit
	RunService.Heartbeat:Connect(function()
		for _, player in pairs(Players:GetPlayers()) do
			if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
				local isInSafeZone = SafeZoneSystem.isPlayerInSafeZone(player)
				local wasInSafeZone = playersInSafeZone[player.UserId] or false

				if isInSafeZone and not wasInSafeZone then
					-- Player entered safezone
					SafeZoneSystem.startHealing(player)
				elseif not isInSafeZone and wasInSafeZone then
					-- Player left safezone
					SafeZoneSystem.stopHealing(player)
				end
			end
		end
	end)

	-- Handle player leaving
	Players.PlayerRemoving:Connect(function(player)
		SafeZoneSystem.stopHealing(player)
	end)

	print("=== SAFEZONE SYSTEM INITIALIZED ===")
end

-- Get safezone data
function SafeZoneSystem.getSafeZones()
	return safeZones
end

-- Get players in safezone
function SafeZoneSystem.getPlayersInSafeZone()
	return playersInSafeZone
end

-- Check if monster can attack player (not in safezone)
function SafeZoneSystem.canMonsterAttackPlayer(player)
	return not SafeZoneSystem.isPlayerInSafeZone(player)
end

return SafeZoneSystem
