--!strict
-- Transito y peatones de adorno. Solo existen en la pantalla de cada jugador, no chocan
-- con nada y se dibujan unicamente los que estan cerca.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Routes = require(Shared.Config.Routes)

local VIEW = 380
local CARS_PER_ROUTE = 3
local PEOPLE_PER_ROUTE = 6

local PAINT = {
	Color3.fromRGB(220, 70, 60),
	Color3.fromRGB(60, 120, 220),
	Color3.fromRGB(245, 200, 60),
	Color3.fromRGB(240, 240, 240),
	Color3.fromRGB(80, 170, 100),
	Color3.fromRGB(150, 90, 190),
}
local SKIN = Color3.fromRGB(240, 200, 160)
local TYRE = Color3.fromRGB(35, 35, 40)
local WINDOW = Color3.fromRGB(150, 200, 235)
local PANTS = Color3.fromRGB(60, 65, 85)

local LifeController = {}
LifeController.__index = LifeController

local function piece(model: Instance, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = model
	return part
end

local function car(index: number)
	local model = Instance.new("Model")
	model.Name = "Car"
	local paint = PAINT[(index - 1) % #PAINT + 1]
	local parts = {
		{ piece(model, Vector3.new(5, 2, 10), paint), CFrame.new(0, 2.1, 0) },
		{ piece(model, Vector3.new(4.6, 1.8, 5), WINDOW), CFrame.new(0, 4, 0.6) },
		{ piece(model, Vector3.new(4.8, 0.4, 4.6), paint), CFrame.new(0, 5.1, 0.6) },
	}
	for _, x in { -2.6, 2.6 } do
		for _, z in { -3.2, 3.2 } do
			local wheel = piece(model, Vector3.new(1, 2, 2), TYRE)
			wheel.Shape = Enum.PartType.Cylinder
			table.insert(parts, { wheel, CFrame.new(x, 1.2, z) })
		end
	end
	return model, parts
end

local function person(index: number)
	local model = Instance.new("Model")
	model.Name = "Person"
	local shirt = PAINT[(index * 5) % #PAINT + 1]
	local head = piece(model, Vector3.new(1.3, 1.3, 1.3), SKIN)
	head.Shape = Enum.PartType.Ball
	return model, {
		{ piece(model, Vector3.new(0.7, 1.9, 0.8), PANTS), CFrame.new(-0.45, 1.4, 0) },
		{ piece(model, Vector3.new(0.7, 1.9, 0.8), PANTS), CFrame.new(0.45, 1.4, 0) },
		{ piece(model, Vector3.new(1.8, 2, 1), shirt), CFrame.new(0, 3.35, 0) },
		{ head, CFrame.new(0, 5, 0) },
	}
end

local function measure(route: { { number } }): number
	local total = 0
	for i, point in route do
		local next = route[i % #route + 1]
		total += math.abs(next[1] - point[1]) + math.abs(next[2] - point[2])
	end
	return total
end

-- Posicion y direccion a "distance" studs del comienzo del circuito.
local function along(route: { { number } }, length: number, distance: number): (Vector3, Vector3)
	local left = distance % length
	for i, point in route do
		local next = route[i % #route + 1]
		local dx, dz = next[1] - point[1], next[2] - point[2]
		local segment = math.abs(dx) + math.abs(dz)
		if left <= segment then
			local direction = Vector3.new(dx / segment, 0, dz / segment)
			return Vector3.new(point[1], 0, point[2]) + direction * left, direction
		end
		left -= segment
	end
	return Vector3.new(route[1][1], 0, route[1][2]), Vector3.new(0, 0, -1)
end

function LifeController.new(player: Player)
	local folder = Instance.new("Folder")
	folder.Name = "Life"
	folder.Parent = Workspace

	local movers = {}
	local function fill(routes: { { { number } } }, perRoute: number, build: (number) -> (any, any), speed: number)
		for r, route in routes do
			local length = measure(route)
			for i = 1, perRoute do
				local index = (r - 1) * perRoute + i
				local model, parts = build(index)
				table.insert(movers, {
					model = model,
					parts = parts,
					route = route,
					length = length,
					distance = length * (i - 1) / perRoute,
					speed = speed * (0.85 + (index % 4) * 0.1),
				})
			end
		end
	end
	fill(Routes.cars, CARS_PER_ROUTE, car, 26)
	fill(Routes.people, PEOPLE_PER_ROUTE, person, 6)

	return setmetatable({ player = player, folder = folder, movers = movers }, LifeController)
end

function LifeController.step(self: any, delta: number)
	local character = self.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local focus = root.CFrame.Position
	for _, mover in self.movers do
		mover.distance += mover.speed * delta
		local position, direction = along(mover.route, mover.length, mover.distance)
		if (position - focus).Magnitude > VIEW then
			mover.model.Parent = nil
			continue
		end
		local frame = CFrame.lookAt(position, position + direction)
		for _, entry in mover.parts do
			entry[1].CFrame = frame * entry[2]
		end
		mover.model.Parent = self.folder
	end
end

return LifeController
