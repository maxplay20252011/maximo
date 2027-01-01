--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

local Controllers = script.Parent:WaitForChild("Controllers")
local UIController = require(Controllers:WaitForChild("UIController"))
local WorldController = require(Controllers:WaitForChild("WorldController"))
local LifeController = require(Controllers:WaitForChild("LifeController"))

local player = Players.LocalPlayer
local remotes = Net.wait()

-- Correr es local: cada cliente manda en la velocidad de su propio personaje.
local WALK, RUN = 16, 34
local speed = WALK
local function applySpeed()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = speed
	end
end
player.CharacterAdded:Connect(function(character)
	character:WaitForChild("Humanoid", 5)
	applySpeed()
end)

local ui = UIController.new(player:WaitForChild("PlayerGui"), function(action, id)
	remotes.Action:FireServer(action, id)
end, function(running)
	speed = if running then RUN else WALK
	applySpeed()
end)
local world = WorldController.new(player)
local life = LifeController.new(player)

remotes.State.OnClientEvent:Connect(function(state)
	ui:update(state)
	world:update(state)
end)
remotes.Feedback.OnClientEvent:Connect(function(id, result)
	ui:feedback(id, result)
	world:feedback(id, result)
end)

RunService.Heartbeat:Connect(function(delta)
	world:step()
	life:step(delta)
end)

local sincePrompts = 0
RunService.Heartbeat:Connect(function(delta)
	sincePrompts += delta
	if sincePrompts >= 0.5 then
		sincePrompts = 0
		world:refreshPrompts()
	end
end)

remotes.Action:FireServer("ready", "")
