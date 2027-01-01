-- Arma el arbol del juego con instancias de Lune y carga los scripts reales.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Instance = roblox.Instance

local Harness = {}

-- En las pruebas el arbol ya esta armado: esperar es lo mismo que buscar.
roblox.implementMethod("Instance", "WaitForChild", function(instance, name)
	return instance:FindFirstChild(name)
end)

local function mount(parent, directory: string, sources)
	for _, entry in fs.readDir(directory) do
		local path = directory .. "/" .. entry
		if fs.isDir(path) then
			local folder = Instance.new("Folder")
			folder.Name = entry
			folder.Parent = parent
			mount(folder, path, sources)
		else
			local name, class = string.match(entry, "^(.+)%.server%.luau$"), "Script"
			if not name then
				name, class = string.match(entry, "^(.+)%.client%.luau$"), "LocalScript"
			end
			if not name then
				name, class = string.match(entry, "^(.+)%.luau$"), "ModuleScript"
			end
			local script = Instance.new(class)
			script.Name = name
			script.Parent = parent
			sources[script:GetFullName()] = path
		end
	end
end

-- env: globales extra que ven los scripts (game, task, etc.)
function Harness.new(env: { [string]: any }?)
	local game = Instance.new("DataModel")
	local sources = {}

	local function folder(parent, name)
		local f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
		return f
	end

	local replicated = game:GetService("ReplicatedStorage")
	local serverScripts = game:GetService("ServerScriptService")
	local playerScripts = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
	if not playerScripts then
		playerScripts = Instance.new("StarterPlayerScripts")
		playerScripts.Parent = game:GetService("StarterPlayer")
	end

	local shared = folder(replicated, "Shared")
	local server = folder(serverScripts, "Server")
	local client = folder(playerScripts, "Client")
	mount(shared, "src/shared", sources)
	mount(server, "src/server", sources)
	mount(client, "src/client", sources)

	local world = { game = game, shared = shared, server = server, client = client }
	local cache = {}
	local environment = env or {}

	local function run(script)
		local key = script:GetFullName()
		local path = assert(sources[key], "sin fuente: " .. key)
		local globals = table.clone(environment)
		globals.script = script
		globals.require = world.require
		globals.game = environment.game or game
		local chunk = luau.load(fs.readFile(path), { debugName = path, environment = globals })
		return chunk()
	end

	function world.require(script)
		local key = script:GetFullName()
		if cache[key] == nil then
			cache[key] = { run(script) }
		end
		return cache[key][1]
	end

	world.run = run

	-- "shared/Economy" -> modulo
	function world.load(path: string)
		local root, rest = string.match(path, "^(%a+)/(.+)$")
		local node = world[root]
		for _, part in string.split(rest, "/") do
			node = assert(node:FindFirstChild(part), "no existe " .. path)
		end
		return world.require(node)
	end

	return world
end

return Harness
