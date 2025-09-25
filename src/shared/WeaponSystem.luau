--[[
	WeaponSystem Module
	Sistem weapon untuk MMORPG
]]

local WeaponSystem = {}

-- Dependencies
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- Weapon definitions
local WEAPONS = {
	{
		name = "Basic Sword",
		display = "Basic Sword",
		damage = 25,
		range = 8,
		cooldown = 1.0,
		color = Color3.fromRGB(200, 200, 200),
		icon = "⚔️",
	},
	{
		name = "Iron Sword",
		display = "Iron Sword",
		damage = 40,
		range = 10,
		cooldown = 0.8,
		color = Color3.fromRGB(150, 150, 150),
		icon = "🗡️",
	},
	{
		name = "Steel Sword",
		display = "Steel Sword",
		damage = 60,
		range = 12,
		cooldown = 0.6,
		color = Color3.fromRGB(100, 100, 100),
		icon = "⚔️",
	},
}

-- Private variables
local playerWeapons = {}
local lastAttackTime = {}

-- Private functions
local function createSwordTool(weaponData)
	local tool = Instance.new("Tool")
	tool.Name = weaponData.name
	tool.RequiresHandle = true

	-- Handle (the sword part)
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.2, 4, 0.2)
	handle.Material = Enum.Material.Neon
	handle.Color = weaponData.color
	handle.CanCollide = false
	handle.Parent = tool

	-- Sword blade
	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Size = Vector3.new(0.1, 2, 1)
	blade.Material = Enum.Material.Neon
	blade.Color = weaponData.color
	blade.CanCollide = false
	blade.CFrame = handle.CFrame * CFrame.new(0, 1, 0)
	blade.Parent = tool

	-- Weld blade to handle
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = blade
	weld.Parent = handle

	-- Make handle the primary part
	tool.PrimaryPart = handle

	-- Tool properties
	tool.CanBeDropped = false
	tool.ManualActivationOnly = false

	return tool
end

local function getWeaponData(weaponName)
	for _, weapon in ipairs(WEAPONS) do
		if weapon.name == weaponName then
			return weapon
		end
	end
	return WEAPONS[1] -- Default to Basic Sword
end

local function findTargetsInRange(player, range)
	local targets = {}
	local character = player.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then
		print("No character or HumanoidRootPart for player: " .. player.Name)
		return targets
	end

	local playerPosition = character.HumanoidRootPart.Position
	print("Player position: " .. tostring(playerPosition))

	-- Check monsters
	local monsterSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterSystem"))
	local activeMonsters = monsterSystem.getActiveMonsters()
	print("Total active monsters: " .. #activeMonsters)

	for monster, monsterData in pairs(activeMonsters) do
		local monsterRoot = monster:FindFirstChild("HumanoidRootPart")
		if monsterRoot then
			local distance = (monsterRoot.Position - playerPosition).Magnitude
			print("Monster " .. monster.Name .. " at distance: " .. distance .. " (range: " .. range .. ")")
			if distance <= range then
				table.insert(targets, {
					model = monster,
					humanoid = monster:FindFirstChildOfClass("Humanoid"),
					distance = distance,
					monsterData = monsterData, -- Use the monsterData
				})
				print("Added to targets: " .. monster.Name)
			end
		else
			print("Monster " .. monster.Name .. " has no HumanoidRootPart")
		end
	end

	print("Final targets count: " .. #targets)
	return targets
end

local function attackTarget(player, weaponData)
	print("=== ATTACK TARGET DEBUG ===")
	print("Weapon range: " .. weaponData.range)

	local targets = findTargetsInRange(player, weaponData.range)
	print("Targets found: " .. #targets)

	if #targets == 0 then
		print("No targets in range!")
		return false -- No targets in range
	end

	-- Find closest target
	local closestTarget = nil
	local closestDistance = math.huge

	for i, target in ipairs(targets) do
		print("Target " .. i .. ": " .. target.model.Name .. " at distance " .. target.distance)
		if target.distance < closestDistance then
			closestDistance = target.distance
			closestTarget = target
		end
	end

	if closestTarget and closestTarget.humanoid then
		print("Attacking: " .. closestTarget.model.Name)
		closestTarget.humanoid:TakeDamage(weaponData.damage)
		print(player.Name .. " dealt " .. weaponData.damage .. " damage to " .. closestTarget.model.Name)

		-- Fire damage dealt event
		local damageRemote = game:GetService("ReplicatedStorage"):FindFirstChild("DamageDealtEvent")
		if damageRemote then
			damageRemote:FireClient(player, weaponData.damage)
		end

		return true
	else
		print("No valid target to attack!")
	end

	return false
end

-- Public functions
function WeaponSystem.giveWeapon(player, weaponName)
	print("=== GIVING WEAPON ===")
	print("Player: " .. player.Name)
	print("Weapon: " .. weaponName)
	print("Player has character: " .. tostring(player.Character ~= nil))
	if player.Character then
		print("Character has Backpack: " .. tostring(player.Character:FindFirstChild("Backpack") ~= nil))
		print("Character has Humanoid: " .. tostring(player.Character:FindFirstChild("Humanoid") ~= nil))
	end

	-- Check if player already has a weapon
	if playerWeapons[player.UserId] then
		print("Player already has weapon, skipping...")
		return
	end

	local weaponData = getWeaponData(weaponName)
	local tool = createSwordTool(weaponData)
	print("Tool created: " .. tool.Name)

	-- Store weapon data
	playerWeapons[player.UserId] = weaponData

	-- Give tool to player.Backpack (Backpack belongs to Player, not Character)
	local backpack = player:WaitForChild("Backpack")
	tool.Parent = backpack
	print("Tool parented to player.Backpack: " .. tool.Name)
	print("Backpack children count: " .. #backpack:GetChildren())

	-- Equip if character and humanoid are ready
	local currentCharacter = player.Character
	print("Current character exists: " .. tostring(currentCharacter ~= nil))
	if currentCharacter then
		local humanoid = currentCharacter:FindFirstChildOfClass("Humanoid")
		print("Humanoid exists: " .. tostring(humanoid ~= nil))
		if humanoid then
			spawn(function()
				wait(0.1)
				if tool.Parent == backpack then
					print("Equipping weapon...")
					humanoid:EquipTool(tool)
					print("Weapon equipped!")
				else
					print("Tool not in backpack during equip attempt")
				end
			end)
		else
			print("Waiting for humanoid to be added...")
			-- Equip on humanoid available
			currentCharacter.ChildAdded:Connect(function(child)
				if child:IsA("Humanoid") then
					print("Humanoid added, equipping weapon...")
					spawn(function()
						wait(0.1)
						if tool.Parent == backpack then
							print("Equipping weapon after humanoid added...")
							child:EquipTool(tool)
							print("Weapon equipped after humanoid added!")
						else
							print("Tool not in backpack after humanoid added")
						end
					end)
				end
			end)
		end
	else
		print("Waiting for character to spawn...")
		-- Equip after character spawns
		player.CharacterAdded:Connect(function(spawnedCharacter)
			print("Character spawned, equipping weapon...")
			local humanoid = spawnedCharacter:WaitForChild("Humanoid")
			spawn(function()
				wait(0.1)
				if tool.Parent == backpack then
					print("Equipping weapon after character spawn...")
					humanoid:EquipTool(tool)
					print("Weapon equipped after character spawn!")
				else
					print("Tool not in backpack after character spawn")
				end
			end)
		end)
	end

	-- Handle tool activation
	tool.Activated:Connect(function()
		print("=== WEAPON ACTIVATED ===")
		print("Player: " .. player.Name)
		print("Weapon: " .. weaponData.name)

		local now = tick()
		if lastAttackTime[player.UserId] and now - lastAttackTime[player.UserId] < weaponData.cooldown then
			print(
				"Still on cooldown: " .. (weaponData.cooldown - (now - lastAttackTime[player.UserId])) .. "s remaining"
			)
			return -- Still on cooldown
		end

		lastAttackTime[player.UserId] = now
		print("Attack started!")

		-- Deal damage first (no animation delay)
		local hit = attackTarget(player, weaponData)
		print("Attack result: " .. tostring(hit))

		-- Enhanced attack animation with visual effects
		local character = player.Character
		if
			character
			and character:FindFirstChildOfClass("Humanoid")
			and character:FindFirstChild("HumanoidRootPart")
		then
			local humanoid = character.Humanoid
			local rootPart = character.HumanoidRootPart

			-- Create attack animation using TweenService
			spawn(function()
				-- Step 1: Prepare punch stance (arm back)
				humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
				local originalCFrame = rootPart.CFrame
				local punchPrepCFrame = originalCFrame * CFrame.new(0, 0, 0.3) * CFrame.Angles(math.rad(5), 0, 0)

				local tween1 = TweenService:Create(
					rootPart,
					TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ CFrame = punchPrepCFrame }
				)
				tween1:Play()
				tween1.Completed:Wait()

				-- Step 2: Punch motion (arm forward with body lean)
				local punchCFrame = originalCFrame * CFrame.new(0, 0, -0.5) * CFrame.Angles(math.rad(-8), 0, 0)
				local tween2 = TweenService:Create(
					rootPart,
					TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ CFrame = punchCFrame }
				)
				tween2:Play()

				-- Add visual effect during punch
				if hit then
					-- Create punch impact effect
					local punchEffect = Instance.new("Part")
					punchEffect.Name = "PunchEffect"
					punchEffect.Size = Vector3.new(0.2, 0.2, 0.2)
					punchEffect.Material = Enum.Material.Neon
					punchEffect.Color = Color3.fromRGB(255, 200, 100)
					punchEffect.CanCollide = false
					punchEffect.Anchored = true
					punchEffect.CFrame = rootPart.CFrame * CFrame.new(0, 0, -1.5)
					punchEffect.Parent = workspace

					-- Animate punch effect
					local punchTween = TweenService:Create(
						punchEffect,
						TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Transparency = 1, Size = Vector3.new(0.5, 0.5, 0.5) }
					)
					punchTween:Play()

					-- Remove punch effect
					game:GetService("Debris"):AddItem(punchEffect, 0.5)
				end

				tween2.Completed:Wait()

				-- Step 3: Return to normal position
				local tween3 = TweenService:Create(
					rootPart,
					TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ CFrame = originalCFrame }
				)
				tween3:Play()
				tween3.Completed:Wait()

				-- Step 4: Return to normal state
				humanoid:ChangeState(Enum.HumanoidStateType.Running)
			end)
		end
	end)

	return tool
end

function WeaponSystem.getPlayerWeapon(player)
	return playerWeapons[player.UserId]
end

function WeaponSystem.upgradeWeapon(player, newWeaponName)
	local newWeaponData = getWeaponData(newWeaponName)
	playerWeapons[player.UserId] = newWeaponData

	-- Remove old weapon and give new one
	local backpack = player:FindFirstChild("Backpack") or player:WaitForChild("Backpack")
	for _, tool in pairs(backpack:GetChildren()) do
		if tool:IsA("Tool") and tool.Name:find("Sword") then
			tool:Destroy()
		end
	end

	WeaponSystem.giveWeapon(player, newWeaponName)
end

function WeaponSystem.initialize()
	print("=== WEAPON SYSTEM INITIALIZING ===")
	local existingPlayers = Players:GetPlayers()
	print("Existing players: " .. #existingPlayers)

	-- Give default weapon to all existing players
	for _, player in pairs(existingPlayers) do
		if player.Character then
			print("Player " .. player.Name .. " has character, giving weapon immediately")
			WeaponSystem.giveWeapon(player, "Basic Sword")
		else
			-- Wait for character to spawn
			print("Player " .. player.Name .. " has no character, waiting for spawn...")
			player.CharacterAdded:Connect(function(character)
				print("Character spawned for " .. player.Name .. ", giving weapon...")
				character:WaitForChild("Humanoid")
				WeaponSystem.giveWeapon(player, "Basic Sword")
			end)
		end
	end

	-- Handle new players and character respawns
	Players.PlayerAdded:Connect(function(player)
		print("New player joined: " .. player.Name)
		player.CharacterAdded:Connect(function(character)
			print("Character spawned for new player " .. player.Name .. ", giving weapon...")
			character:WaitForChild("Humanoid")
			-- Add small delay to ensure character is fully loaded
			spawn(function()
				wait(0.5)
				WeaponSystem.giveWeapon(player, "Basic Sword")
			end)
		end)
	end)

	print("=== WEAPON SYSTEM INITIALIZED ===")
end

function WeaponSystem.getAllWeapons()
	return WEAPONS
end

return WeaponSystem
