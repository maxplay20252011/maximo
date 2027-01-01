--!strict
-- Unico lugar que conecta eventos de Roblox con las reglas. El servidor decide todo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local Rules = require(Shared.Rules)
local RateLimiter = require(Shared.RateLimiter)
local Net = require(Shared.Net)
local Districts = require(Shared.Config.Districts)

local MAX_DISTANCE = 16
local AUTOSAVE_EVERY = 60

local KICK_MESSAGES = {
	locked = "Tu progreso todavía está abierto en otro servidor. Esperá unos minutos y volvé a entrar.",
	error = "No pudimos leer tu progreso. No se perdió nada: volvé a entrar en un rato.",
	newer = "Este servidor es viejo. Volvé a entrar para ir a uno actualizado.",
	stolen = "Tu progreso se abrió en otro servidor. Volvé a entrar.",
	full = "Este servidor no tiene parcelas libres.",
}

local GameService = {}
GameService.__index = GameService

export type Deps = { data: any, plots: any?, remotes: any, clock: () -> number }

function GameService.new(deps: Deps)
	return setmetatable({
		data = deps.data,
		plots = deps.plots,
		remotes = deps.remotes,
		clock = deps.clock,
		sessions = {} :: { [Player]: any },
		busy = {} :: { [number]: boolean }, -- userId cargando o guardando
		rejected = {} :: { [Player]: number }, -- pedidos invalidos (posibles trampas)
		actionLimit = RateLimiter.new(8, 12, deps.clock),
		promptLimit = RateLimiter.new(8, 8, deps.clock),
	}, GameService)
end

local function sendState(self: any, player: Player)
	local session = self.sessions[player]
	if session then
		self.remotes.State:FireClient(player, {
			cash = session.profile.cash,
			perSecond = Rules.perSecond(session.profile),
			businesses = session.profile.businesses,
			runtime = session.runtime.businesses,
		})
	end
end

local function teleport(self: any, player: Player, character: Model)
	local session = self.sessions[player]
	if not session then
		return
	end
	local target = self.plots:spawnCFrame(session.plot)
	pcall(function()
		player:RequestStreamAroundAsync(target.Position)
	end)
	character:PivotTo(target)
end

function GameService.join(self: any, player: Player)
	local userId = player.UserId
	while self.busy[userId] do
		task.wait(0.1)
	end
	if player.Parent == nil or self.sessions[player] then
		return
	end

	local plot = self.plots:claim(player)
	if not plot then
		player:Kick(KICK_MESSAGES.full)
		return
	end

	self.busy[userId] = true
	local profile, session = self.data:load(userId)
	if profile and player.Parent == nil then
		-- se fue mientras cargaba: soltar el lock sin tocar los datos
		self.data:save(userId, session, profile, true)
		profile = nil
	end
	self.busy[userId] = nil

	if not profile then
		self.plots:release(plot)
		if player.Parent ~= nil then
			player:Kick(KICK_MESSAGES[session] or KICK_MESSAGES.error)
		end
		return
	end

	local now = self.clock()
	self.sessions[player] = {
		profile = profile,
		runtime = Rules.newRuntime(),
		sessionId = session,
		plot = plot,
		savedAt = now,
	}
	self.plots:render(plot, profile)

	player.CharacterAdded:Connect(function(character: Model)
		-- esperar a que Roblox termine de ubicarlo para no pisar el teletransporte
		character:WaitForChild("HumanoidRootPart", 5)
		task.wait()
		teleport(self, player, character)
	end)
	if player.Character then
		teleport(self, player, player.Character)
	end
	sendState(self, player)
end

function GameService.leave(self: any, player: Player)
	local session = self.sessions[player]
	self.actionLimit:forget(player)
	self.promptLimit:forget(player)
	self.rejected[player] = nil
	if not session then
		return
	end
	self.sessions[player] = nil
	self.plots:release(session.plot)

	local userId = player.UserId
	self.busy[userId] = true
	session.profile.lastSeen = self.clock()
	if not self.data:save(userId, session.sessionId, session.profile, true) then
		warn(`No se pudo guardar al salir: {userId}`)
	end
	self.busy[userId] = nil
end

local EXISTS = {
	business = function(id: string): boolean
		return Catalog.byId[id] ~= nil
	end,
	district = function(id: string): boolean
		return Districts.byId[id] ~= nil
	end,
}

-- Viaje rapido: la ciudad grande no puede ser un castigo.
local function travel(player: Player, id: string)
	local character = player.Character
	if not character then
		return
	end
	local spot = Districts.byId[id].spawn
	local target = CFrame.new(spot[1], 5, spot[2])
	pcall(function()
		player:RequestStreamAroundAsync(target.Position)
	end)
	character:PivotTo(target)
end

-- Pedidos de la interfaz: abrir, mejorar, contratar, volver.
function GameService.action(self: any, player: Player, action: any, id: any)
	if not self.actionLimit:allow(player) then
		return
	end
	if not Net.validate(action, id, EXISTS) then
		local count = (self.rejected[player] or 0) + 1
		self.rejected[player] = count
		if count == 20 then
			warn(`Muchos pedidos invalidos de {player.UserId}`)
		end
		return
	end
	if action == "ready" then
		sendState(self, player)
		return
	end
	local session = self.sessions[player]
	if not session then
		return
	end
	if action == "home" then
		if player.Character then
			teleport(self, player, player.Character)
		end
		return
	end

	if action == "travel" then
		travel(player, id)
		return
	end

	local ok, reason
	local kind = action
	if action == "open" then
		ok, reason = Rules.open(session.profile, session.runtime, id, self.clock())
	elseif action == "hire" then
		ok, reason = Rules.hire(session.profile, id)
	elseif action == "extra" then
		ok, reason = Rules.buyExtra(session.profile, id)
	else
		local quantity: (number | string) = if action == "upgradeMax" then "max" elseif action == "upgrade10" then 10 else 1
		ok, reason = Rules.upgrade(session.profile, id, quantity)
		kind = "upgrade"
	end

	-- primero construir, despues avisar: el cliente anima lo que ya existe
	if ok then
		self.plots:render(session.plot, session.profile)
	end
	self.remotes.Feedback:FireClient(player, id, { kind = if ok then kind else reason, amount = 0 })
	if ok then
		sendState(self, player)
	end
end

-- Alguien toco el ProximityPrompt de un puesto.
function GameService.trigger(self: any, plot: number, id: string, player: Player)
	local session = self.sessions[player]
	if not session or session.plot ~= plot or not self.promptLimit:allow(player) then
		return
	end
	local counter = self.plots:counter(plot, id)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not counter or not root or (root.CFrame.Position - counter.CFrame.Position).Magnitude > MAX_DISTANCE then
		return
	end
	local result = Rules.interact(session.profile, session.runtime, id, self.clock())
	self.remotes.Feedback:FireClient(player, id, result)
	sendState(self, player)
end

-- Bucle unico de economia (una vez por segundo).
function GameService.step(self: any)
	local now = self.clock()
	for player, session in self.sessions do
		Rules.tick(session.profile, session.runtime, now)
		sendState(self, player)
		if now - session.savedAt >= AUTOSAVE_EVERY then
			session.savedAt = now
			task.spawn(function()
				local ok, reason = self.data:save(player.UserId, session.sessionId, session.profile, false)
				if not ok and reason == "stolen" and self.sessions[player] == session then
					-- no guardar encima: otro servidor es el duenio
					self.sessions[player] = nil
					self.plots:release(session.plot)
					player:Kick(KICK_MESSAGES.stolen)
				end
			end)
		end
	end
end

-- Para BindToClose: guarda a todos y espera a que terminen.
function GameService.shutdown(self: any)
	for player in table.clone(self.sessions) do
		task.spawn(GameService.leave, self, player)
	end
	local waited = 0
	while next(self.busy) ~= nil and waited < 25 do
		waited += task.wait(0.1)
	end
end

function GameService.start(self: any)
	Players.PlayerAdded:Connect(function(player)
		self:join(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		self:leave(player)
	end)
	self.remotes.Action.OnServerEvent:Connect(function(player, action, id)
		self:action(player, action, id)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(GameService.join, self, player)
	end
	game:BindToClose(function()
		self:shutdown()
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			self:step()
		end
	end)
end

return GameService
