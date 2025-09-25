print("Hello world, from client!")

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
-- local RunService = game:GetService("RunService") -- Not used currently

local themeRemote = ReplicatedStorage:WaitForChild("WorldThemeChanged")
local rankUpRemote = ReplicatedStorage:WaitForChild("RankUpEvent")
local rebirthRemote = ReplicatedStorage:WaitForChild("RebirthEvent")
local xpRemote = ReplicatedStorage:WaitForChild("XpGainedEvent")
local damageRemote = ReplicatedStorage:WaitForChild("DamageDealtEvent")
local rankDataRemote = ReplicatedStorage:WaitForChild("RankDataEvent")
local healingRemote = ReplicatedStorage:WaitForChild("HealingEvent")

-- XP Bar UI
local xpBarGui = nil
local xpBarFrame = nil
local xpBarFill = nil
local xpBarText = nil

-- Create XP Bar
local function createXPBar()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	-- Main ScreenGui
	xpBarGui = Instance.new("ScreenGui")
	xpBarGui.Name = "XPBarGui"
	xpBarGui.ResetOnSpawn = false
	xpBarGui.Parent = playerGui

	-- Background Frame (positioned next to HP bar in top right)
	xpBarFrame = Instance.new("Frame")
	xpBarFrame.Name = "XPBarFrame"
	xpBarFrame.Size = UDim2.fromScale(0.2, 0.025)
	xpBarFrame.Position = UDim2.fromScale(0.75, 0.05)
	xpBarFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	xpBarFrame.BorderSizePixel = 0
	xpBarFrame.Parent = xpBarGui

	-- Corner radius
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = xpBarFrame

	-- XP Fill Bar
	xpBarFill = Instance.new("Frame")
	xpBarFill.Name = "XPBarFill"
	xpBarFill.Size = UDim2.fromScale(0, 1)
	xpBarFill.Position = UDim2.fromScale(0, 0)
	xpBarFill.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
	xpBarFill.BorderSizePixel = 0
	xpBarFill.Parent = xpBarFrame

	-- Fill corner radius
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 8)
	fillCorner.Parent = xpBarFill

	-- XP Text
	xpBarText = Instance.new("TextLabel")
	xpBarText.Name = "XPBarText"
	xpBarText.Size = UDim2.fromScale(1, 1)
	xpBarText.Position = UDim2.fromScale(0, 0)
	xpBarText.BackgroundTransparency = 1
	xpBarText.Text = "XP: 0 / 100"
	xpBarText.TextColor3 = Color3.fromRGB(255, 255, 255)
	xpBarText.TextStrokeTransparency = 0.5
	xpBarText.Font = Enum.Font.GothamBold
	xpBarText.TextSize = 16
	xpBarText.TextScaled = true
	xpBarText.Parent = xpBarFrame
end

-- Update XP Bar
local function updateXPBar(currentXP, maxXP, rankName)
	print("=== UPDATING XP BAR ===")
	print("Current XP: " .. tostring(currentXP))
	print("Max XP: " .. tostring(maxXP))
	print("Rank Name: " .. tostring(rankName))

	if not xpBarFill or not xpBarText then
		print("XP Bar elements not found!")
		return
	end

	-- Validate inputs
	if not currentXP or not maxXP or not rankName then
		print("Invalid parameters for XP bar update!")
		return
	end

	local progress = math.min(currentXP / maxXP, 1)
	print("Progress: " .. progress)

	-- Animate fill bar
	local tween = TweenService:Create(xpBarFill, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
		Size = UDim2.fromScale(progress, 1),
	})
	tween:Play()

	-- Update text
	xpBarText.Text = rankName .. " - XP: " .. math.floor(currentXP) .. " / " .. math.floor(maxXP)
	print("XP Bar updated successfully!")
end

local function applyTheme(theme)
	-- Reset sederhana
	Lighting.FogEnd = 100000
	Lighting.FogStart = 0
	Lighting.ClockTime = 14
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(128, 128, 128)
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)

	if theme == "Natural" then
		Lighting.ClockTime = 12
		Lighting.Brightness = 2
		Lighting.FogEnd = 800
		Lighting.FogStart = 200
		Lighting.Ambient = Color3.fromRGB(170, 200, 170)
		Lighting.OutdoorAmbient = Color3.fromRGB(170, 200, 170)
	elseif theme == "Desert" then
		Lighting.ClockTime = 15
		Lighting.Brightness = 2.5
		Lighting.FogEnd = 450
		Lighting.FogStart = 150
		Lighting.Ambient = Color3.fromRGB(255, 214, 165)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 214, 165)
	elseif theme == "Fire" then
		Lighting.ClockTime = 18
		Lighting.Brightness = 1.6
		Lighting.FogEnd = 300
		Lighting.FogStart = 100
		Lighting.Ambient = Color3.fromRGB(255, 120, 80)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 120, 80)
	end
end

-- Rank up notification
local function showRankUpNotification(rank)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "RankUpNotification"
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(400, 100)
	frame.Position = UDim2.fromScale(0.5, 0.2)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = rank.color
	frame.BorderSizePixel = 0
	frame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🎉 RANK UP! 🎉\n" .. rank.display .. " " .. rank.icon
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.GothamBold
	label.TextSize = 24
	label.TextScaled = true
	label.Parent = frame

	-- Animate
	frame.Position = UDim2.fromScale(0.5, -0.2)
	local tween = TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
		Position = UDim2.fromScale(0.5, 0.2),
	})
	tween:Play()

	-- Auto remove
	game:GetService("Debris"):AddItem(screenGui, 3)
end

-- Rebirth notification
local function showRebirthNotification(rebirths)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "RebirthNotification"
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(500, 120)
	frame.Position = UDim2.fromScale(0.5, 0.3)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
	frame.BorderSizePixel = 0
	frame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "✨ REBIRTH! ✨\nRebirth Level: " .. rebirths
	label.TextColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.GothamBold
	label.TextSize = 28
	label.TextScaled = true
	label.Parent = frame

	-- Animate
	frame.Position = UDim2.fromScale(0.5, -0.3)
	local tween = TweenService:Create(frame, TweenInfo.new(0.8, Enum.EasingStyle.Elastic), {
		Position = UDim2.fromScale(0.5, 0.3),
	})
	tween:Play()

	-- Auto remove
	game:GetService("Debris"):AddItem(screenGui, 4)
end

-- Healing popup
local function showHealingPopup(amount)
	local player = Players.LocalPlayer
	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealingPopup"
	billboard.Adornee = hrp
	billboard.Size = UDim2.fromOffset(120, 30)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, 5, 0)
	billboard.Parent = hrp

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = "+" .. string.format("%.0f", amount) .. " HP"
	label.TextColor3 = Color3.fromRGB(0, 255, 0)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = billboard

	-- Float up + fade out
	local tween = TweenService:Create(billboard, TweenInfo.new(1.5, Enum.EasingStyle.Quad), {
		StudsOffset = Vector3.new(0, 7, 0),
	})
	tween:Play()

	local fadeTween = TweenService:Create(label, TweenInfo.new(1.5, Enum.EasingStyle.Quad), {
		TextTransparency = 1,
	})
	fadeTween:Play()

	-- Auto remove
	game:GetService("Debris"):AddItem(billboard, 2)
end

-- XP gained popup
local function showXpPopup(amount)
	local player = Players.LocalPlayer
	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "XpPopup"
	billboard.Adornee = hrp
	billboard.Size = UDim2.fromOffset(150, 40)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, 4.5, 0)
	billboard.Parent = hrp

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = "+" .. string.format("%.0f", amount) .. " XP"
	label.TextColor3 = Color3.fromRGB(0, 255, 140)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = billboard

	-- Float up + fade out
	local startOffset = billboard.StudsOffset
	local goal = { StudsOffset = startOffset + Vector3.new(0, 1.5, 0) }
	local tween =
		TweenService:Create(billboard, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), goal)
	tween:Play()

	game:GetService("Debris"):AddItem(billboard, 1.0)
end

-- Damage dealt popup
local function showDamagePopup(damage)
	local player = Players.LocalPlayer
	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "DamagePopup"
	billboard.Adornee = hrp
	billboard.Size = UDim2.fromOffset(120, 30)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, 5, 0)
	billboard.Parent = hrp

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = "-" .. math.floor(damage) .. " DMG"
	label.TextColor3 = Color3.fromRGB(255, 100, 100)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = billboard

	-- Float up + fade out
	local startOffset = billboard.StudsOffset
	local goal = { StudsOffset = startOffset + Vector3.new(0, 1, 0) }
	local tween =
		TweenService:Create(billboard, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), goal)
	tween:Play()

	game:GetService("Debris"):AddItem(billboard, 0.8)
end

-- Event connections
themeRemote.OnClientEvent:Connect(applyTheme)
rankUpRemote.OnClientEvent:Connect(showRankUpNotification)
rebirthRemote.OnClientEvent:Connect(showRebirthNotification)
xpRemote.OnClientEvent:Connect(showXpPopup)
damageRemote.OnClientEvent:Connect(showDamagePopup)
healingRemote.OnClientEvent:Connect(showHealingPopup)

-- XP Bar update when rank data changes
rankDataRemote.OnClientEvent:Connect(function(rankData)
	print("=== RANK DATA EVENT RECEIVED ===")
	print("Rank Data:", rankData)
	if rankData and rankData.currentXP and rankData.currentRank then
		local maxXP = 100 -- Default max XP
		if rankData.nextRank and rankData.nextRank.xpRequired then
			maxXP = rankData.nextRank.xpRequired
		end
		updateXPBar(rankData.currentXP, maxXP, rankData.currentRank.display)
	else
		print("Invalid rank data received!")
	end
end)

-- Create XP Bar on startup
createXPBar()

-- Initial XP bar update
local function updateInitialXPBar()
	local player = Players.LocalPlayer
	if player.Character then
		-- Server will send initial rank data automatically
		print("Character spawned, waiting for initial rank data...")
	end
end

-- Update XP bar when character spawns
Players.LocalPlayer.CharacterAdded:Connect(function()
	wait(1) -- Wait for systems to initialize
	updateInitialXPBar()
end)

-- Default: terapkan Natural saat awal
applyTheme("Natural")
