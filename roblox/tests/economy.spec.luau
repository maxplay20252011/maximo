return function(t, load)
	local Economy = load("shared/Economy")
	local Format = load("shared/Format")
	local Catalog = load("shared/Catalog")

	t.test("ingresos base del documento", function()
		t.eq(Economy.baseIncome(1), 2)
		t.eq(Economy.baseIncome(2), 2.8)
		t.eq(Economy.baseIncome(3), 4)
	end)

	t.test("costos de apertura del documento", function()
		t.eq(Economy.cost(1), 0)
		t.eq(Economy.cost(2), 110)
		t.eq(Economy.cost(3), 290)
	end)

	t.test("nivel 25 y 50 duplican", function()
		t.eq(Economy.income(1, 25), 14)
		t.eq(Economy.income(1, 50), 48)
	end)

	t.test("primera mejora de la limonada cuesta 2", function()
		t.eq(Economy.upgradeCost(1, 0), 2)
	end)

	t.test("formato de dinero nunca muestra mas de lo que hay", function()
		t.eq(Format.money(149.9), "$149")
		t.eq(Format.money(999), "$999")
		t.eq(Format.money(1000), "$1K")
		t.eq(Format.money(1500), "$1.5K")
		t.eq(Format.money(999999), "$999K")
		t.eq(Format.money(2_500_000), "$2.5M")
		t.eq(Format.rate(2.8), "$2.8/s")
	end)

	t.test("catalogo: 12 negocios en orden, los tres primeros sin cambios", function()
		t.eq(#Catalog.list, 12)
		for position, def in Catalog.list do
			t.eq(def.order, position, def.id)
			t.ok(def.decor and def.emoji, def.id .. " sin adorno")
		end
		t.eq(Catalog.list[1].id, "lemonade")
		t.eq(Catalog.list[2].id, "kiosk")
		t.eq(Catalog.list[3].id, "bakery")
		t.eq(Catalog.byId.kiosk.order, 2)
	end)
end
