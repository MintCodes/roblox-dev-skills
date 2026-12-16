--!strict
-- One burst and one sound on pickup. Replace the asset ids with your own.
-- Never ship a placeholder id: it is either silent or someone else's asset.

local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local SPARK = "rbxassetid://<your_id>"
local SOUND = "rbxassetid://<your_id>"

local function burst(position: Vector3)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = CFrame.new(position)
	anchor.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = SPARK
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.25, 0.4)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.LightEmission = 1
	emitter.Parent = anchor
	emitter:Emit(8)

	local sound = Instance.new("Sound")
	sound.SoundId = SOUND
	sound.Volume = 0.4
	sound.PlaybackSpeed = 0.95 + math.random() * 0.1
	sound.Parent = anchor
	sound:Play()

	Debris:AddItem(anchor, 1.2)
end

-- Listen for coins being claimed. In this starter the client sees a coin
-- disappear in the workspace, so it uses that as the cue. In a bigger game
-- fire a remote with the position instead of polling.
local coinFolder = Workspace:WaitForChild("Coins", 10)
if coinFolder then
	coinFolder.ChildRemoved:Connect(function(child)
		if child:IsA("BasePart") then
			burst(child.Position)
		end
	end)
end
