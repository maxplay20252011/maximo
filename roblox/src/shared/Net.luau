--!strict
-- Los tres remotos del juego. El cliente solo manda (accion, id): nunca montos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NAMES = { "Action", "State", "Feedback" }

-- Acciones que acepta el servidor y que clase de id necesita cada una.
local ACTIONS: { [string]: string } = {
	ready = "none",
	home = "none",
	travel = "district",
	open = "business",
	upgrade = "business",
	upgrade10 = "business",
	upgradeMax = "business",
	extra = "business",
	hire = "business",
}

export type Remotes = { Action: RemoteEvent, State: RemoteEvent, Feedback: RemoteEvent }

local Net = {}

function Net.validate(action: any, id: any, exists: { [string]: (string) -> boolean }): boolean
	if type(action) ~= "string" then
		return false
	end
	local kind = ACTIONS[action]
	if kind == nil then
		return false
	end
	if kind == "none" then
		return true
	end
	return type(id) == "string" and exists[kind](id)
end

function Net.create(): Remotes
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	local remotes = {}
	for _, name in NAMES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		remotes[name] = remote
	end
	folder.Parent = ReplicatedStorage
	return remotes :: any
end

function Net.wait(): Remotes
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	local remotes = {}
	for _, name in NAMES do
		remotes[name] = folder:WaitForChild(name)
	end
	return remotes :: any
end

return Net
