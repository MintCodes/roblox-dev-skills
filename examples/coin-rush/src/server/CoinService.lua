--!strict
-- Server-owned scoring. The client never tells the server how many coins it has.
--
-- Validation on pickup:
--   1. the toucher is a player character
--   2. the coin exists and has not been claimed
--   3. the player is within PickupRadius studs of the coin
--   4. the player has not picked up within PickupCooldown
-- Only then does the score change.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Remotes = require(game:GetService("ReplicatedStorage").Shared.Remotes)
local PlayerData = require(script.Parent.PlayerData)

local CoinService = {}

local lastPickup: { [Player]: number } = {}
local coinFolder = Instance.new("Folder")
coinFolder.Name = "Coins"
coinFolder.Parent = Workspace

local function spawnCoin(position: Vector3)
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Shape = Enum.PartType.Cylinder
	coin.Size = Config.CoinSize
	coin.Color = Config.CoinColor
	coin.Material = Enum.Material.Neon
	coin.Anchored = true
	coin.CanCollide = false
	coin.CanTouch = true
	coin.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	coin.Parent = coinFolder

	local claimed = false
	coin.Touched:Connect(function(hit)
		if claimed then
			return
		end
		local character = hit:FindFirstAncestorOfClass("Model")
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local data = PlayerData.get(player)
		if not data then
			return
		end

		local now = os.clock()
		local last = lastPickup[player] or 0
		if now - last < Config.PickupCooldown then
			return
		end
		if (character:GetPivot().Position - coin.Position).Magnitude > Config.PickupRadius then
			return
		end

		claimed = true
		lastPickup[player] = now

		data.coins += 1
		PlayerData.markDirty(player)
		Remotes.getScoreChanged():FireClient(player, data.coins, Config.CoinsToWin)

		if data.coins >= Config.CoinsToWin then
			data.wins += 1
			data.coins = 0
			PlayerData.markDirty(player)
			Remotes.getRunWon():FireClient(player, data.wins)
		end

		coin:Destroy()
		task.delay(Config.CoinRespawnSeconds, function()
			if #coinFolder:GetChildren() < Config.MaxCoinsInWorld then
				spawnCoin(position)
			end
		end)
	end)
end

function CoinService.start()
	local anchor = Workspace:WaitForChild(Config.CoinSpawnName, 10)
	if not anchor or not anchor:IsA("BasePart") then
		warn("CoinService: add a Part named " .. Config.CoinSpawnName .. " to Workspace")
		return
	end
	for index = 1, Config.MaxCoinsInWorld do
		local angle = (index / Config.MaxCoinsInWorld) * math.pi * 2
		local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 12
		spawnCoin(anchor.Position + offset + Vector3.new(0, 3, 0))
	end
end

Players.PlayerRemoving:Connect(function(player)
	lastPickup[player] = nil
end)

return CoinService
