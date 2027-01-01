-- Arranca el servidor y el cliente reales sobre servicios simulados.
local Mocks = require("./harness_mocks")

return function(t)
	local function server(options)
		local mocks = Mocks.new(options)
		mocks.startServer()
		local remotes = mocks.replicated:FindFirstChild("Remotes")
		local function act(player, action, id)
			remotes:FindFirstChild("Action").OnServerEvent:Fire(player, action, id)
		end
		local function plotOf(player)
			for _, plot in mocks.workspace:FindFirstChild("Plots"):GetChildren() do
				if plot:GetAttribute("OwnerUserId") == player.UserId then
					return plot
				end
			end
			return nil
		end
		local function counter(plot, id)
			return plot:FindFirstChild(id):FindFirstChild("Counter")
		end
		-- camina hasta un puesto y lo toca
		local function tap(player, plot, id)
			local target = counter(plot, id)
			player.root.CFrame = target.CFrame
			target:FindFirstChild("Prompt").Triggered:Fire(player)
			mocks.advance(0.3)
		end
		return mocks, act, plotOf, counter, tap
	end

	local function saved(mocks, userId)
		return mocks.store.data["player_" .. userId].data
	end

	t.test("entra, aparece en su parcela, sirve 3 veces y cobra", function()
		local mocks, _, plotOf, counter, tap = server()
		local player = mocks.player(1)
		player:join()
		mocks.advance(1)
		local plot = plotOf(player)
		t.ok(plot, "sin parcela")
		local stall = counter(plot, "lemonade")
		t.ok((player.root.CFrame.Position - stall.CFrame.Position).Magnitude < 10, "el puesto queda al alcance")
		for _ = 1, 3 do
			tap(player, plot, "lemonade")
		end
		t.eq(mocks.states[player].cash, 6)
		local list = mocks.feedback[player]
		t.eq(list[#list].result.kind, "sale")
	end)

	t.test("compra todo, sale, reentra y conserva el progreso", function()
		local mocks, act, plotOf = server()
		local player = mocks.player(1)
		mocks.store.data["player_1"] = { data = { version = 1, cash = 100000, businesses = {} } }
		player:join()
		mocks.advance(1)
		for _, step in
			{ { "extra", "lemonade" }, { "open", "kiosk" }, { "open", "bakery" }, { "hire", "lemonade" }, { "upgrade10", "kiosk" } }
		do
			act(player, step[1], step[2])
		end
		local cash = mocks.states[player].cash
		t.ok(cash < 100000)
		player:leave()
		mocks.advance(1)
		t.eq(saved(mocks, 1).businesses.kiosk.level, 10)
		t.eq(mocks.store.data["player_1"].lock, nil, "lock liberado")

		local back = mocks.player(1)
		back:join()
		mocks.advance(0.5)
		local state = mocks.states[back]
		t.eq(state.businesses.bakery.level, 0)
		t.eq(state.businesses.lemonade.staff, true)
		t.eq(state.businesses.lemonade.extra, true)
		t.ok(plotOf(back):FindFirstChild("lemonade"):FindFirstChild("Extra"), "cartel construido")
	end)

	t.test("el bucle de economia paga a los empleados y autoguarda", function()
		local mocks = server()
		mocks.store.data["player_1"] = { data = { version = 1, cash = 0, businesses = { lemonade = { level = 0, staff = true } } } }
		local player = mocks.player(1)
		player:join()
		mocks.advance(70)
		t.ok(mocks.states[player].cash >= 100, "cash " .. mocks.states[player].cash)
		t.ok(saved(mocks, 1).cash >= 90, "autoguardado")
	end)

	t.test("parcela ajena o lejos: no pasa nada", function()
		local mocks, _, plotOf, counter, tap = server()
		local a, b = mocks.player(1), mocks.player(2)
		a:join()
		b:join()
		mocks.advance(0.5)
		local plotA = plotOf(a)
		t.ok(plotA ~= plotOf(b))
		for _ = 1, 3 do
			tap(b, plotA, "lemonade")
		end
		t.eq(mocks.states[b].cash, 0)
		for _ = 1, 3 do
			a.root.CFrame = counter(plotA, "lemonade").CFrame * require("@lune/roblox").CFrame.new(0, 0, 40)
			counter(plotA, "lemonade"):FindFirstChild("Prompt").Triggered:Fire(a)
			mocks.advance(0.3)
		end
		t.eq(mocks.states[a].cash, 0)
	end)

	t.test("remotos basura y spam no rompen ni regalan nada", function()
		local mocks, act = server()
		local player = mocks.player(1)
		player:join()
		mocks.advance(0.5)
		act(player, nil, nil)
		act(player, 5, "kiosk")
		act(player, "open", 0 / 0)
		act(player, "open", "casino")
		act(player, "darPlata", "lemonade")
		act(player, { "open" }, { "kiosk" })
		for _ = 1, 500 do
			act(player, "upgradeMax", "lemonade")
		end
		mocks.advance(1)
		t.eq(mocks.states[player].cash, 0)
		t.eq(mocks.states[player].businesses.lemonade.level, 0)
	end)

	t.test("irse mientras carga suelta el lock y libera la parcela", function()
		local mocks, _, plotOf = server()
		mocks.store.yields = 2
		local player = mocks.player(1)
		player:join()
		player:leave()
		mocks.advance(10)
		t.eq(mocks.store.data["player_1"].lock, nil)
		t.eq(plotOf(player), nil)
	end)

	t.test("volver antes de que termine de guardar no pierde nada", function()
		local mocks, _, plotOf, _, tap = server()
		local player = mocks.player(1)
		player:join()
		mocks.advance(0.5)
		for _ = 1, 3 do
			tap(player, plotOf(player), "lemonade")
		end
		mocks.store.yields = 2
		player:leave()
		local back = mocks.player(1)
		back:join()
		mocks.advance(10)
		t.eq(back.kicked, nil)
		t.eq(mocks.states[back].cash, 6)
		t.ok(mocks.store.data["player_1"].lock, "la sesion nueva tiene el lock")
	end)

	t.test("DataStore caido: expulsa sin pisar datos", function()
		local mocks = server({ storeFails = true })
		local player = mocks.player(1)
		player:join()
		mocks.advance(60)
		t.ok(player.kicked, "deberia expulsar")
		t.eq(mocks.store.data["player_1"], nil)
	end)

	t.test("Studio sin acceso a la API: se juega sin guardar", function()
		local mocks, _, plotOf = server({ studio = true, storeFails = true })
		local player = mocks.player(1)
		player:join()
		mocks.advance(1)
		t.eq(player.kicked, nil)
		t.ok(plotOf(player))
	end)

	t.test("la parcela queda limpia para el siguiente", function()
		local mocks, act, plotOf = server()
		mocks.store.data["player_1"] = { data = { version = 1, cash = 5000, businesses = {} } }
		local first = mocks.player(1)
		first:join()
		mocks.advance(0.5)
		act(first, "open", "kiosk")
		local plot = plotOf(first)
		t.ok(plot:FindFirstChild("kiosk"):FindFirstChild("Counter"))
		first:leave()
		mocks.advance(0.5)
		local second = mocks.player(2)
		second:join()
		mocks.advance(0.5)
		t.ok(plotOf(second) == plot, "reusa la primera parcela")
		t.eq(plot:FindFirstChild("kiosk"):FindFirstChild("Counter"), nil)
	end)

	t.test("cerrar el servidor guarda a todos", function()
		local mocks, _, plotOf, _, tap = server()
		local player = mocks.player(1)
		player:join()
		mocks.advance(0.5)
		for _ = 1, 3 do
			tap(player, plotOf(player), "lemonade")
		end
		mocks.close()
		t.eq(saved(mocks, 1).cash, 6)
		t.eq(mocks.store.data["player_1"].lock, nil)
	end)

	t.test("cuando alcanza para el objetivo, el HUD dice donde comprarlo", function()
		local mocks, _, plotOf, _, tap = server()
		local player = mocks.player(1)
		player:join()
		mocks.advance(0.5)
		mocks.startClient(player)
		local hud = player.gui:FindFirstChild("ImperioHUD")
		local goal = hud:FindFirstChild("Money"):FindFirstChild("Goal")
		local open = hud:FindFirstChild("OpenPanel")
		t.eq(goal.Text, "Comprá: Cartel · $30")
		t.eq(open.Text, "Imperio")
		for _ = 1, 60 do -- hasta juntar los $30 del cartel (hay espera entre clientes)
			if mocks.states[player].cash >= 30 then
				break
			end
			tap(player, plotOf(player), "lemonade")
			mocks.advance(0.5)
		end
		t.ok(mocks.states[player].cash >= 30, "no junto $30")
		t.eq(goal.Text, "¡Ya te alcanza! Tocá Imperio")
		t.eq(open.Text, "¡Comprar!")
	end)

	t.test("el cliente arranca, dibuja el estado y sus botones funcionan", function()
		local mocks, _, plotOf, _, tap = server()
		mocks.store.data["player_1"] = { data = { version = 1, cash = 100000, businesses = {} } }
		local player = mocks.player(1)
		player:join()
		mocks.advance(0.5)
		mocks.startClient(player)
		local hud = player.gui:FindFirstChild("ImperioHUD")
		t.ok(hud, "sin HUD")
		t.eq(hud:FindFirstChild("Money"):FindFirstChild("Cash").Text, "$100K")
		local panel = hud:FindFirstChild("Panel")
		local function press(parent, name)
			parent:FindFirstChild(name).Activated:Fire()
			mocks.advance(0.5)
		end
		press(hud, "OpenPanel")
		t.eq(panel.Visible, true)
		local kiosk = panel:FindFirstChild("kiosk")
		press(kiosk, "Main") -- abrir
		press(panel:FindFirstChild("bakery"), "Main")
		press(panel:FindFirstChild("lemonade"), "Second") -- cartel
		press(panel:FindFirstChild("lemonade"), "Second") -- empleado
		press(panel, "Quantity")
		press(kiosk, "Main") -- mejorar x10
		local state = mocks.states[player]
		t.eq(state.businesses.kiosk.level, 10)
		t.eq(state.businesses.lemonade.staff, true)
		t.eq(kiosk:FindFirstChild("Title").Text, "Kiosco · Nv 10")
		tap(player, plotOf(player), "bakery")
		mocks.frame()
		local oven = plotOf(player):FindFirstChild("bakery"):FindFirstChild("Counter"):FindFirstChild("OvenBar")
		t.eq(oven.Enabled, true)
		t.ok(mocks.workspace:FindFirstChild("LocalView"):FindFirstChild("Customer"), "cliente")
		t.ok(mocks.workspace:FindFirstChild("LocalView"):FindFirstChild("kioskItem1"), "gondola")
		t.ok(mocks.emitted.count > 0 and #mocks.emitted.sounds > 0, "efectos")
		press(hud, "Home")
		mocks.advance(2)
	end)
end
