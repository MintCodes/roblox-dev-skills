--!strict
-- Bootstrap. Order matters: data before gameplay, gameplay before UI signals.

local Players = game:GetService("Players")

local PlayerData = require(script.Parent.PlayerData)
local CoinService = require(script.Parent.CoinService)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Remotes = require(game:GetService("ReplicatedStorage").Shared.Remotes)

PlayerData.startAutosave()

Players.PlayerAdded:Connect(function(player)
	local data = PlayerData.load(player)
	if not data then
		return
	end
	Remotes.getScoreChanged():FireClient(player, data.coins, Config.CoinsToWin)
end)

Remotes.getRequestRestart().OnServerEvent:Connect(function(player)
	local data = PlayerData.get(player)
	if not data then
		return
	end
	data.coins = 0
	PlayerData.markDirty(player)
	Remotes.getScoreChanged():FireClient(player, data.coins, Config.CoinsToWin)
end)

CoinService.start()
