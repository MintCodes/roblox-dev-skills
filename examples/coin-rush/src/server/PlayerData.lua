--!strict
-- Minimal, guarded player data store.
--
-- This is deliberately dependency-free so the example runs with Rojo alone.
-- In a real game replace the body with ProfileStore (session locking, safe
-- reconciliation, no cross-server races). The public API here is shaped so
-- that swap touches this file only:
--   PlayerData.load(player) -> data
--   PlayerData.get(player) -> data?
--   PlayerData.save(player)
--   PlayerData.release(player)

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local store = DataStoreService:GetDataStore(Config.DataStoreName)

local cache: { [Player]: { coins: number, wins: number, version: number } } = {}
local dirty: { [Player]: boolean } = {}

local PlayerData = {}

local function default(): { coins: number, wins: number, version: number }
	return { coins = 0, wins = 0, version = Config.SchemaVersion }
end

function PlayerData.load(player: Player)
	local ok, result = pcall(function()
		return store:GetAsync("User_" .. player.UserId)
	end)
	if not ok then
		warn(("PlayerData: load failed for %s: %s"):format(player.Name, tostring(result)))
		-- Do not silently hand out fresh data that will overwrite real data later.
		-- Refuse the session instead: the player rejoins rather than loses progress.
		player:Kick("Your data could not be loaded. Please rejoin.")
		return nil
	end
	local data = result or default()
	if typeof(data) ~= "table" then
		data = default()
	end
	data.version = data.version or Config.SchemaVersion
	cache[player] = data
	return data
end

function PlayerData.get(player: Player)
	return cache[player]
end

function PlayerData.markDirty(player: Player)
	dirty[player] = true
end

function PlayerData.save(player: Player)
	local data = cache[player]
	if not data then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync("User_" .. player.UserId, data)
	end)
	if ok then
		dirty[player] = nil
	else
		warn(("PlayerData: save failed for %s: %s"):format(player.Name, tostring(err)))
	end
end

function PlayerData.release(player: Player)
	PlayerData.save(player)
	cache[player] = nil
	dirty[player] = nil
end

function PlayerData.startAutosave()
	task.spawn(function()
		while true do
			task.wait(Config.SaveIntervalSeconds)
			for player in pairs(cache) do
				if dirty[player] then
					PlayerData.save(player)
				end
			end
		end
	end)
end

Players.PlayerRemoving:Connect(PlayerData.release)

game:BindToClose(function()
	if RunService:IsStudio() then
		return
	end
	for player in pairs(cache) do
		PlayerData.save(player)
	end
	task.wait(2)
end)

return PlayerData
