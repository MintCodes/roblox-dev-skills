--!strict
-- Creates or fetches the remotes once, so nobody typos a name.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local function get(className: string, name: string): Instance
	local existing = ReplicatedStorage:FindFirstChild(name)
	if existing then
		return existing
	end
	local remote = Instance.new(className)
	remote.Name = name
	remote.Parent = ReplicatedStorage
	return remote
end

function Remotes.getScoreChanged(): RemoteEvent
	return get("RemoteEvent", "ScoreChanged") :: RemoteEvent
end

function Remotes.getRunWon(): RemoteEvent
	return get("RemoteEvent", "RunWon") :: RemoteEvent
end

function Remotes.getRequestRestart(): RemoteEvent
	return get("RemoteEvent", "RequestRestart") :: RemoteEvent
end

return Remotes
