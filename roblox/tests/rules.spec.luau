return function(t, load)
	local Rules = load("shared/Rules")
	local Goals = load("shared/Goals")
	local Economy = load("shared/Economy")

	local function fresh(cash: number?)
		local profile = Rules.newProfile()
		profile.cash = cash or 0
		return profile, Rules.newRuntime()
	end

	local function openAll(profile, runtime)
		profile.cash += 1_000_000
		assert(Rules.open(profile, runtime, "kiosk", 0))
		assert(Rules.open(profile, runtime, "bakery", 0))
		profile.cash = 0
	end

	t.test("empieza con la limonada y sin plata", function()
		local profile = Rules.newProfile()
		t.eq(profile.cash, 0)
		t.ok(profile.businesses.lemonade)
		t.eq(profile.businesses.kiosk, nil)
	end)

	t.test("3 toques venden un vaso de 3 s de ingreso", function()
		local profile, runtime = fresh()
		t.eq(Rules.interact(profile, runtime, "lemonade", 10).kind, "progress")
		t.eq(Rules.interact(profile, runtime, "lemonade", 10.3).kind, "progress")
		local result = Rules.interact(profile, runtime, "lemonade", 10.6)
		t.eq(result.kind, "sale")
		t.eq(result.amount, 6)
		t.eq(profile.cash, 6)
	end)

	t.test("despues de vender hay 1,5 s sin cliente", function()
		local profile, runtime = fresh()
		for i = 1, 3 do
			Rules.interact(profile, runtime, "lemonade", i)
		end
		t.eq(Rules.interact(profile, runtime, "lemonade", 4).kind, "wait")
		t.eq(Rules.interact(profile, runtime, "lemonade", 4.6).kind, "progress")
	end)

	t.test("toques mas rapidos que 0,2 s no cuentan", function()
		local profile, runtime = fresh()
		Rules.interact(profile, runtime, "lemonade", 1)
		t.eq(Rules.interact(profile, runtime, "lemonade", 1.05).kind, "wait")
	end)

	t.test("accionar un negocio cerrado o inventado no hace nada", function()
		local profile, runtime = fresh()
		t.eq(Rules.interact(profile, runtime, "kiosk", 1).kind, "invalid")
		t.eq(Rules.interact(profile, runtime, "casino", 1).kind, "invalid")
		t.eq(profile.cash, 0)
	end)

	t.test("abrir respeta orden y plata", function()
		local profile, runtime = fresh(1000)
		local ok, reason = Rules.open(profile, runtime, "bakery", 0)
		t.eq(ok, false)
		t.eq(reason, "locked")
		t.eq(Rules.open(profile, runtime, "kiosk", 0), true)
		t.eq(profile.cash, 890)
		t.eq(select(2, Rules.open(profile, runtime, "kiosk", 0)), "already")
		profile.cash = 10
		t.eq(select(2, Rules.open(profile, runtime, "bakery", 0)), "money")
		t.eq(profile.cash, 10)
		t.eq(select(2, Rules.open(profile, runtime, "nada", 0)), "unknown")
	end)

	t.test("mejorar cobra y tiene tope en 50", function()
		local profile = fresh(2)
		t.eq(Rules.upgrade(profile, "lemonade"), true)
		t.eq(profile.cash, 0)
		t.eq(profile.businesses.lemonade.level, 1)
		t.eq(select(2, Rules.upgrade(profile, "lemonade")), "money")
		profile.businesses.lemonade.level = 50
		profile.cash = 1e12
		t.eq(select(2, Rules.upgrade(profile, "lemonade")), "max")
		t.eq(select(2, Rules.upgrade(profile, "kiosk")), "closed")
	end)

	t.test("contratar una sola vez", function()
		local profile = fresh(1000)
		t.eq(Rules.hire(profile, "lemonade"), true)
		t.eq(profile.cash, 720)
		t.eq(select(2, Rules.hire(profile, "lemonade")), "already")
		t.eq(profile.cash, 720)
	end)

	t.test("sin empleado la limonada no gana sola; con empleado si", function()
		local profile, runtime = fresh(280)
		Rules.tick(profile, runtime, 0)
		t.eq(Rules.tick(profile, runtime, 1), 0)
		Rules.hire(profile, "lemonade")
		t.ok(math.abs(Rules.tick(profile, runtime, 2) - 1.6) < 1e-9, "empleado = 80%")
		t.ok(math.abs(profile.cash - 1.6) < 1e-9)
		t.ok(math.abs(Rules.perSecond(profile) - 1.6) < 1e-9)
	end)

	t.test("un corte largo no paga de golpe", function()
		local profile, runtime = fresh(280)
		Rules.hire(profile, "lemonade")
		Rules.tick(profile, runtime, 0)
		t.ok(math.abs(Rules.tick(profile, runtime, 3600) - 8) < 1e-9) -- tope 5 s
	end)

	t.test("kiosco: 6 unidades, un cliente cada 2 s, sin stock no cobra", function()
		local profile, runtime = fresh(110)
		Rules.open(profile, runtime, "kiosk", 0)
		local total = 0
		for now = 0, 30 do
			total += Rules.tick(profile, runtime, now)
		end
		t.ok(math.abs(total - 6 * 5.6) < 1e-6, "total " .. total)
		t.eq(runtime.businesses.kiosk.stock, 0)
		t.eq(Rules.interact(profile, runtime, "kiosk", 31).kind, "restock")
		t.eq(runtime.businesses.kiosk.stock, 6)
		t.eq(Rules.interact(profile, runtime, "kiosk", 32).kind, "wait")
	end)

	t.test("kiosco con empleado: repone solo y da propina con poco stock", function()
		local profile, runtime = fresh(610)
		Rules.open(profile, runtime, "kiosk", 0)
		Rules.hire(profile, "kiosk")
		local total = 0
		for now = 0, 40 do
			total += Rules.tick(profile, runtime, now)
		end
		t.ok(math.abs(total - 40 * 2.8 * 0.8) < 1e-6, "total " .. total)
		runtime.businesses.kiosk.stock = 3
		t.eq(Rules.interact(profile, runtime, "kiosk", 41).kind, "wait")
		runtime.businesses.kiosk.stock = 2
		local result = Rules.interact(profile, runtime, "kiosk", 42)
		t.eq(result.kind, "tip")
		t.ok(math.abs(result.amount - 2.8 * 6 * 0.5) < 1e-6)
	end)

	t.test("panaderia: ventanas de horneado", function()
		local profile, runtime = fresh()
		openAll(profile, runtime)
		local function bake(seconds: number, at: number)
			t.eq(Rules.interact(profile, runtime, "bakery", at).kind, "bake_start")
			return Rules.interact(profile, runtime, "bakery", at + seconds)
		end
		t.eq(bake(3, 10).kind, "perfect")
		t.eq(profile.cash, 4 * 3.5 * 1.5)
		t.eq(bake(5, 20).kind, "ok")
		local burnt = bake(6, 30)
		t.eq(burnt.kind, "burnt")
		t.eq(burnt.amount, 0)
		-- sacar antes de tiempo no corta el horneado
		t.eq(bake(1, 40).kind, "early")
		t.eq(Rules.interact(profile, runtime, "bakery", 43).kind, "perfect")
	end)

	t.test("con empleado atender a mano da la mitad como propina", function()
		local profile, runtime = fresh(280)
		Rules.hire(profile, "lemonade")
		local result
		for i = 1, 3 do
			result = Rules.interact(profile, runtime, "lemonade", i)
		end
		t.eq(result.kind, "tip")
		t.eq(result.amount, 3)
	end)

	t.test("empleado automatiza al 80% de la calidad maxima; a mano rinde mas", function()
		local profile, runtime = fresh()
		openAll(profile, runtime)
		profile.businesses.bakery.staff = true
		t.ok(math.abs(Rules.perSecond(profile) - 4 * 1.5 * 0.8) < 1e-9)
		t.ok(Rules.perSecond(profile) < 4 * 1.5)
	end)

	t.test("el cartel sube 25% la limonada y trae clientes antes", function()
		local profile, runtime = fresh(30)
		t.eq(Rules.buyExtra(profile, "lemonade"), true)
		t.eq(profile.cash, 0)
		t.eq(select(2, Rules.buyExtra(profile, "lemonade")), "already")
		local result
		for i = 1, 3 do
			result = Rules.interact(profile, runtime, "lemonade", i)
		end
		t.eq(result.amount, 7.5)
		t.eq(Rules.interact(profile, runtime, "lemonade", 3.9).kind, "progress")
		t.eq(select(2, Rules.buyExtra(profile, "kiosk")), "unknown") -- el kiosco no tiene
	end)

	t.test("mejorar x10 es todo o nada y Max compra lo que alcanza", function()
		local profile = fresh(10)
		t.eq(select(2, Rules.upgrade(profile, "lemonade", 10)), "money")
		t.eq(profile.cash, 10)
		profile.cash = 1000
		t.eq(Rules.upgrade(profile, "lemonade", 10), true)
		t.eq(profile.businesses.lemonade.level, 10)
		local count, total = Economy.upgradePlan(1, 10, "max", profile.cash)
		t.ok(count > 0 and total <= profile.cash)
		t.eq(Rules.upgrade(profile, "lemonade", "max"), true)
		t.eq(profile.businesses.lemonade.level, 10 + count)
		t.ok(profile.cash >= 0 and profile.cash < Economy.upgradeCost(1, 10 + count))
		profile.businesses.lemonade.level = 45
		profile.cash = 1e12
		t.eq(Rules.upgrade(profile, "lemonade", 10), true)
		t.eq(profile.businesses.lemonade.level, 50)
	end)

	t.test("el proximo objetivo: primero el cartel, despues lo mas barato", function()
		local profile, runtime = fresh(10_000)
		t.eq(Goals.next(profile).kind, "extra")
		Rules.buyExtra(profile, "lemonade")
		t.eq(Goals.next(profile).kind, "open")
		t.eq(Goals.next(profile).id, "kiosk")
		Rules.open(profile, runtime, "kiosk", 0)
		t.eq(Goals.next(profile).kind, "hire")
		t.eq(Goals.next(profile).id, "lemonade")
		Rules.hire(profile, "lemonade")
		t.eq(Goals.next(profile).id, "bakery")
		Rules.open(profile, runtime, "bakery", 0)
		-- con el resto de los negocios abiertos y atendidos solo quedan niveles
		for _, def in load("shared/Catalog").list do
			local business = profile.businesses[def.id] or { level = 0, staff = false }
			business.staff = true
			profile.businesses[def.id] = business
		end
		local goal = Goals.next(profile)
		t.eq(goal.kind, "level")
		t.eq(goal.cost, Economy.upgradeCost(1, 0))
		for _, business in profile.businesses do
			business.level = 50
		end
		t.eq(Goals.next(profile), nil)
	end)
end
