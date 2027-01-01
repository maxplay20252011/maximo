--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

local Controllers = script.Parent:WaitForChild("Controllers")
local UIController = require(Controllers:WaitForChild("UIController"))
local WorldController = require(Controllers:WaitForChild("WorldController"))

local player = Players.LocalPlayer
local remotes = Net.wait()

local ui = UIController.new(player:WaitForChild("PlayerGui"), function(action, id)
	remotes.Action:FireServer(action, id)
end)
local world = WorldController.new(player)

remotes.State.OnClientEvent:Connect(function(state)
	ui:update(state)
	world:update(state)
end)
remotes.Feedback.OnClientEvent:Connect(function(id, result)
	ui:feedback(id, result)
	world:feedback(id, result)
end)

RunService.Heartbeat:Connect(function()
	world:step()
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
