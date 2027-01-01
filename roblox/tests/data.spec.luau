return function(t, load)
	local DataService = load("server/Services/DataService")

	-- DataStore falso: mismo contrato de UpdateAsync que el de Roblox.
	local function fakeStore()
		local store = { data = {}, writes = 0, fail = 0 }
		function store:UpdateAsync(key: string, transform)
			if self.fail > 0 then
				self.fail -= 1
				error("DataStore caido")
			end
			local new = transform(self.data[key])
			if new ~= nil then
				self.data[key] = new
				self.writes += 1
			end
			return new
		end
		return store
	end

	local function setup(store, serverId: string, clock)
		local n = 0
		return DataService.new({
			store = store,
			serverId = serverId,
			clock = function()
				return clock.now
			end,
			sleep = function(seconds: number)
				clock.now += seconds
			end,
			guid = function()
				n += 1
				return serverId .. "-" .. n
			end,
			lockTimeout = 180,
			retries = 3,
			retryDelay = 5,
		})
	end

	t.test("guardar y volver a entrar conserva el progreso", function()
		local store, clock = fakeStore(), { now = 1000 }
		local service = setup(store, "A", clock)
		local profile, session = service:load(7)
		t.eq(profile.cash, 0)
		profile.cash = 321
		profile.businesses.kiosk = { level = 4, staff = true }
		t.eq(service:save(7, session, profile, true), true)
		local again = service:load(7)
		t.eq(again.cash, 321)
		t.eq(again.businesses.kiosk.level, 4)
		t.eq(again.businesses.kiosk.staff, true)
	end)

	t.test("dos servidores no cargan el mismo perfil", function()
		local store, clock = fakeStore(), { now = 1000 }
		local a, b = setup(store, "A", clock), setup(store, "B", clock)
		local profile = a:load(7)
		t.ok(profile)
		local second, reason = b:load(7)
		t.eq(second, nil)
		t.eq(reason, "locked")
	end)

	t.test("un lock vencido se puede tomar y el servidor viejo ya no escribe", function()
		local store, clock = fakeStore(), { now = 1000 }
		local a, b = setup(store, "A", clock), setup(store, "B", clock)
		local profileA, sessionA = a:load(7)
		clock.now += 200
		local profileB, sessionB = b:load(7)
		t.ok(profileB)
		profileB.cash = 50
		t.eq(b:save(7, sessionB, profileB, false), true)
		profileA.cash = 999
		t.eq(a:save(7, sessionA, profileA, true), false)
		t.eq(store.data["player_7"].data.cash, 50)
	end)

	t.test("el mismo servidor recupera su propio lock colgado", function()
		local store, clock = fakeStore(), { now = 1000 }
		local service = setup(store, "A", clock)
		service:load(7)
		t.ok(service:load(7))
	end)

	t.test("si el DataStore falla no se carga ni se escribe nada", function()
		local store, clock = fakeStore(), { now = 1000 }
		store.data["player_7"] = { data = { version = 1, cash = 500, businesses = {} } }
		store.fail = 99
		local service = setup(store, "A", clock)
		local profile, reason = service:load(7)
		t.eq(profile, nil)
		t.eq(reason, "error")
		t.eq(store.writes, 0)
		t.eq(store.data["player_7"].data.cash, 500)
	end)

	t.test("un fallo pasajero se reintenta", function()
		local store, clock = fakeStore(), { now = 1000 }
		store.fail = 2
		local service = setup(store, "A", clock)
		t.ok(service:load(7))
	end)

	t.test("la espera entre reintentos crece", function()
		local store, clock = fakeStore(), { now = 0 }
		store.fail = 2
		setup(store, "A", clock):load(7)
		t.eq(clock.now, 5 + 10)
	end)

	t.test("datos de una version mas nueva no se tocan", function()
		local store, clock = fakeStore(), { now = 1000 }
		store.data["player_7"] = { data = { version = 99, cash = 5, businesses = {} } }
		local service = setup(store, "A", clock)
		local profile, reason = service:load(7)
		t.eq(profile, nil)
		t.eq(reason, "newer")
		t.eq(store.writes, 0)
	end)

	t.test("datos rotos se corrigen sin borrar negocios desconocidos", function()
		local store, clock = fakeStore(), { now = 1000 }
		store.data["player_7"] = {
			data = {
				version = 1,
				cash = 0 / 0,
				businesses = { kiosk = { level = 999.5, staff = "si" }, futuro = { level = 3, staff = true } },
			},
		}
		local profile = setup(store, "A", clock):load(7)
		t.eq(profile.cash, 0)
		t.eq(profile.businesses.kiosk.level, 50)
		t.eq(profile.businesses.kiosk.staff, false)
		t.eq(profile.businesses.lemonade.level, 0)
		t.eq(profile.businesses.futuro.level, 3)
	end)

	t.test("lo que se guarda es una copia, no la tabla viva", function()
		local store, clock = fakeStore(), { now = 1000 }
		local service = setup(store, "A", clock)
		local profile, session = service:load(7)
		profile.cash = 10
		service:save(7, session, profile, false)
		profile.cash = 20
		profile.businesses.lemonade.level = 9
		t.eq(store.data["player_7"].data.cash, 10)
		t.eq(store.data["player_7"].data.businesses.lemonade.level, 0)
	end)
end
