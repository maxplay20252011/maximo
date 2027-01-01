--!strict
-- Guardado con bloqueo de sesion: un perfil solo puede estar abierto en un lugar.
-- No usa APIs de Roblox directamente; recibe el store (GlobalDataStore) y el reloj.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Config.Balance)
local Rules = require(Shared.Rules)

local VERSION = 1

local DataService = {}
DataService.__index = DataService

export type Options = {
	store: any,
	serverId: string,
	clock: () -> number,
	sleep: (number) -> any,
	guid: () -> string,
	lockTimeout: number?, -- mayor que el intervalo de autoguardado
	retries: number?,
	retryDelay: number?, -- espera inicial; crece en cada intento
}

function DataService.new(options: Options)
	return setmetatable({
		store = options.store,
		serverId = options.serverId,
		clock = options.clock,
		sleep = options.sleep,
		guid = options.guid,
		lockTimeout = options.lockTimeout or 180,
		retries = options.retries or 4,
		retryDelay = options.retryDelay or 2,
	}, DataService)
end

local function keyOf(userId: number): string
	return "player_" .. userId
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, item in value do
		copy[key] = deepCopy(item)
	end
	return copy
end

local function finite(value: any, fallback: number): number
	if type(value) ~= "number" or value ~= value or value == math.huge or value < 0 then
		return fallback
	end
	return value
end

-- Corrige valores imposibles sin borrar nada que este codigo no conozca.
local function sanitize(data: any): any
	local profile = deepCopy(data) or Rules.newProfile()
	profile.version = VERSION
	profile.cash = finite(profile.cash, 0)
	profile.lastSeen = finite(profile.lastSeen, 0)
	if type(profile.businesses) ~= "table" then
		profile.businesses = {}
	end
	for id, business in profile.businesses do
		if type(business) ~= "table" then
			profile.businesses[id] = { level = 0, staff = false }
			continue
		end
		business.level = math.min(Balance.maxLevel, math.floor(finite(business.level, 0)))
		business.staff = business.staff == true
		if business.extra ~= nil then
			business.extra = business.extra == true
		end
	end
	if not profile.businesses.lemonade then
		profile.businesses.lemonade = { level = 0, staff = false }
	end
	return profile
end

-- UpdateAsync con reintentos y espera creciente.
local function update(self: any, userId: number, transform: (any) -> any): boolean
	for attempt = 1, self.retries do
		local ok, err = pcall(function()
			self.store:UpdateAsync(keyOf(userId), transform)
		end)
		if ok then
			return true
		end
		warn(`DataStore (intento {attempt}): {err}`)
		if attempt < self.retries then
			self.sleep(self.retryDelay * 2 ^ (attempt - 1))
		end
	end
	return false
end

-- Devuelve (perfil, sesion) o (nil, "locked" | "newer" | "error").
function DataService.load(self: any, userId: number): (any, string)
	local session = self.guid()
	local profile, reason

	local ok = update(self, userId, function(old: any): any
		profile, reason = nil, nil
		local record = old or {}
		local lock = record.lock
		if lock and lock.server ~= self.serverId and self.clock() - lock.time < self.lockTimeout then
			reason = "locked"
			return nil
		end
		if record.data and (record.data.version or 1) > VERSION then
			reason = "newer"
			return nil
		end
		profile = sanitize(record.data)
		return {
			data = deepCopy(profile),
			lock = { server = self.serverId, session = session, time = self.clock() },
		}
	end)

	if not ok then
		return nil, "error"
	end
	if not profile then
		return nil, reason or "error"
	end
	return profile, session
end

-- release = true libera el lock (el jugador se va). Devuelve (ok, "stolen" | "error").
function DataService.save(self: any, userId: number, session: string, profile: any, release: boolean): (boolean, string?)
	local stolen = false
	local ok = update(self, userId, function(old: any): any
		local lock = old and old.lock
		if not lock or lock.session ~= session then
			stolen = true
			return nil
		end
		stolen = false
		return {
			data = deepCopy(profile),
			lock = if release then nil else { server = self.serverId, session = session, time = self.clock() },
		}
	end)
	if not ok then
		return false, "error"
	end
	if stolen then
		return false, "stolen"
	end
	return true, nil
end

return DataService
