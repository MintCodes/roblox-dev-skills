--!strict
-- Phone-safe HUD. Scale only, no Offset. One screen, three labels, one button.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Hud"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.Parent = playerGui

local function label(name: string, anchor: Vector2, position: UDim2, size: UDim2, text: string): TextLabel
	local instance = Instance.new("TextLabel")
	instance.Name = name
	instance.AnchorPoint = anchor
	instance.Position = position
	instance.Size = size
	instance.BackgroundTransparency = 1
	instance.Font = Enum.Font.GothamBold
	instance.TextColor3 = Color3.fromRGB(245, 245, 245)
	instance.TextStrokeTransparency = 0.6
	instance.TextScaled = true
	instance.Text = text
	instance.Parent = screenGui

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MaxTextSize = 48
	constraint.MinTextSize = 10
	constraint.Parent = instance

	return instance
end

local scoreLabel = label("Score", Vector2.new(0, 0), UDim2.fromScale(0.03, 0.04), UDim2.fromScale(0.3, 0.08), "0 / " .. Config.CoinsToWin)
local winsLabel = label("Wins", Vector2.new(1, 0), UDim2.fromScale(0.97, 0.04), UDim2.fromScale(0.25, 0.06), "Wins 0")

local winPanel = Instance.new("Frame")
winPanel.Name = "WinPanel"
winPanel.AnchorPoint = Vector2.new(0.5, 0.5)
winPanel.Position = UDim2.fromScale(0.5, 0.5)
winPanel.Size = UDim2.fromScale(0.6, 0.25)
winPanel.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
winPanel.BackgroundTransparency = 0.1
winPanel.Visible = false
winPanel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.08, 0)
corner.Parent = winPanel

local winTitle = Instance.new("TextLabel")
winTitle.Size = UDim2.fromScale(0.9, 0.4)
winTitle.Position = UDim2.fromScale(0.05, 0.08)
winTitle.BackgroundTransparency = 1
winTitle.Font = Enum.Font.GothamBold
winTitle.TextColor3 = Color3.fromRGB(255, 196, 64)
winTitle.TextScaled = true
winTitle.Text = "Run complete"
winTitle.Parent = winPanel

local restart = Instance.new("TextButton")
restart.AnchorPoint = Vector2.new(0.5, 0)
restart.Position = UDim2.fromScale(0.5, 0.55)
restart.Size = UDim2.fromScale(0.5, 0.3)
restart.BackgroundColor3 = Color3.fromRGB(255, 196, 64)
restart.TextColor3 = Color3.fromRGB(14, 16, 22)
restart.Font = Enum.Font.GothamBold
restart.TextScaled = true
restart.Text = "Play again"
restart.Parent = winPanel

restart.Activated:Connect(function()
	winPanel.Visible = false
	Remotes.getRequestRestart():FireServer()
end)

Remotes.getScoreChanged().OnClientEvent:Connect(function(coins: number, goal: number)
	scoreLabel.Text = tostring(coins) .. " / " .. tostring(goal)
end)

Remotes.getRunWon().OnClientEvent:Connect(function(wins: number)
	winsLabel.Text = "Wins " .. tostring(wins)
	winPanel.Visible = true
end)
