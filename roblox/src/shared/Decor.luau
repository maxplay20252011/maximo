--!strict
-- Adornos de cada puesto, como datos. Posiciones relativas al centro del lote, con el
-- frente hacia +z (el mostrador esta en z = 5 y mide 3.5 de alto).
export type Item = {
	size: { number },
	pos: { number },
	color: { number },
	shape: string?,
	material: string?,
	upright: boolean?, -- cilindro parado
}

local Decor = {}

local WHITE, DARK, WOOD = { 240, 240, 236 }, { 50, 52, 60 }, { 150, 105, 70 }
local RED, BLUE, YELLOW, GREEN = { 225, 70, 70 }, { 60, 120, 225 }, { 250, 205, 60 }, { 80, 170, 90 }
local PINK, ORANGE, PURPLE = { 240, 140, 180 }, { 240, 145, 50 }, { 150, 100, 200 }
local COLORS = { RED, BLUE, YELLOW, GREEN, PINK, ORANGE, PURPLE }

local function pick(i: number): { number }
	return COLORS[(i - 1) % #COLORS + 1]
end

local builders: { [string]: ((Item) -> (), { number }) -> () } = {}

function builders.lemons(add)
	for i, spot in { { -4, 4.1, 5 }, { -3, 4.1, 5.4 }, { -3.4, 4.9, 5.1 }, { -2.4, 4.1, 4.6 } } do
		add({ size = { 1.1, 1.1, 1.1 }, pos = spot, color = YELLOW, shape = "Ball" })
	end
	add({ size = { 2.4, 1.6, 1.6 }, pos = { 3, 4.7, 5 }, color = { 255, 230, 120 }, shape = "Cylinder", material = "Glass", upright = true })
	add({ size = { 0.4, 7, 0.4 }, pos = { -7.5, 3.5, 6 }, color = WOOD })
	add({ size = { 0.6, 6, 6 }, pos = { -7.5, 7.2, 6 }, color = YELLOW, shape = "Cylinder", upright = true })
end

function builders.shelves(add)
	for level = 0, 1 do
		add({ size = { 11, 0.4, 1.6 }, pos = { 0, 3 + level * 2.4, -4 }, color = WOOD })
		for i = 1, 6 do
			add({ size = { 1.2, 1.5, 1 }, pos = { -4.5 + (i - 1) * 1.8, 4 + level * 2.4, -4 }, color = pick(i + level) })
		end
	end
	add({ size = { 2.6, 5, 2 }, pos = { 7.6, 2.5, 3 }, color = RED, material = "Metal" })
end

function builders.oven(add)
	add({ size = { 7, 5, 3.6 }, pos = { -2.5, 2.5, -2.8 }, color = { 180, 90, 60 }, material = "Brick" })
	add({ size = { 3.4, 2, 0.4 }, pos = { -2.5, 2.2, -0.9 }, color = { 255, 150, 40 }, material = "Neon" })
	add({ size = { 6, 1.8, 1.8 }, pos = { -4, 8, -3 }, color = DARK, shape = "Cylinder", upright = true })
	for i = 1, 4 do
		add({ size = { 1.8, 1, 1 }, pos = { -4.4 + i * 1.9, 4, 5 }, color = { 205, 150, 80 }, shape = "Cylinder" })
	end
end

function builders.produce(add)
	for c, x in { -4, 0, 4 } do
		add({ size = { 3.2, 1.4, 2.6 }, pos = { x, 0.7, 7.2 }, color = WOOD, material = "WoodPlanks" })
		local color = ({ RED, GREEN, ORANGE })[c]
		for i = 0, 2 do
			add({ size = { 1, 1, 1 }, pos = { x - 0.9 + i * 0.9, 1.8, 7.2 }, color = color, shape = "Ball" })
		end
	end
end

function builders.cone(add)
	add({ size = { 4, 1.6, 1.6 }, pos = { 7.6, 3, 4 }, color = { 215, 165, 100 }, shape = "Cylinder", upright = true })
	add({ size = { 3, 3, 3 }, pos = { 7.6, 6, 4 }, color = PINK, shape = "Ball" })
	add({ size = { 2.4, 2.4, 2.4 }, pos = { 7.6, 8, 4 }, color = WHITE, shape = "Ball" })
	add({ size = { 0.8, 0.8, 0.8 }, pos = { 7.6, 9.4, 4 }, color = RED, shape = "Ball" })
end

function builders.brushes(add)
	for _, x in { -5, 5 } do
		add({ size = { 6, 2.2, 2.2 }, pos = { x, 3.5, -1 }, color = BLUE, shape = "Cylinder", material = "Fabric", upright = true })
	end
	add({ size = { 12, 0.6, 0.6 }, pos = { 0, 7, -1 }, color = DARK, material = "Metal" })
	add({ size = { 5.5, 1.8, 3 }, pos = { 0, 1.4, -1 }, color = RED })
	add({ size = { 3, 1.4, 2.8 }, pos = { -0.3, 3, -1 }, color = { 170, 215, 240 }, material = "Glass" })
end

function builders.washers(add)
	for i, x in { -3.8, 0, 3.8 } do
		add({ size = { 3.2, 3.6, 3 }, pos = { x, 1.8, -3 }, color = WHITE, material = "Metal" })
		add({ size = { 0.3, 2, 2 }, pos = { x, 1.8, -1.4 }, color = { 120, 190, 230 }, material = "Glass" })
		add({ size = { 2.4, 1, 1.4 }, pos = { x, 4.1, -3 }, color = pick(i) })
	end
end

function builders.mannequins(add)
	for i, x in { -4, 0, 4 } do
		add({ size = { 2.6, 0.3, 0.3 }, pos = { x, 1.3, -2.5 }, color = DARK, shape = "Cylinder", upright = true })
		add({ size = { 2, 2.6, 1.1 }, pos = { x, 3.9, -2.5 }, color = pick(i * 2) })
		add({ size = { 1.2, 1.2, 1.2 }, pos = { x, 5.9, -2.5 }, color = { 225, 215, 205 }, shape = "Ball" })
	end
end

function builders.shoes(add)
	for level = 0, 2 do
		add({ size = { 11, 0.3, 1.8 }, pos = { 0, 2 + level * 1.8, -4 }, color = WOOD })
		for i = 1, 5 do
			add({ size = { 1.6, 0.7, 0.9 }, pos = { -4.4 + (i - 1) * 2.2, 2.5 + level * 1.8, -4 }, color = pick(i + level * 2) })
		end
	end
end

function builders.pole(add)
	add({ size = { 6, 1.2, 1.2 }, pos = { 7.4, 3.5, 5 }, color = WHITE, shape = "Cylinder", upright = true })
	for i, color in { RED, BLUE, RED, BLUE } do
		add({ size = { 0.6, 1.35, 1.35 }, pos = { 7.4, 1.4 + i * 1.1, 5 }, color = color, shape = "Cylinder", upright = true })
	end
	add({ size = { 2.6, 0.8, 2.6 }, pos = { 0, 1.8, -1.5 }, color = RED, material = "Fabric" })
	add({ size = { 2.6, 3, 0.6 }, pos = { 0, 3.6, -2.6 }, color = RED, material = "Fabric" })
	add({ size = { 5, 4, 0.3 }, pos = { 0, 5, -4.6 }, color = { 170, 215, 240 }, material = "Glass" })
end

function builders.toys(add)
	for i, spot in { { -4, 1, -2.5 }, { -2, 1, -2.5 }, { -3, 3, -2.5 }, { 4, 1, -2.5 } } do
		add({ size = { 2, 2, 2 }, pos = spot, color = pick(i) })
	end
	add({ size = { 2.6, 2.6, 2.6 }, pos = { 1, 1.4, -2.5 }, color = RED, shape = "Ball" })
	add({ size = { 2.2, 2.2, 2.2 }, pos = { 7.6, 1.2, 4 }, color = { 170, 120, 80 }, shape = "Ball", material = "Fabric" })
	add({ size = { 1.5, 1.5, 1.5 }, pos = { 7.6, 2.8, 4 }, color = { 170, 120, 80 }, shape = "Ball", material = "Fabric" })
end

function builders.books(add)
	for level = 0, 2 do
		add({ size = { 11, 0.3, 1.6 }, pos = { 0, 1.6 + level * 2, -4 }, color = WOOD })
		for i = 1, 11 do
			add({ size = { 0.7, 1.5, 1.1 }, pos = { -5 + (i - 1) * 1, 2.5 + level * 2, -4 }, color = pick(i * 3 + level) })
		end
	end
end

function Decor.items(kind: string, color: { number }): { Item }
	local list: { Item } = {}
	local builder = builders[kind]
	if builder then
		builder(function(item: Item)
			table.insert(list, item)
		end, color)
	end
	return list
end

return Decor
