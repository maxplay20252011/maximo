-- El mundo no puede pisar las parcelas ni cerrar la calle.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Mocks = require("./harness_mocks")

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
	return aMin.X < bMax.X and aMax.X > bMin.X and aMin.Z < bMax.Z and aMax.Z > bMin.Z
end

return function(t)
	local function world()
		local model = roblox.deserializeModel(fs.readFile("world/Mundo.rbxmx"))[1]
		local parts = {}
		for _, item in model:GetDescendants() do
			if item:IsA("BasePart") then
				table.insert(parts, item)
			end
		end
		return parts
	end

	local function floors()
		local mocks = Mocks.new()
		mocks.startServer()
		local list = {}
		for _, plot in mocks.workspace:FindFirstChild("Plots"):GetChildren() do
			table.insert(list, plot:FindFirstChild("Floor"))
		end
		return list
	end

	t.test("en el archivo construido, el piso queda debajo de calles y parcelas", function()
		local place = roblox.deserializePlace(fs.readFile("ImperioTycoon.rbxlx"))
		local ground = place:GetService("Workspace"):FindFirstChild("Baseplate")
		local _, max = box(ground)
		t.eq(max.Y, 0, "altura del piso verde")
		t.ok(place:GetService("Workspace"):FindFirstChild("Mundo"), "falta el mundo en el archivo")
	end)

	t.test("nada del mundo pisa una parcela", function()
		local plots = floors()
		t.eq(#plots, 8)
		for _, part in world() do
			local min, max = box(part)
			for _, floor in plots do
				local fmin, fmax = box(floor)
				t.ok(not overlaps(min, max, fmin, fmax), `{part.Name} en {tostring(part.CFrame.Position)} pisa una parcela`)
			end
		end
	end)

	t.test("la calle principal queda libre para caminar", function()
		for _, part in world() do
			local min, max = box(part)
			local inStreet = min.Z < 13 and max.Z > -13 and max.X > -160 and min.X < 135
			if inStreet and part.CanCollide then
				t.ok(max.Y <= 0.5 or min.Y >= 12, `{part.Name} en {tostring(part.CFrame.Position)} tapa la calle`)
			end
		end
	end)

	t.test("todo anclado, dentro del piso y liviano para celular", function()
		local parts = world()
		t.ok(#parts > 200, "mundo vacio")
		t.ok(#parts < 1200, `demasiadas piezas: {#parts}`)
		for _, part in parts do
			t.ok(part.Anchored, part.Name .. " sin anclar")
			local min, max = box(part)
			t.ok(min.X >= -301 and max.X <= 301 and min.Z >= -201 and max.Z <= 201, part.Name .. " fuera del piso")
		end
	end)
end
