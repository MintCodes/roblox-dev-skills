--!strict
-- Every tunable number lives here. If a number affects how the game feels,
-- it belongs in this file, not buried in a service.

local Config = {
	-- The loop
	CoinsToWin = 20,
	CoinRespawnSeconds = 3,
	MaxCoinsInWorld = 5,

	-- Feel
	PickupRadius = 8, -- studs, server-side sanity check
	PickupCooldown = 0.15, -- seconds per player, stops touch spam

	-- Saving
	SaveIntervalSeconds = 60,
	DataStoreName = "CoinRush_v1",
	SchemaVersion = 1,

	-- Coins spawn around this point. Set CoinSpawn in Workspace.
	CoinSpawnName = "CoinSpawn",
	CoinSize = Vector3.new(2, 2, 2),
	CoinColor = Color3.fromRGB(255, 196, 64),
}

return Config
