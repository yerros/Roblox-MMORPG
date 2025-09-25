--[[
	PlayerDisplay Module
	Menampilkan rank dan info player di atas karakter
]]

local PlayerDisplay = {}

-- Dependencies
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Private variables
local playerDisplays = {}

-- Private functions
local function createPlayerDisplay(player)
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

	-- Create BillboardGui
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "PlayerDisplay"
	billboardGui.Adornee = humanoidRootPart
	billboardGui.Size = UDim2.fromOffset(300, 80)
	billboardGui.AlwaysOnTop = true
	billboardGui.MaxDistance = 200
	billboardGui.StudsOffset = Vector3.new(0, 3, 0)
	billboardGui.Parent = humanoidRootPart

	-- Main frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame.BackgroundTransparency = 0.3
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = billboardGui

	-- Corner rounding
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	-- Player name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "PlayerName"
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = player.DisplayName
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextStrokeTransparency = 0.5
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 16
	nameLabel.TextScaled = false
	nameLabel.Size = UDim2.fromScale(1, 0.4)
	nameLabel.Position = UDim2.fromScale(0, 0.1)
	nameLabel.Parent = frame

	-- Rank display
	local rankLabel = Instance.new("TextLabel")
	rankLabel.Name = "RankDisplay"
	rankLabel.BackgroundTransparency = 1
	rankLabel.Text = "Newbie 👶"
	rankLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	rankLabel.TextStrokeTransparency = 0.3
	rankLabel.Font = Enum.Font.Gotham
	rankLabel.TextSize = 14
	rankLabel.TextScaled = false
	rankLabel.Size = UDim2.fromScale(1, 0.3)
	rankLabel.Position = UDim2.fromScale(0, 0.5)
	rankLabel.Parent = frame

	-- Rebirth display
	local rebirthLabel = Instance.new("TextLabel")
	rebirthLabel.Name = "RebirthDisplay"
	rebirthLabel.BackgroundTransparency = 1
	rebirthLabel.Text = "Rebirth: 0"
	rebirthLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
	rebirthLabel.TextStrokeTransparency = 0.3
	rebirthLabel.Font = Enum.Font.Gotham
	rebirthLabel.TextSize = 12
	rebirthLabel.TextScaled = false
	rebirthLabel.Size = UDim2.fromScale(1, 0.2)
	rebirthLabel.Position = UDim2.fromScale(0, 0.8)
	rebirthLabel.Parent = frame

	playerDisplays[player.UserId] = {
		billboard = billboardGui,
		rankLabel = rankLabel,
		rebirthLabel = rebirthLabel,
	}

	return billboardGui
end

local function updatePlayerDisplay(player, rankData)
	local display = playerDisplays[player.UserId]
	if not display then
		return
	end

	local rank = rankData.current
	local rebirths = rankData.rebirths or 0

	-- Update rank display
	display.rankLabel.Text = rank.display .. " " .. rank.icon
	display.rankLabel.TextColor3 = rank.color

	-- Update rebirth display
	display.rebirthLabel.Text = "Rebirth: " .. rebirths
	if rebirths > 0 then
		display.rebirthLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
	else
		display.rebirthLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	end
end

-- Public functions
function PlayerDisplay.createDisplay(player)
	return createPlayerDisplay(player)
end

function PlayerDisplay.updateDisplay(player, rankData)
	updatePlayerDisplay(player, rankData)
end

function PlayerDisplay.removeDisplay(player)
	local display = playerDisplays[player.UserId]
	if display and display.billboard then
		display.billboard:Destroy()
		playerDisplays[player.UserId] = nil
	end
end

function PlayerDisplay.initialize()
	-- Create displays for existing players
	for _, player in pairs(Players:GetPlayers()) do
		if player.Character then
			createPlayerDisplay(player)
		end
	end

	-- Handle new players
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			wait(1) -- Wait for character to fully load
			createPlayerDisplay(player)
		end)
	end)

	-- Handle player leaving
	Players.PlayerRemoving:Connect(function(player)
		PlayerDisplay.removeDisplay(player)
	end)
end

return PlayerDisplay
