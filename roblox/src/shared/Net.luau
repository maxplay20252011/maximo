--!strict
-- Los tres remotos del juego. El cliente solo manda (accion, id): nunca montos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NAMES = { "Action", "State", "Feedback" }

-- Acciones que acepta el servidor. true = necesita el id de un negocio.
local ACTIONS: { [string]: boolean } = {
	ready = false,
	home = false,
	open = true,
	upgrade = true,
	upgrade10 = true,
	upgradeMax = true,
	extra = true,
	hire = true,
}

export type Remotes = { Action: RemoteEvent, State: RemoteEvent, Feedback: RemoteEvent }

local Net = {}

function Net.validate(action: any, id: any, isBusiness: (string) -> boolean): boolean
	if type(action) ~= "string" or ACTIONS[action] == nil then
		return false
	end
	if ACTIONS[action] then
		return type(id) == "string" and isBusiness(id)
	end
	return true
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
