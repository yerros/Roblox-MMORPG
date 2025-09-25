--[[
	RankSystem Module
	Sistem rank dan rebirth untuk MMORPG
]]

local RankSystem = {}

-- Dependencies
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Rank definitions
local RANKS = {
	-- Newbie Ranks
	{
		id = 1,
		name = "Newbie",
		display = "Newbie",
		color = Color3.fromRGB(200, 200, 200),
		icon = "👶",
		xpRequired = 0,
	},
	{
		id = 2,
		name = "Novice",
		display = "Novice",
		color = Color3.fromRGB(150, 200, 150),
		icon = "🌱",
		xpRequired = 100,
	},

	-- Beginner Ranks
	{
		id = 3,
		name = "Beginner",
		display = "Beginner",
		color = Color3.fromRGB(100, 150, 255),
		icon = "🎯",
		xpRequired = 300,
	},
	{
		id = 4,
		name = "Rookie",
		display = "Rookie",
		color = Color3.fromRGB(80, 120, 200),
		icon = "⚡",
		xpRequired = 600,
	},

	-- Mid Ranks
	{
		id = 5,
		name = "Apprentice",
		display = "Apprentice",
		color = Color3.fromRGB(255, 200, 100),
		icon = "⚔️",
		xpRequired = 1200,
	},
	{
		id = 6,
		name = "Adventurer",
		display = "Adventurer",
		color = Color3.fromRGB(255, 150, 50),
		icon = "🗺️",
		xpRequired = 2500,
	},
	{
		id = 7,
		name = "Warrior",
		display = "Warrior",
		color = Color3.fromRGB(200, 100, 100),
		icon = "🛡️",
		xpRequired = 5000,
	},

	-- Advanced Ranks
	{
		id = 8,
		name = "Elite",
		display = "Elite",
		color = Color3.fromRGB(150, 100, 200),
		icon = "🏅",
		xpRequired = 10000,
	},
	{
		id = 9,
		name = "Master",
		display = "Master",
		color = Color3.fromRGB(200, 150, 50),
		icon = "⭐",
		xpRequired = 20000,
	},
	{
		id = 10,
		name = "Grandmaster",
		display = "Grandmaster",
		color = Color3.fromRGB(255, 100, 100),
		icon = "👑",
		xpRequired = 40000,
	},

	-- Highest Ranks
	{
		id = 11,
		name = "Hero",
		display = "Hero",
		color = Color3.fromRGB(255, 215, 0),
		icon = "🌟",
		xpRequired = 80000,
	},
	{
		id = 12,
		name = "Legend",
		display = "Legend",
		color = Color3.fromRGB(255, 0, 255),
		icon = "💎",
		xpRequired = 150000,
	},
	{
		id = 13,
		name = "Immortal",
		display = "Immortal",
		color = Color3.fromRGB(255, 255, 255),
		icon = "✨",
		xpRequired = 300000,
	},
}

-- Player data storage
local playerData = {}

-- Private functions
local function getPlayerData(player)
	if not playerData[player.UserId] then
		playerData[player.UserId] = {
			rankId = 1,
			xp = 0,
			rebirths = 0,
			totalXp = 0,
		}
	end
	return playerData[player.UserId]
end

local function getRankById(rankId)
	for _, rank in ipairs(RANKS) do
		if rank.id == rankId then
			return rank
		end
	end
	return RANKS[1] -- Default to Newbie
end

local function getNextRank(currentRankId)
	for _, rank in ipairs(RANKS) do
		if rank.id > currentRankId then
			return rank
		end
	end
	return nil -- Max rank reached
end

local function calculateRequiredXp(rankId, rebirths)
	local baseXp = getRankById(rankId).xpRequired
	local rebirthMultiplier = 1 + (rebirths * 0.5) -- 50% increase per rebirth
	return math.floor(baseXp * rebirthMultiplier)
end

-- Public functions
function RankSystem.getPlayerRank(player)
	local data = getPlayerData(player)
	return getRankById(data.rankId)
end

function RankSystem.getPlayerData(player)
	return getPlayerData(player)
end

function RankSystem.addXP(player, amount)
	print("=== RANK SYSTEM ADD XP ===")
	print("Player: " .. player.Name)
	print("Amount: " .. amount)

	local data = getPlayerData(player)
	local oldXP = data.xp
	data.xp = data.xp + amount
	data.totalXp = data.totalXp + amount

	print("Old XP: " .. oldXP)
	print("New XP: " .. data.xp)

	-- Notify client XP gained
	local xpRemote = ReplicatedStorage:FindFirstChild("XpGainedEvent")
	if xpRemote then
		xpRemote:FireClient(player, amount)
		print("XpGainedEvent fired!")
	else
		print("XpGainedEvent not found!")
	end

	-- Fire rank data event for XP bar update
	local rankDataRemote = ReplicatedStorage:FindFirstChild("RankDataEvent")
	if rankDataRemote then
		local rankData = RankSystem.getRankProgress(player)
		print("=== SENDING RANK DATA EVENT ===")
		print("Player: " .. player.Name)
		print("Rank Data:", rankData)
		rankDataRemote:FireClient(player, rankData)
		print("RankDataEvent fired!")
	else
		print("RankDataEvent not found!")
	end

	local nextRank = getNextRank(data.rankId)
	-- Check for rank up
	if nextRank and data.xp >= calculateRequiredXp(nextRank.id, data.rebirths) then
		data.rankId = nextRank.id
		data.xp = data.xp - calculateRequiredXp(nextRank.id, data.rebirths)

		-- Fire rank up event
		local rankUpRemote = ReplicatedStorage:FindFirstChild("RankUpEvent")
		if rankUpRemote then
			rankUpRemote:FireClient(player, nextRank)
		end

		-- Update XP bar after rank up
		if rankDataRemote then
			local rankData = RankSystem.getRankProgress(player)
			rankDataRemote:FireClient(player, rankData)
		end

		return true -- Ranked up
	end

	return false -- No rank up
end

function RankSystem.canRebirth(player)
	local data = getPlayerData(player)
	return data.rankId >= 13 and data.xp >= calculateRequiredXp(13, data.rebirths) -- Must be Immortal with max XP
end

function RankSystem.rebirth(player)
	if not RankSystem.canRebirth(player) then
		return false
	end

	local data = getPlayerData(player)
	data.rebirths = data.rebirths + 1
	data.rankId = 1 -- Reset to Newbie
	data.xp = 0

	-- Fire rebirth event
	local rebirthRemote = ReplicatedStorage:FindFirstChild("RebirthEvent")
	if rebirthRemote then
		rebirthRemote:FireClient(player, data.rebirths)
	end

	return true
end

function RankSystem.getRankProgress(player)
	local data = getPlayerData(player)
	local currentRank = getRankById(data.rankId)
	local nextRank = getNextRank(data.rankId)

	if not nextRank then
		return {
			currentRank = currentRank,
			nextRank = nil,
			currentXP = data.xp,
			progress = 1,
			canRebirth = RankSystem.canRebirth(player),
		}
	end

	local requiredXp = calculateRequiredXp(nextRank.id, data.rebirths)
	local progress = math.min(data.xp / requiredXp, 1)

	return {
		currentRank = currentRank,
		nextRank = nextRank,
		currentXP = data.xp,
		progress = progress,
		canRebirth = RankSystem.canRebirth(player),
	}
end

function RankSystem.getAllRanks()
	return RANKS
end

function RankSystem.initialize()
	-- Create RemoteEvents for client communication
	local rankUpRemote = ReplicatedStorage:FindFirstChild("RankUpEvent")
	if not rankUpRemote then
		rankUpRemote = Instance.new("RemoteEvent")
		rankUpRemote.Name = "RankUpEvent"
		rankUpRemote.Parent = ReplicatedStorage
	end

	local rebirthRemote = ReplicatedStorage:FindFirstChild("RebirthEvent")
	if not rebirthRemote then
		rebirthRemote = Instance.new("RemoteEvent")
		rebirthRemote.Name = "RebirthEvent"
		rebirthRemote.Parent = ReplicatedStorage
	end

	local rankDataRemote = ReplicatedStorage:FindFirstChild("RankDataEvent")
	if not rankDataRemote then
		rankDataRemote = Instance.new("RemoteEvent")
		rankDataRemote.Name = "RankDataEvent"
		rankDataRemote.Parent = ReplicatedStorage
	end

	local xpRemote = ReplicatedStorage:FindFirstChild("XpGainedEvent")
	if not xpRemote then
		xpRemote = Instance.new("RemoteEvent")
		xpRemote.Name = "XpGainedEvent"
		xpRemote.Parent = ReplicatedStorage
	end

	local damageRemote = ReplicatedStorage:FindFirstChild("DamageDealtEvent")
	if not damageRemote then
		damageRemote = Instance.new("RemoteEvent")
		damageRemote.Name = "DamageDealtEvent"
		damageRemote.Parent = ReplicatedStorage
	end

	local healingRemote = ReplicatedStorage:FindFirstChild("HealingEvent")
	if not healingRemote then
		healingRemote = Instance.new("RemoteEvent")
		healingRemote.Name = "HealingEvent"
		healingRemote.Parent = ReplicatedStorage
	end

	local rankDataEvent = ReplicatedStorage:FindFirstChild("RankDataEvent")
	if not rankDataEvent then
		rankDataEvent = Instance.new("RemoteEvent")
		rankDataEvent.Name = "RankDataEvent"
		rankDataEvent.Parent = ReplicatedStorage
	end
end

-- Auto-save player data when they leave
Players.PlayerRemoving:Connect(function(player)
	-- In a real game, save to DataStore here
	-- For now, data is stored in memory
	print("Player " .. player.Name .. " left, data saved in memory")
end)

return RankSystem
