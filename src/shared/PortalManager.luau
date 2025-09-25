--[[
	PortalManager Module
	Mengelola sistem portal teleport antar world
]]

local PortalManager = {}

-- Dependencies
local Players = game:GetService("Players")

-- Private variables
local portalCooldownByChar = {}
local MAX_LABEL_DISTANCE = 120

-- Private functions
local function createPortal(wfolder, fromCenter, offset, targetFolderName, color, onTeleport)
	local portal = Instance.new("Part")
	portal.Name = "PortalTo_" .. targetFolderName
	portal.Anchored = true
	portal.CanCollide = false
	portal.Material = Enum.Material.Neon
	portal.Color = color
	portal.Size = Vector3.new(6, 10, 2)
	portal.CFrame = CFrame.new(fromCenter + offset) * CFrame.Angles(0, math.rad(180), 0)
	portal.Parent = wfolder

	-- Label tujuan portal (tidak tembus dinding, jarak terbatas)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PortalLabel"
	gui.Adornee = portal
	gui.Size = UDim2.fromOffset(220, 50)
	gui.AlwaysOnTop = false
	gui.MaxDistance = MAX_LABEL_DISTANCE
	gui.StudsOffset = Vector3.new(0, 7, 0)
	gui.Parent = portal

	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Text = "Portal → " .. (targetFolderName:gsub("World_", ""))
	tl.TextColor3 = Color3.fromRGB(255, 255, 255)
	tl.TextStrokeTransparency = 0.3
	tl.Font = Enum.Font.GothamBold
	tl.TextScaled = true
	tl.Size = UDim2.fromScale(1, 1)
	tl.Parent = gui

	portal.Touched:Connect(function(hit)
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

		local last = portalCooldownByChar[model]
		local now = os.clock()
		if last and now - last < 1.0 then
			return
		end
		portalCooldownByChar[model] = now

		-- Callback untuk custom teleport logic
		if onTeleport then
			onTeleport(model, player, targetFolderName)
		end
	end)

	return portal
end

-- Public functions
function PortalManager.createPortal(wfolder, fromCenter, offset, targetFolderName, color, onTeleport)
	return createPortal(wfolder, fromCenter, offset, targetFolderName, color, onTeleport)
end

function PortalManager.setupWorldPortals(worldMapGenerator, themeRemote)
	local natural = worldMapGenerator.getWorld("World_Natural")
	local desert = worldMapGenerator.getWorld("World_Desert")
	local fire = worldMapGenerator.getWorld("World_Fire")

	if not (natural and desert and fire) then
		warn("Worlds not found for portal setup")
		return
	end

	local nc = Vector3.new(0, 10, 0)
	local dc = Vector3.new(800, 10, 0)
	local fc = Vector3.new(-800, 10, 0)

	-- Teleport callback function
	local function onTeleport(model, player, targetFolderName)
		local targetWorld = worldMapGenerator.getWorld(targetFolderName)
		local targetSpawn = worldMapGenerator.getSpawn(targetWorld)
		if targetWorld and targetSpawn then
			model:MoveTo(targetSpawn.Position + Vector3.new(0, 5, 0))
			local themeName = targetFolderName == "World_Natural" and "Natural"
				or (targetFolderName == "World_Desert" and "Desert" or "Fire")
			themeRemote:FireClient(player, themeName)
		end
	end

	-- Portal di Natural
	createPortal(natural, nc, Vector3.new(150, 5, 0), "World_Desert", Color3.fromRGB(255, 215, 64), onTeleport)
	createPortal(natural, nc, Vector3.new(-150, 5, 0), "World_Fire", Color3.fromRGB(244, 67, 54), onTeleport)

	-- Portal di Desert
	createPortal(desert, dc, Vector3.new(-150, 5, 0), "World_Natural", Color3.fromRGB(129, 199, 132), onTeleport)
	createPortal(desert, dc, Vector3.new(0, 5, 150), "World_Fire", Color3.fromRGB(244, 67, 54), onTeleport)

	-- Portal di Fire
	createPortal(fire, fc, Vector3.new(150, 5, 0), "World_Natural", Color3.fromRGB(129, 199, 132), onTeleport)
	createPortal(fire, fc, Vector3.new(0, 5, -150), "World_Desert", Color3.fromRGB(255, 215, 64), onTeleport)
end

return PortalManager
