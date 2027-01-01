--!strict
-- Reglas del juego, sin APIs de Roblox. Solo el servidor las ejecuta sobre datos reales.
local Balance = require(script.Parent.Config.Balance)
local Catalog = require(script.Parent.Catalog)
local Economy = require(script.Parent.Economy)

-- Un corte (lag, servidor colgado) nunca paga mas que estos segundos de golpe.
local MAX_TICK = 5

export type Profile = {
	version: number,
	cash: number,
	lastSeen: number,
	businesses: { [string]: { level: number, staff: boolean, extra: boolean? } },
}
export type Result = { kind: string, amount: number, taps: number? }

local Rules = {}

function Rules.newProfile(): Profile
	return {
		version = 1,
		cash = 0,
		lastSeen = 0,
		businesses = { lemonade = { level = 0, staff = false } },
	}
end

-- Estado de la sesion que no se guarda (stock, horno, toques).
function Rules.newRuntime(): any
	return { lastTick = nil, businesses = {} }
end

local function stateOf(runtime: any, def: any): any
	local state = runtime.businesses[def.id]
	if not state then
		state = { stock = def.stock, taps = 0 }
		runtime.businesses[def.id] = state
	end
	return state
end

function Rules.open(profile: Profile, runtime: any, id: string, now: number): (boolean, string?)
	local def = Catalog.byId[id]
	if not def then
		return false, "unknown"
	end
	if profile.businesses[id] then
		return false, "already"
	end
	local previous = Catalog.list[def.order - 1]
	if previous and not profile.businesses[previous.id] then
		return false, "locked"
	end
	local cost = Economy.cost(def.order)
	if profile.cash < cost then
		return false, "money"
	end
	profile.cash -= cost
	profile.businesses[id] = { level = 0, staff = false }
	local state = stateOf(runtime, def)
	if def.customerEvery then
		state.nextCustomerAt = now + def.customerEvery
	end
	return true, nil
end

-- quantity: 1, 10 (todo o nada) o "max" (lo que alcance).
function Rules.upgrade(profile: Profile, id: string, quantity: (number | string)?): (boolean, string?)
	local def = Catalog.byId[id]
	if not def then
		return false, "unknown"
	end
	local business = profile.businesses[id]
	if not business then
		return false, "closed"
	end
	if business.level >= Balance.maxLevel then
		return false, "max"
	end
	local count, cost = Economy.upgradePlan(def.order, business.level, quantity or 1, profile.cash)
	if count == 0 or profile.cash < cost then
		return false, "money"
	end
	profile.cash -= cost
	business.level += count
	return true, nil
end

-- Compra unica propia de algunos negocios (el cartel de la limonada).
function Rules.buyExtra(profile: Profile, id: string): (boolean, string?)
	local def = Catalog.byId[id]
	if not def or not def.extra then
		return false, "unknown"
	end
	local business = profile.businesses[id]
	if not business then
		return false, "closed"
	end
	if business.extra then
		return false, "already"
	end
	if profile.cash < def.extra.cost then
		return false, "money"
	end
	profile.cash -= def.extra.cost
	business.extra = true
	return true, nil
end

function Rules.hire(profile: Profile, id: string): (boolean, string?)
	local def = Catalog.byId[id]
	if not def then
		return false, "unknown"
	end
	local business = profile.businesses[id]
	if not business then
		return false, "closed"
	end
	if business.staff then
		return false, "already"
	end
	if profile.cash < def.hireCost then
		return false, "money"
	end
	profile.cash -= def.hireCost
	business.staff = true
	return true, nil
end

-- Ingreso base del negocio, con nivel y compra unica.
function Rules.income(def: any, business: any): number
	local income = Economy.income(def.order, business.level)
	if business.extra and def.extra then
		income *= def.extra.multiplier
	end
	return income
end

-- El empleado trabaja a un porcentaje de la mejor calidad posible del negocio.
function Rules.staffRate(def: any, business: any): number
	return Rules.income(def, business) * Balance.staffEfficiency * (def.perfectBonus or 1)
end

-- Lo que gana por segundo sin tocar nada (solo negocios con empleado).
function Rules.perSecond(profile: Profile): number
	local total = 0
	for _, def in Catalog.list do
		local business = profile.businesses[def.id]
		if business and business.staff then
			total += Rules.staffRate(def, business)
		end
	end
	return total
end

local function result(kind: string, amount: number?): Result
	return { kind = kind, amount = amount or 0 }
end

-- El jugador acciono un puesto.
function Rules.interact(profile: Profile, runtime: any, id: string, now: number): Result
	local def = Catalog.byId[id]
	local business = def and profile.businesses[id]
	if not def or not business then
		return result("invalid")
	end
	local state = stateOf(runtime, def)
	local income = Rules.income(def, business)
	local share = if business.staff then Balance.tipFactor else 1
	local payKind = if business.staff then "tip" else nil

	local function pay(kind: string, amount: number): Result
		profile.cash += amount
		return result(payKind or kind, amount)
	end

	if def.mechanic == "taps" then
		if (state.readyAt and now < state.readyAt) or (state.lastTapAt and now - state.lastTapAt < Balance.tapInterval - 1e-6) then
			return result("wait")
		end
		state.lastTapAt = now
		state.taps += 1
		if state.taps < (def.taps :: number) then
			local progress = result("progress")
			progress.taps = state.taps
			return progress
		end
		state.taps = 0
		local cooldown = if business.extra and def.extra then def.extra.cooldown else def.cooldown :: number
		state.readyAt = now + cooldown
		return pay("sale", income * def.actionSeconds * share)
	elseif def.mechanic == "stock" then
		local limit = if business.staff then def.tipStock :: number else (def.stock :: number) - 1
		if state.stock > limit then
			return result("wait")
		end
		state.stock = def.stock
		if business.staff then
			return pay("tip", income * def.actionSeconds * share)
		end
		return result("restock")
	else
		if not state.bakeStartedAt then
			state.bakeStartedAt = now
			return result("bake_start")
		end
		local elapsed = now - state.bakeStartedAt
		if elapsed < (def.readyAt :: number) then
			return result("early")
		end
		state.bakeStartedAt = nil
		if elapsed > (def.burnsAfter :: number) then
			return result("burnt")
		end
		local perfect = elapsed <= (def.perfectUntil :: number)
		local quality = if perfect then def.perfectBonus :: number else 1
		return pay(if perfect then "perfect" else "ok", income * def.actionSeconds * quality * share)
	end
end

-- Avanza la economia hasta `now` y devuelve lo ganado.
function Rules.tick(profile: Profile, runtime: any, now: number): number
	local dt = if runtime.lastTick then math.clamp(now - runtime.lastTick, 0, MAX_TICK) else 0
	runtime.lastTick = now

	local earned = 0
	for _, def in Catalog.list do
		local business = profile.businesses[def.id]
		if not business then
			continue
		end
		local income = Rules.income(def, business)
		if business.staff then
			earned += Rules.staffRate(def, business) * dt
		end
		if def.mechanic == "stock" then
			local every = def.customerEvery :: number
			local state = stateOf(runtime, def)
			if not state.nextCustomerAt or now - state.nextCustomerAt > MAX_TICK then
				state.nextCustomerAt = if state.nextCustomerAt then now else now + every
			end
			while now >= state.nextCustomerAt do
				state.nextCustomerAt += every
				if state.stock == 0 and business.staff then
					state.stock = def.stock -- el empleado repone
				end
				if state.stock > 0 then
					state.stock -= 1
					if not business.staff then
						earned += income * every
					end
				end
			end
		end
	end

	profile.cash += earned
	return earned
end

return Rules
