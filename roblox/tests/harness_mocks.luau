-- Servicios de Roblox simulados: lo justo para arrancar el servidor y un cliente.
local roblox = require("@lune/roblox")
local task = require("@lune/task")
local Harness = require("./harness")

local Instance = roblox.Instance
local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame

local Signal = {}
Signal.__index = Signal
function Signal.new()
	return setmetatable({ handlers = {} }, Signal)
end
function Signal:Connect(handler)
	table.insert(self.handlers, handler)
end
function Signal:Fire(...)
	for _, handler in self.handlers do
		-- como en Roblox: cada conexion corre en su propio hilo
		local thread = coroutine.create(handler)
		local ok, err = coroutine.resume(thread, ...)
		if not ok then
			error(debug.traceback(thread, tostring(err)), 0)
		end
	end
end

-- Estado compartido por las propiedades simuladas (se registran una sola vez).
local signals: { [string]: any } = {}
local network: any = {}
local emitted = { count = 0, sounds = {} }

local function signalFor(instance, name)
	local key = instance:GetDebugId() .. name
	signals[key] = signals[key] or Signal.new()
	return signals[key]
end

for class, names in
	{
		ProximityPrompt = { "Triggered" },
		RemoteEvent = { "OnServerEvent", "OnClientEvent" },
		TextButton = { "Activated" },
	}
do
	for _, name in names do
		roblox.implementProperty(class, name, function(instance)
			return signalFor(instance, name)
		end)
	end
end

roblox.implementMethod("RemoteEvent", "FireClient", function(remote, player, ...)
	network.toClient(remote, player, ...)
end)
roblox.implementMethod("RemoteEvent", "FireServer", function(remote, ...)
	network.toServer(remote, ...)
end)
roblox.implementMethod("Model", "PivotTo", function(model, cframe)
	model:FindFirstChild("HumanoidRootPart").CFrame = cframe
end)
roblox.implementMethod("Workspace", "GetServerTimeNow", function()
	return network.now()
end)
roblox.implementMethod("ParticleEmitter", "Emit", function(_, amount)
	emitted.count += amount
end)
roblox.implementMethod("Sound", "Play", function(sound)
	table.insert(emitted.sounds, sound.SoundId)
end)

local Mocks = {}

function Mocks.new(options: { studio: boolean?, storeFails: boolean? }?)
	options = options or {}
	local now = 1000
	local sleepers = {}
	local nextGuid = 0

	local function schedule(seconds, thread, ...)
		table.insert(sleepers, { at = now + seconds, thread = thread, args = { ... } })
	end

	local function resume(thread, ...)
		local ok, err = coroutine.resume(thread, ...)
		if not ok then
			error(debug.traceback(thread, tostring(err)), 0)
		end
	end

	local fakeTask = {
		wait = function(seconds)
			local waited = seconds or 0.03
			schedule(waited, coroutine.running())
			coroutine.yield()
			return waited
		end,
		spawn = function(callback, ...)
			local thread = coroutine.create(callback)
			resume(thread, ...)
			return thread
		end,
		defer = function(callback, ...)
			schedule(0, coroutine.create(callback), ...)
		end,
		delay = function(seconds, callback, ...)
			schedule(seconds, coroutine.create(callback), ...)
		end,
	}

	local store = { data = {}, fails = options.storeFails == true, yields = 0 }
	function store:UpdateAsync(key, transform)
		if self.fails then
			error("DataStore caido")
		end
		if self.yields > 0 then
			fakeTask.wait(self.yields)
		end
		local new = transform(self.data[key])
		if new ~= nil then
			self.data[key] = new
		end
		return new
	end
	function store:GetAsync(key)
		if self.fails then
			error("DataStore caido")
		end
		return self.data[key]
	end

	local players = { PlayerAdded = Signal.new(), PlayerRemoving = Signal.new(), list = {}, LocalPlayer = nil }
	function players:GetPlayers()
		return table.clone(self.list)
	end

	local closers = {}
	local heartbeat = Signal.new()
	local services = {
		Players = players,
		DataStoreService = {
			GetDataStore = function()
				return store
			end,
		},
		RunService = {
			IsStudio = function()
				return options.studio == true
			end,
			Heartbeat = heartbeat,
		},
		HttpService = {
			GenerateGUID = function()
				nextGuid += 1
				return "guid-" .. nextGuid
			end,
		},
		TweenService = {
			Create = function(_, instance, _, goal)
				return {
					Play = function()
						for key, value in goal do
							instance[key] = value
						end
					end,
				}
			end,
		},
	}

	local environment = {
		task = fakeTask,
		warn = function() end,
		Instance = Instance,
		Vector3 = Vector3,
		Vector2 = roblox.Vector2,
		CFrame = CFrame,
		Color3 = roblox.Color3,
		ColorSequence = roblox.ColorSequence,
		NumberRange = roblox.NumberRange,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Enum = roblox.Enum,
		TweenInfo = {
			new = function(...)
				return { ... }
			end,
		},
	}

	local proxy = {
		JobId = "",
		GetService = function(_, name)
			return services[name] or environment.dataModel:GetService(name)
		end,
		BindToClose = function(_, callback)
			table.insert(closers, callback)
		end,
	}
	environment.game = proxy

	local world = Harness.new(environment)
	environment.dataModel = world.game

	local mocks = {
		world = world,
		store = store,
		players = players,
		emitted = emitted,
		feedback = {},
		states = {},
		workspace = world.game:GetService("Workspace"),
		replicated = world.game:GetService("ReplicatedStorage"),
	}

	network.now = function()
		return now
	end
	network.toClient = function(remote, player, ...)
		local args = { ... }
		if remote.Name == "State" then
			mocks.states[player] = args[1]
		else
			mocks.feedback[player] = mocks.feedback[player] or {}
			table.insert(mocks.feedback[player], { id = args[1], result = args[2] })
		end
		if player == players.LocalPlayer then
			signalFor(remote, "OnClientEvent"):Fire(...)
		end
	end
	network.toServer = function(remote, ...)
		signalFor(remote, "OnServerEvent"):Fire(players.LocalPlayer, ...)
	end

	-- Avanza el reloj y despierta a los que esperaban.
	function mocks.advance(seconds: number)
		local target = now + seconds
		while true do
			local best
			for index, sleeper in sleepers do
				if sleeper.at <= target and (not best or sleeper.at < sleepers[best].at) then
					best = index
				end
			end
			if not best then
				break
			end
			local sleeper = table.remove(sleepers, best)
			now = math.max(now, sleeper.at)
			resume(sleeper.thread, table.unpack(sleeper.args))
		end
		now = target
	end

	function mocks.player(userId: number)
		local player = {
			UserId = userId,
			DisplayName = "Jugador" .. userId,
			Parent = players,
			CharacterAdded = Signal.new(),
			kicked = nil,
		}
		local character = Instance.new("Model")
		local root = Instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.CFrame = CFrame.new(0, 100, 0)
		root.Parent = character
		player.Character = character
		local playerGui = Instance.new("Folder")
		playerGui.Name = "PlayerGui"
		function player:WaitForChild()
			return playerGui
		end
		function player:Kick(message)
			self.kicked = message
			self:leave()
		end
		function player:leave()
			if self.Parent == nil then
				return
			end
			self.Parent = nil
			local index = table.find(players.list, self)
			if index then
				table.remove(players.list, index)
			end
			players.PlayerRemoving:Fire(self)
		end
		function player:join()
			self.Parent = players
			table.insert(players.list, self)
			players.PlayerAdded:Fire(self)
		end
		function player:RequestStreamAroundAsync() end
		function player:GetNetworkPing()
			return 0
		end
		player.root = root
		player.gui = playerGui
		return player
	end

	function mocks.startServer()
		world.run(world.server:FindFirstChild("Main"))
	end
	function mocks.startClient(player)
		players.LocalPlayer = player
		world.run(world.client:FindFirstChild("Main"))
	end
	function mocks.close()
		for _, callback in closers do
			fakeTask.spawn(callback)
		end
		mocks.advance(1)
	end
	function mocks.frame()
		heartbeat:Fire(0.6)
	end

	return mocks
end

return Mocks
