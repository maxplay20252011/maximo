-- El mundo: tamanio, barrios, espacio libre y que nada estorbe.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Mocks = require("./harness_mocks")

local OLD_AREA = 600 * 400 -- primera version del mapa

-- Caja alineada a los ejes que ocupa una pieza, aunque este girada.
local function box(part)
	local c, s = part.CFrame, part.Size
	local r, u, l = c.RightVector * s.X / 2, c.UpVector * s.Y / 2, c.LookVector * s.Z / 2
	local half = roblox.Vector3.new(
		math.abs(r.X) + math.abs(u.X) + math.abs(l.X),
		math.abs(r.Y) + math.abs(u.Y) + math.abs(l.Y),
		math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z)
	)
	return c.Position - half, c.Position + half
end

local function overlaps(aMin, aMax, bMin, bMax)
	return aMin.X < bMax.X - 0.01 and aMax.X > bMin.X + 0.01 and aMin.Z < bMax.Z - 0.01 and aMax.Z > bMin.Z + 0.01
end

return function(t, load)
	local model = roblox.deserializeModel(fs.readFile("world/Mundo.rbxmx"))[1]
	local parts, boxes = {}, {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(parts, item)
			local min, max = box(item)
			table.insert(boxes, { part = item, min = min, max = max, solid = item.CanCollide })
		end
	end

	-- piezas solidas que ocupan el rectangulo entre las alturas low y high
	local function blockers(x1, z1, x2, z2, low, high)
		for _, entry in boxes do
			local min, max = entry.min, entry.max
			if entry.solid and min.X < x2 and max.X > x1 and min.Z < z2 and max.Z > z1 and min.Y < high and max.Y > low then
				return entry.part
			end
		end
		return nil
	end

	local function where(part)
		return `{part.Parent.Name}/{part.Name} en {tostring(part.CFrame.Position)}`
	end

	local place = roblox.deserializePlace(fs.readFile("ImperioTycoon.rbxlx"))
	local ground = place:GetService("Workspace"):FindFirstChild("Baseplate")

	t.test("en el archivo construido, el piso queda debajo de calles y parcelas", function()
		local _, max = box(ground)
		t.eq(max.Y, 0, "altura del piso verde")
		t.ok(place:GetService("Workspace"):FindFirstChild("Mundo"), "falta el mundo en el archivo")
	end)

	t.test("la ciudad es al menos 10 veces mas grande que la primera", function()
		local area = ground.Size.X * ground.Size.Z
		t.ok(area >= OLD_AREA * 10, `solo {area / OLD_AREA} veces`)
	end)

	t.test("ninguna pieza supera el maximo de Roblox (2048)", function()
		for _, entry in boxes do
			local size = entry.part.Size
			t.ok(math.max(size.X, size.Y, size.Z) <= 2048, where(entry.part))
		end
		t.ok(math.max(ground.Size.X, ground.Size.Z) <= 2048, "piso")
	end)

	t.test("los 14 barrios existen y tienen contenido", function()
		local Districts = load("shared/Config/Districts")
		t.eq(#Districts.list, 14)
		for _, district in Districts.list do
			local folder = model:FindFirstChild(district.name)
			t.ok(folder, "falta " .. district.name)
			t.ok(#folder:GetChildren() >= 20, `{district.name} casi vacio`)
		end
	end)

	t.test("se puede aparecer en cada barrio sin quedar metido en algo", function()
		for _, district in load("shared/Config/Districts").list do
			local x, z = district.spawn[1], district.spawn[2]
			local hit = blockers(x - 3, z - 3, x + 3, z + 3, 1.5, 11)
			t.ok(not hit, `{district.name}: {hit and where(hit)}`)
		end
	end)

	t.test("hay al menos 100 lotes libres para construir", function()
		local lots = model:FindFirstChild("Lotes libres")
		t.ok(lots, "sin lotes")
		local count = 0
		for _, item in lots:GetChildren() do
			if item.Name == "Lote" then
				count += 1
				local min, max = box(item)
				local hit = blockers(min.X + 1, min.Z + 1, max.X - 1, max.Z - 1, 0.6, 40)
				t.ok(not hit, `lote ocupado: {hit and where(hit)}`)
			end
		end
		t.ok(count >= 100, `solo {count} lotes`)
	end)

	t.test("nada del mundo pisa una parcela", function()
		local mocks = Mocks.new()
		mocks.startServer()
		local floors = {}
		for _, plot in mocks.workspace:FindFirstChild("Plots"):GetChildren() do
			local min, max = box(plot:FindFirstChild("Floor"))
			table.insert(floors, { min = min, max = max })
		end
		t.eq(#floors, 8)
		for _, entry in boxes do
			for _, floor in floors do
				t.ok(not overlaps(entry.min, entry.max, floor.min, floor.max), where(entry.part) .. " pisa una parcela")
			end
		end
	end)

	t.test("las calles quedan libres para circular", function()
		local streets = 0
		for _, entry in boxes do
			if entry.part.Name == "Calle" then
				streets += 1
				local hit = blockers(entry.min.X, entry.min.Z, entry.max.X, entry.max.Z, 0.6, 12)
				t.ok(not hit, `{hit and where(hit)} tapa la calle`)
			end
		end
		t.ok(streets >= 10, "faltan calles")
	end)

	t.test("autos y peatones no atraviesan edificios", function()
		local Routes = load("shared/Config/Routes")
		for _, kind in { { list = Routes.cars, half = 3, top = 6 }, { list = Routes.people, half = 1, top = 5 } } do
			for _, route in kind.list do
				for i, from in route do
					local to = route[i % #route + 1]
					local h = kind.half
					local hit = blockers(
						math.min(from[1], to[1]) - h,
						math.min(from[2], to[2]) - h,
						math.max(from[1], to[1]) + h,
						math.max(from[2], to[2]) + h,
						0.8,
						kind.top
					)
					t.ok(not hit, `{hit and where(hit)} en el camino {from[1]},{from[2]} -> {to[1]},{to[2]}`)
				end
			end
		end
	end)

	t.test("todo anclado, dentro del mapa y con un tope de piezas", function()
		t.ok(#parts > 2000, `mundo pobre: {#parts}`)
		t.ok(#parts < 6000, `demasiadas piezas para celular: {#parts}`)
		for _, entry in boxes do
			t.ok(entry.part.Anchored, entry.part.Name .. " sin anclar")
			t.ok(
				entry.min.X >= -1201 and entry.max.X <= 1401 and entry.min.Z >= -901 and entry.max.Z <= 901,
				where(entry.part) .. " fuera del mapa"
			)
		end
	end)
end
