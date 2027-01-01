-- Un "jugador" automatico que juega usando las reglas reales, para fijar precios.
-- Juega sin dudar ni perderse: una persona tarda bastante mas.
return function(t, load)
	local Rules = load("shared/Rules")
	local Goals = load("shared/Goals")
	local Economy = load("shared/Economy")
	local Catalog = load("shared/Catalog")

	local WALK = 1.5 -- segundos entre puestos

	local function play()
		local profile, runtime = Rules.newProfile(), Rules.newRuntime()
		local now, busyUntil, at = 0, 2, "lemonade"
		local marks: { [string]: number } = {}

		local function go(id: string): boolean
			if at ~= id then
				at = id
				busyUntil = now + WALK
				return false
			end
			return true
		end

		local function buy(goal): boolean
			if profile.cash < goal.cost then
				return false
			end
			if goal.kind == "open" then
				assert(Rules.open(profile, runtime, goal.id, now))
			elseif goal.kind == "extra" then
				assert(Rules.buyExtra(profile, goal.id))
			elseif goal.kind == "hire" then
				assert(Rules.hire(profile, goal.id))
			else
				assert(Rules.upgrade(profile, goal.id))
				return true
			end
			marks[goal.kind .. "_" .. goal.id] = now
			marks["first_" .. goal.kind] = marks["first_" .. goal.kind] or now
			return true
		end

		while now < 900 do
			Rules.tick(profile, runtime, now)
			if now >= busyUntil then
				local goal = Goals.next(profile)
				local acted = false
				if goal and buy(goal) then
					busyUntil = now + 2
					acted = true
				end
				-- mejoras baratas respecto del objetivo
				if not acted and goal then
					for _, def in Catalog.list do
						local business = profile.businesses[def.id]
						if business and business.level < 50 then
							local cost = Economy.upgradeCost(def.order, business.level)
							if cost <= profile.cash and cost <= goal.cost * 0.15 then
								Rules.upgrade(profile, def.id)
								busyUntil = now + 1
								acted = true
								break
							end
						end
					end
				end
				if not acted then
					local bakery, oven = profile.businesses.bakery, runtime.businesses.bakery
					local kiosk, shelf = profile.businesses.kiosk, runtime.businesses.kiosk
					if bakery and not bakery.staff and oven and oven.bakeStartedAt and now - oven.bakeStartedAt >= 3 then
						if go("bakery") then
							Rules.interact(profile, runtime, "bakery", now)
						end
					elseif kiosk and not kiosk.staff and shelf and shelf.stock <= 2 then
						if go("kiosk") then
							Rules.interact(profile, runtime, "kiosk", now)
							busyUntil = now + 0.5
						end
					elseif bakery and not bakery.staff and (not oven or not oven.bakeStartedAt) then
						if go("bakery") then
							Rules.interact(profile, runtime, "bakery", now)
							busyUntil = now + 0.5
						end
					elseif not profile.businesses.lemonade.staff then
						if go("lemonade") then
							Rules.interact(profile, runtime, "lemonade", now)
							busyUntil = now + 0.4
						end
					end
				end
			end
			now += 0.1
		end
		return marks
	end

	local marks = play()
	local function clock(seconds: number?): string
		if not seconds then
			return "nunca"
		end
		return string.format("%d:%02d", seconds // 60, seconds % 60)
	end
	print(
		`  partida simulada -> cartel {clock(marks.extra_lemonade)}, kiosco {clock(marks.open_kiosk)}, primer empleado {clock(marks.first_hire)}, panaderia {clock(marks.open_bakery)}, empleado kiosco {clock(marks.hire_kiosk)}, empleado panaderia {clock(marks.hire_bakery)}`
	)

	t.test("ritmo: cartel antes de 0:50", function()
		t.ok(marks.extra_lemonade and marks.extra_lemonade <= 50, clock(marks.extra_lemonade))
	end)
	t.test("ritmo: kiosco entre 0:40 y 1:40", function()
		t.ok(marks.open_kiosk and marks.open_kiosk >= 40 and marks.open_kiosk <= 100, clock(marks.open_kiosk))
	end)
	t.test("ritmo: primer empleado entre 1:45 y 3:30", function()
		t.ok(marks.first_hire and marks.first_hire >= 105 and marks.first_hire <= 210, clock(marks.first_hire))
	end)
	t.test("ritmo: panaderia entre 2:15 y 5:00", function()
		t.ok(marks.open_bakery and marks.open_bakery >= 135 and marks.open_bakery <= 300, clock(marks.open_bakery))
	end)
end
