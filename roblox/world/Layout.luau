--!strict
-- Puerto Imperio como datos: cambiar algo aca y correr `lune run tools/world`.
-- Datos puros, sin APIs de Roblox. Medidas en studs; el piso esta en y = 0.
-- La tierra va de x -1200 a 820 y de z -900 a 900; al este de x = 820 es mar.
-- Las parcelas (x de -289 a 289, |z| de 42 a 138) las crea el juego: no pisarlas.
-- Cada barrio va en una carpeta con el mismo nombre que en Config/Districts.

export type Vec = { number }
export type Piece = {
	group: string,
	name: string,
	size: Vec,
	pos: Vec,
	color: Vec,
	shape: string?, -- "Block" (default), "Ball", "Cylinder", "Wedge"
	rot: Vec?, -- grados
	material: string?,
	transparency: number?,
	collide: boolean?,
	light: boolean?,
	sign: string?,
	faces: { string }?,
}

local pieces: { Piece } = {}
local group = "Calles"

local ASPHALT, SIDEWALK, LINE = { 66, 68, 76 }, { 190, 186, 178 }, { 240, 240, 235 }
local WOOD, WHITE, STONE = { 140, 98, 66 }, { 240, 238, 232 }, { 165, 160, 150 }
local GLASS, LEAF, TRUNK = { 150, 200, 235 }, { 70, 150, 70 }, { 110, 78, 50 }
local DARK, GOLD, WATER = { 45, 48, 58 }, { 255, 200, 40 }, { 50, 130, 200 }
local RED, BLUE, YELLOW = { 200, 65, 55 }, { 60, 110, 200 }, { 245, 196, 60 }
local SAND, PINE = { 232, 208, 150 }, { 44, 104, 72 }
local PAINTS = {
	{ 226, 125, 96 },
	{ 240, 208, 130 },
	{ 132, 178, 196 },
	{ 225, 222, 214 },
	{ 168, 196, 138 },
	{ 204, 150, 190 },
	{ 236, 170, 110 },
	{ 150, 175, 215 },
}
local ROOFS = { { 140, 60, 50 }, { 120, 84, 60 }, { 52, 92, 120 }, { 80, 112, 66 }, { 110, 70, 110 } }

-- azar repetible: el mismo archivo genera siempre la misma ciudad
local seed = 7
local function random(low: number, high: number): number
	seed = (seed * 75 + 74) % 65537
	return low + seed % (high - low + 1)
end

local function paint(i: number): Vec
	return PAINTS[(i - 1) % #PAINTS + 1]
end

local function roofColor(i: number): Vec
	return ROOFS[(i - 1) % #ROOFS + 1]
end

-- Piezas basicas --------------------------------------------------------------
local function add(name: string, size: Vec, pos: Vec, color: Vec, material: string?): Piece
	local piece: Piece = { group = group, name = name, size = size, pos = pos, color = color, material = material }
	table.insert(pieces, piece)
	return piece
end

-- Cilindro parado (en Roblox el eje del cilindro es X, por eso se gira).
local function column(name: string, d: number, h: number, x: number, y: number, z: number, color: Vec, material: string?): Piece
	local piece = add(name, { h, d, d }, { x, y, z }, color, material)
	piece.shape = "Cylinder"
	piece.rot = { 0, 0, 90 }
	return piece
end

local function ball(name: string, d: number, x: number, y: number, z: number, color: Vec, material: string?): Piece
	local piece = add(name, { d, d, d }, { x, y, z }, color, material)
	piece.shape = "Ball"
	return piece
end

-- Cuna: sube desde -z hacia +z (antes de girar).
local function wedge(name: string, size: Vec, pos: Vec, color: Vec, turn: number, material: string?): Piece
	local piece = add(name, size, pos, color, material)
	piece.shape = "Wedge"
	piece.rot = { 0, turn, 0 }
	return piece
end

-- Techo a dos aguas, con la cumbrera a lo largo de x. "y" es la base del techo.
local function gable(x: number, y: number, z: number, width: number, height: number, depth: number, color: Vec)
	wedge("Techo", { width, height, depth / 2 }, { x, y + height / 2, z - depth / 4 }, color, 0, "Slate")
	wedge("Techo", { width, height, depth / 2 }, { x, y + height / 2, z + depth / 4 }, color, 180, "Slate")
end

local function board(name: string, size: Vec, pos: Vec, text: string, faces: { string }, color: Vec?)
	local piece = add(name, size, pos, color or DARK)
	piece.sign = text
	piece.faces = faces
end

-- Cartel de entrada a un barrio: dos postes y una placa, legible de ambos lados.
local function gateway(x: number, z: number, text: string, alongX: boolean)
	local dx, dz = if alongX then 22 else 0, if alongX then 0 else 22
	for _, side in { -1, 1 } do
		add("Poste", { 2, 18, 2 }, { x + dx * side, 9, z + dz * side }, STONE, "Concrete")
	end
	if alongX then
		board("Entrada", { 46, 6, 1.5 }, { x, 21, z }, text, { "Front", "Back" })
	else
		board("Entrada", { 1.5, 6, 46 }, { x, 21, z }, text, { "Left", "Right" })
	end
end

-- Arboles y mobiliario ---------------------------------------------------------
local function tree(x: number, z: number, size: number)
	column("Tronco", size * 0.22, size * 0.9, x, size * 0.45, z, TRUNK, "Wood")
	ball("Copa", size, x, size * 1.15, z, LEAF, "Grass").collide = false
end

local function pine(x: number, z: number, s: number)
	column("Tronco", 2 * s, 5 * s, x, 2.5 * s, z, TRUNK, "Wood")
	for i, d in { 11, 8, 4.5 } do
		column("Pino", d * s, 3.4 * s, x, (3 + i * 3) * s, z, PINE, "Grass").collide = false
	end
end

local function palm(x: number, z: number)
	column("Tronco", 1.8, 14, x, 7, z, TRUNK, "Wood")
	for _, turn in { 20, 110 } do
		local leaf = add("Hoja", { 13, 0.5, 2.6 }, { x, 14.4, z }, LEAF, "Grass")
		leaf.rot = { 0, turn, 0 }
		leaf.collide = false
	end
end

local function lamp(x: number, z: number)
	column("Farol", 0.8, 11, x, 5.5, z, DARK, "Metal")
	ball("Lampara", 1.8, x, 11.6, z, { 255, 236, 170 }, "Neon").light = true
end

local function bench(x: number, z: number, turned: boolean)
	local sx, sz = if turned then 1.8 else 7, if turned then 7 else 1.8
	add("Asiento", { sx, 0.5, sz }, { x, 2, z }, WOOD, "Wood")
	add("Base", { sx * 0.8, 1.4, sz * 0.8 }, { x, 1.1, z }, DARK, "Metal")
end

-- Edificios --------------------------------------------------------------------
-- facing: 1 mira hacia +z, -1 hacia -z.
local function house(x: number, z: number, width: number, height: number, facing: number, color: Vec, roof: Vec, name: string?)
	local front = z + facing * 11
	add("Cuerpo", { width, height, 22 }, { x, height / 2, z }, color)
	gable(x, height, z, width + 2, 6, 24, roof)
	add("Zocalo", { width + 0.4, 1, 22.4 }, { x, 0.5, z }, STONE, "Concrete")
	add("Puerta", { 4.5, 7, 0.4 }, { x, 3.5, front + facing * 0.3 }, WOOD, "Wood")
	for floorY = 5, height - 4, 8 do
		for _, side in { -1, 1 } do
			add("Ventana", { 4.6, 4, 0.4 }, { x + side * width * 0.3, floorY, front + facing * 0.2 }, GLASS, "Glass")
		end
	end
	if name then
		add("Toldo", { width * 0.8, 0.6, 4 }, { x, 8.4, front + facing * 2 }, roof, "Fabric")
		board("Cartel", { width * 0.8, 3, 0.4 }, { x, 11, front + facing * 0.4 }, name, { if facing == 1 then "Back" else "Front" })
	end
end

local function shop(x: number, z: number, facing: number, color: Vec, name: string)
	local front = z + facing * 13
	add("Local", { 44, 17, 26 }, { x, 8.5, z }, color)
	add("Cornisa", { 46, 1.6, 28 }, { x, 17.8, z }, WHITE, "Concrete")
	add("Vidriera", { 26, 8, 0.4 }, { x - 5, 5, front + facing * 0.2 }, GLASS, "Glass")
	add("Puerta", { 6, 9, 0.4 }, { x + 14, 4.5, front + facing * 0.2 }, DARK, "Wood")
	add("Toldo", { 40, 0.7, 5 }, { x, 10.4, front + facing * 2.4 }, { 250, 250, 250 }, "Fabric")
	board("Cartel", { 38, 4, 0.5 }, { x, 14, front + facing * 0.4 }, name, { if facing == 1 then "Back" else "Front" })
end

local function tower(x: number, z: number, width: number, height: number, glass: Vec, name: string?)
	add("Base", { width + 6, 8, width + 6 }, { x, 4, z }, STONE, "Concrete")
	add("Torre", { width, height, width }, { x, 8 + height / 2, z }, glass, "Glass")
	for y = 28, height, 22 do
		add("Franja", { width + 0.6, 1.2, width + 0.6 }, { x, y, z }, WHITE)
	end
	add("Remate", { width * 0.7, 5, width * 0.7 }, { x, height + 10.5, z }, DARK, "Metal")
	column("Helipuerto", width * 0.55, 0.6, x, height + 13.3, z, { 90, 92, 100 }, "Concrete")
	if name then
		board("Cartel", { width * 0.8, 6, 0.6 }, { x, 14, z - width / 2 - 0.3 }, name, { "Front" })
		board("Cartel", { width * 0.8, 6, 0.6 }, { x, 14, z + width / 2 + 0.3 }, name, { "Back" })
	end
end

local function civic(x: number, z: number, width: number, facing: number, color: Vec, name: string)
	local front = z + facing * 17
	add("Escalon", { width + 6, 1, 42 }, { x, 0.5, z }, STONE, "Marble")
	add("Edificio", { width, 24, 34 }, { x, 13, z }, color)
	gable(x, 25, z, width + 4, 9, 38, { 130, 132, 140 })
	for i = 0, 5 do
		column("Columna", 2.4, 20, x - width * 0.4 + i * width * 0.16, 11, front + facing * 2, WHITE, "Marble")
	end
	add("Friso", { width, 4, 5 }, { x, 23, front + facing * 2 }, WHITE, "Marble")
	board("Nombre", { width * 0.7, 3.4, 0.4 }, { x, 23, front + facing * 4.7 }, name, { if facing == 1 then "Back" else "Front" })
	add("Puerta", { 8, 11, 0.4 }, { x, 6.5, front + facing * 0.2 }, DARK, "Wood")
end

-- Lotes libres: el espacio para todo lo que se vaya a construir.
local lotCount = 0
local function lots(x1: number, z1: number, x2: number, z2: number)
	local previous = group
	group = "Lotes libres"
	local size, gap = 64, 14
	local columns, rows = (x2 - x1 + gap) // (size + gap), (z2 - z1 + gap) // (size + gap)
	for column_ = 0, columns - 1 do
		for row = 0, rows - 1 do
			lotCount += 1
			local x = x1 + size / 2 + column_ * (size + gap)
			local z = z1 + size / 2 + row * (size + gap)
			add("Lote", { size, 0.12, size }, { x, 0.06, z }, { 158, 142, 106 }, "Ground")
			if lotCount % 4 == 1 then
				add("Estaca", { 0.6, 5, 0.6 }, { x - 24, 2.5, z - 24 }, WOOD, "Wood").collide = false
				local sign = add("EnVenta", { 12, 4, 0.4 }, { x - 24, 6, z - 24 }, WHITE)
				sign.collide = false
				sign.sign = "LOTE LIBRE"
				sign.faces = { "Front", "Back" }
			end
		end
	end
	group = previous
end

-- Calles -----------------------------------------------------------------------
local HORIZONTAL = {
	{ at = -560, from = -1152, to = 772, half = 12, walk = 8 },
	{ at = -230, from = -1152, to = 772, half = 12, walk = 8 },
	{ at = 0, from = -748, to = 748, half = 14, walk = 26 }, -- avenida principal
	{ at = 230, from = -1152, to = 772, half = 12, walk = 8 },
	{ at = 560, from = -1152, to = 772, half = 12, walk = 8 },
}
local VERTICAL = { -1140, -760, -320, 320, 760 }

local function segments(from: number, to: number, cuts: { { number } }): { { number } }
	local out = {}
	local at = from
	for _, cut in cuts do
		if cut[2] > from and cut[1] < to then
			if cut[1] > at then
				table.insert(out, { at, math.min(cut[1], to) })
			end
			at = math.max(at, cut[2])
		end
	end
	if to > at then
		table.insert(out, { at, to })
	end
	return out
end

local function nearCrossing(x: number, margin: number): boolean
	for _, road in VERTICAL do
		if math.abs(x - road) < margin then
			return true
		end
	end
	return false
end

local function streets()
	group = "Calles"
	local verticalCuts, horizontalCuts = {}, {}
	for _, x in VERTICAL do
		table.insert(verticalCuts, { x - 12, x + 12 })
	end
	for _, road in HORIZONTAL do
		table.insert(horizontalCuts, { road.at - road.half, road.at + road.half })
	end

	for _, road in HORIZONTAL do
		add("Calle", { road.to - road.from, 0.2, road.half * 2 }, { (road.from + road.to) / 2, 0.1, road.at }, ASPHALT, "Asphalt")
		for _, side in { -1, 1 } do
			local z = road.at + side * (road.half + road.walk / 2)
			for _, part in segments(road.from, road.to, verticalCuts) do
				add("Vereda", { part[2] - part[1], 0.5, road.walk }, { (part[1] + part[2]) / 2, 0.25, z }, SIDEWALK, "Concrete")
			end
		end
		for x = road.from + 20, road.to - 20, 44 do
			if not nearCrossing(x, 22) then
				add("Linea", { 10, 0.05, 0.7 }, { x, 0.28, road.at }, LINE).collide = false
			end
		end
		if road.at ~= 0 then
			for x = road.from + 60, road.to - 60, 104 do
				if not nearCrossing(x, 30) then
					lamp(x, road.at + road.half + 1.5)
				end
			end
		end
	end

	for _, x in VERTICAL do
		add("Calle", { 24, 0.24, 1144 }, { x, 0.12, 0 }, ASPHALT, "Asphalt")
		for _, side in { -1, 1 } do
			for _, part in segments(-572, 572, horizontalCuts) do
				add("Vereda", { 8, 0.48, part[2] - part[1] }, { x + side * 16, 0.24, (part[1] + part[2]) / 2 }, SIDEWALK, "Concrete")
			end
		end
		for z = -520, 520, 44 do
			if math.abs(math.abs(z) - 560) > 22 and math.abs(math.abs(z) - 230) > 22 and math.abs(z) > 22 then
				add("Linea", { 0.7, 0.05, 10 }, { x, 0.3, z }, LINE).collide = false
			end
		end
	end

	for _, x in { -340, -300, -150, 0, 150, 300, 340 } do
		for z = -11, 11, 4 do
			add("Cebra", { 6, 0.08, 2 }, { x, 0.25, z }, LINE).collide = false
		end
	end

	-- paseo de la avenida: arboles, faroles y bancos
	for _, side in { -1, 1 } do
		for x = -736, 736, 64 do
			if not nearCrossing(x, 24) then
				tree(x, side * 20, 7)
			end
			if not nearCrossing(x + 32, 24) then
				lamp(x + 32, side * 19)
			end
		end
		for x = -704, 704, 128 do
			if not nearCrossing(x, 30) then
				bench(x + 14, side * 37, false)
			end
		end
	end
end

-- Barrio Viejo: las parcelas en el medio y las casas detras ---------------------
local function oldTown()
	group = "Barrio Viejo"
	local names: { [number]: string } = { [2] = "Almacén Don Pepe", [5] = "Lo de Doña Rosa", [9] = "Club del Barrio", [12] = "Taller de Tito" }
	local index = 0
	for _, side in { -1, 1 } do
		for i = 0, 12 do
			index += 1
			local x = -270 + i * 45
			house(x, side * 180, random(24, 30), random(14, 22), -side, paint(index), roofColor(index), names[index % 13])
			if i < 12 then
				tree(x + 22.5, side * 181, 5)
			end
		end
	end
	for _, x in { -303, 303 } do
		for _, z in { -17, 17 } do
			add("Pilar", { 3, 20, 3 }, { x, 10, z }, STONE, "Brick")
		end
		board("Arco", { 2, 6, 40 }, { x, 23, 0 }, "BARRIO VIEJO", { "Left", "Right" })
	end
end

-- Centro -------------------------------------------------------------------------
local function downtown()
	group = "Centro"
	add("Plaza", { 180, 0.14, 130 }, { 0, 0.07, 355 }, { 205, 196, 180 }, "Cobblestone")
	column("Fuente", 30, 2, 0, 1.2, 335, STONE, "Marble")
	column("Agua", 27, 0.4, 0, 2.4, 335, WATER, "Glass")
	column("Pilar", 4, 7, 0, 5.8, 335, WHITE, "Marble")
	column("Plato", 10, 0.8, 0, 9.7, 335, STONE, "Marble")
	ball("Remate", 3, 0, 11.4, 335, GOLD, "Metal")
	-- obelisco original
	add("Base", { 16, 4, 16 }, { 0, 2, 390 }, STONE, "Marble")
	add("Obelisco", { 7, 60, 7 }, { 0, 34, 390 }, WHITE, "Marble")
	gable(0, 64, 390, 7, 7, 7, WHITE)
	-- torre del reloj
	add("Torre", { 14, 40, 14 }, { -66, 20, 385 }, { 214, 184, 140 }, "Brick")
	add("Cornisa", { 17, 2, 17 }, { -66, 41, 385 }, STONE, "Concrete")
	gable(-66, 42, 385, 17, 8, 17, ROOFS[1])
	board("Reloj", { 10, 10, 0.5 }, { -66, 32, 377.75 }, "12:00", { "Front" }, WHITE)
	board("Nombre", { 13, 4, 0.5 }, { -66, 22, 377.75 }, "Puerto Imperio", { "Front" })
	for _, x in { -80, 80 } do
		for z = 300, 420, 40 do
			if not (x < 0 and z == 380) then
				tree(x, z, 10)
			end
		end
		bench(x * 0.35, 335, true)
		lamp(x * 0.5, 300)
		lamp(x * 0.5, 410)
	end

	civic(0, 470, 100, -1, { 228, 214, 184 }, "MUNICIPALIDAD")
	civic(-140, 470, 70, -1, { 206, 210, 220 }, "BANCO DEL PUERTO")
	civic(140, 470, 70, -1, { 222, 196, 160 }, "MUSEO")
	house(-240, 470, 50, 22, -1, paint(3), roofColor(3), "Correo")
	house(240, 470, 50, 22, -1, paint(6), roofColor(2), "Biblioteca")
	house(-220, 305, 60, 22, -1, { 150, 170, 210 }, roofColor(3), "Comisaría")
	house(220, 305, 60, 22, -1, { 215, 90, 70 }, roofColor(1), "Bomberos")
	house(-140, 305, 44, 30, -1, { 235, 238, 240 }, { 200, 70, 70 }, "Hospital")
	house(140, 305, 44, 22, -1, { 240, 200, 110 }, roofColor(4), "Escuela")
	house(-230, 390, 56, 14, -1, paint(8), roofColor(5), "Terminal de Ómnibus")
	house(230, 390, 56, 14, -1, paint(7), roofColor(2), "Estación Central")
	for x = -260, 260, 65 do
		tree(x, 515, 9)
	end
	gateway(40, 256, "CENTRO", true)
end

-- La Peatonal --------------------------------------------------------------------
local function mall()
	group = "La Peatonal"
	local south = { "Moda Lola", "Juguetes Pipo", "Electrónica Volt", "Joyería Brillo", "Muebles Roble", "Zapatos Andar", "Mascotas Pelusa" }
	local north = { "Librería Sol", "Peluquería Corte", "Perfumes Flor", "Deportes Gol", "Relojería Tic", "Bazar Mimí", "Cómics Kapow" }
	for _, side in { -1, 1 } do
		local names = if side == -1 then south else north
		add("Paseo", { 392, 0.14, 19 }, { -544, 0.07, side * 49.5 }, { 196, 160, 140 }, "Brick")
		for i, name in names do
			local x = -712 + (i - 1) * 56
			shop(x, side * 72, -side, paint(i + (if side == 1 then 3 else 0)), name)
		end
		for x = -684, -404, 56 do
			lamp(x, side * 50)
		end
		for x = -720, -360, 40 do
			tree(x, side * 100, 7)
		end
	end
	lots(-730, -195, -345, -125)
	lots(-730, 125, -345, 195)
	gateway(-380, 0, "LA PEATONAL", false)
end

-- Paseo Gastronomico ---------------------------------------------------------------
local function terrace(x: number, z: number, color: Vec)
	column("Pie", 0.6, 3, x, 1.5, z, DARK, "Metal")
	column("Mesa", 4.5, 0.4, x, 3.2, z, WHITE)
	column("Mastil", 0.3, 5, x, 5.9, z, DARK, "Metal").collide = false
	column("Sombrilla", 9, 0.6, x, 8.5, z, color, "Fabric")
end

local function foodWalk()
	group = "Paseo Gastronómico"
	local south = { "Parrilla El Fogón", "Pizzería Nonna", "Sushi Koi", "Café Luna", "Tacos Loco", "Pastas Doña Ana", "Bodegón Central" }
	local north = { "Burger Max", "Empanadas Rita", "Helados Polar", "Wok Dragón", "Churros Lola", "Mariscos Ancla", "Vegano Brote" }
	for _, side in { -1, 1 } do
		local names = if side == -1 then south else north
		add("Deck", { 392, 0.14, 26 }, { 544, 0.07, side * 54 }, { 170, 130, 90 }, "WoodPlanks")
		for i, name in names do
			local x = 376 + (i - 1) * 56
			shop(x, side * 82, -side, paint(i + (if side == 1 then 5 else 2)), name)
			terrace(x - 13, side * 55, roofColor(i))
			terrace(x + 7, side * 55, paint(i))
		end
		for x = 404, 684, 56 do
			lamp(x, side * 46)
		end
		for x = 360, 720, 40 do
			tree(x, side * 108, 7)
		end
	end
	lots(345, -195, 740, -125)
	lots(345, 125, 740, 195)
	gateway(380, 0, "PASEO GASTRONÓMICO", false)
end

-- Campo Sur ------------------------------------------------------------------------
local function barn(x: number, z: number)
	add("Granero", { 46, 18, 30 }, { x, 9, z }, { 176, 60, 48 }, "WoodPlanks")
	gable(x, 18, z, 49, 12, 34, { 90, 50, 44 })
	add("Porton", { 14, 12, 0.5 }, { x, 6, z + 15.25 }, WHITE, "Wood")
end

local function farm()
	group = "Campo Sur"
	for field = 0, 1 do
		for i = 0, 10 do
			local color = if (i + field) % 2 == 0 then { 120, 170, 70 } else { 214, 182, 80 }
			add("Surco", { 150, 0.5, 8 }, { -650, 0.25, -270 - field * 140 - i * 11 }, color, "Grass")
		end
	end
	for _, z in { -262, -394, -402, -534 } do
		add("Alambrado", { 156, 2, 0.5 }, { -650, 1.5, z }, WOOD, "Wood")
	end
	barn(-480, -310)
	barn(-480, -385)
	barn(-480, -460)
	for i = 0, 3 do
		local z = -300 - i * 34
		column("Silo", 16, 38, -405, 19, z, { 200, 204, 210 }, "Metal")
		ball("Tapa", 16, -405, 38, z, { 170, 60, 50 }, "Metal")
	end
	column("Molino", 10, 40, -700, 20, -520, WHITE, "Concrete")
	for _, turn in { 45, 135 } do
		local blade = add("Aspa", { 40, 4, 0.6 }, { -700, 38, -514.5 }, WOOD, "Wood")
		blade.rot = { 0, 0, turn }
		blade.collide = false
	end
	house(-430, -515, 40, 14, 1, paint(2), roofColor(1), "Chacra La Fe")
	for i = 0, 11 do
		ball("Fardo", 6, -545 + (i % 3) * 7, 3, -490 - (i // 3) * 12, { 222, 188, 100 }, "Grass")
	end
	for z = -270, -530, -52 do
		tree(-735, z, 9)
		tree(-560, z, 8)
	end
	gateway(-400, -250, "CAMPO SUR", true)
end

-- Bosque y Sierra --------------------------------------------------------------------
local function mountain(x: number, z: number, base: number, layers: number)
	local step = base / (layers + 1)
	for i = 0, layers - 1 do
		local snow = i >= layers - 2
		column(
			if snow then "Nieve" else "Roca",
			base - step * i,
			14,
			x,
			7 + i * 13.5,
			z,
			if snow then { 238, 242, 248 } else { 116 + i * 5, 110 + i * 5, 102 + i * 5 },
			if snow then "Sand" else "Slate"
		)
	end
end

local function forest()
	group = "Bosque y Sierra"
	mountain(-640, 445, 180, 7)
	mountain(-465, 488, 92, 4)
	column("Lago", 96, 0.5, -455, 0.3, 335, WATER, "Glass")
	column("Orilla", 108, 0.3, -455, 0.15, 335, SAND, "Sand")
	local fall = add("Cascada", { 3, 54, 14 }, { -556, 27, 420 }, { 150, 210, 250 }, "Glass")
	fall.transparency = 0.25
	fall.collide = false
	add("Muelle", { 30, 0.8, 8 }, { -420, 0.9, 335 }, WOOD, "WoodPlanks")
	house(-560, 280, 34, 13, 1, { 150, 104, 70 }, { 80, 112, 66 }, "Camping")

	local function free(x: number, z: number): boolean
		local function away(cx: number, cz: number, radius: number): boolean
			return (x - cx) ^ 2 + (z - cz) ^ 2 > radius ^ 2
		end
		return away(-640, 445, 98) and away(-465, 488, 54) and away(-455, 335, 62) and away(-560, 280, 34) and away(-360, 260, 34)
	end
	local planted = 0
	for _ = 1, 400 do
		if planted >= 90 then
			break
		end
		local x, z = random(-736, -348), random(256, 538)
		if free(x, z) then
			planted += 1
			pine(x, z, random(8, 13) / 10)
		end
	end
	gateway(-400, 252, "BOSQUE Y SIERRA", true)
end

-- Ciudad Diversion ---------------------------------------------------------------------
local function ferrisWheel(x: number, z: number)
	local radius, height = 50, 64
	for i = 0, 11 do
		local degrees = i * 30
		local cos, sin = math.cos(math.rad(degrees)), math.sin(math.rad(degrees))
		local spoke = add("Rayo", { radius, 0.8, 0.8 }, { x + cos * radius / 2, height + sin * radius / 2, z }, WHITE, "Metal")
		spoke.rot = { 0, 0, degrees }
		local mid = math.rad(degrees + 15)
		local rim = radius * math.cos(math.rad(15))
		local edge = add("Aro", { 26, 1.4, 1.4 }, { x + math.cos(mid) * rim, height + math.sin(mid) * rim, z }, RED, "Metal")
		edge.rot = { 0, 0, degrees + 105 }
		add("Cabina", { 8, 7, 8 }, { x + cos * radius, height + sin * radius - 3, z }, paint(i + 1))
	end
	ball("Eje", 7, x, height, z, GOLD, "Metal")
	for _, dz in { -6, 6 } do
		for _, side in { -1, 1 } do
			local leg = add("Pata", { 68, 2.4, 2.4 }, { x + side * 11, height / 2, z + dz }, DARK, "Metal")
			leg.rot = { 0, 0, if side == -1 then 71 else 109 }
		end
	end
end

local function carousel(x: number, z: number)
	column("Plataforma", 44, 2, x, 1, z, { 180, 80, 110 }, "WoodPlanks")
	column("Eje", 4, 18, x, 11, z, GOLD, "Metal")
	column("Toldo", 50, 2, x, 20, z, RED, "Fabric")
	column("Toldo", 34, 4, x, 23, z, WHITE, "Fabric")
	column("Toldo", 18, 4, x, 27, z, RED, "Fabric")
	ball("Punta", 5, x, 31, z, GOLD, "Neon")
	for i = 0, 7 do
		local angle = i * math.pi / 4
		local px, pz = x + math.cos(angle) * 16, z + math.sin(angle) * 16
		column("Barra", 0.6, 17, px, 10.5, pz, GOLD, "Metal")
		add("Caballito", { 5, 3, 2 }, { px, 6, pz }, paint(i + 1)).rot = { 0, math.floor(-i * 45 - 90), 0 }
	end
end

local function stadium(x: number, z: number, a: number, b: number)
	add("Cancha", { a * 1.35, 0.3, b * 1.25 }, { x, 0.15, z }, { 80, 160, 70 }, "Grass")
	add("Medio", { 1, 0.06, b * 1.25 }, { x, 0.34, z }, LINE).collide = false
	column("Circulo", 16, 0.05, x, 0.33, z, LINE).collide = false
	for _, side in { -1, 1 } do
		local gx = x + side * a * 0.64
		for _, dz in { -9, 9 } do
			add("Palo", { 0.8, 9, 0.8 }, { gx, 4.5, z + dz }, WHITE, "Metal")
		end
		add("Travesanio", { 0.8, 0.8, 18.8 }, { gx, 9.2, z }, WHITE, "Metal")
	end
	for i = 0, 23 do
		if i ~= 6 then -- la entrada
			local t = i * math.pi * 2 / 24
			local tx, tz = -a * math.sin(t), b * math.cos(t)
			local turn = math.deg(math.atan2(-tz, tx))
			local length = math.sqrt(tx * tx + tz * tz) * math.pi * 2 / 24 + 1.5
			local stand = add("Tribuna", { length, 12, 9 }, { x + math.cos(t) * a, 6, z + math.sin(t) * b }, if i % 2 == 0 then BLUE else WHITE, "Concrete")
			stand.rot = { 0, turn, 0 }
		end
	end
	for _, dx in { -1, 1 } do
		for _, dz in { -1, 1 } do
			column("Torre", 2, 40, x + dx * a * 0.9, 20, z + dz * b * 0.9, DARK, "Metal")
			add("Reflector", { 8, 4, 2 }, { x + dx * a * 0.9, 41, z + dz * b * 0.9 }, { 255, 250, 220 }, "Neon")
		end
	end
end

local function funCity()
	group = "Ciudad Diversión"
	add("Piso", { 590, 0.1, 300 }, { 0, 0.05, -395 }, { 98, 82, 128 }, "Concrete")
	ferrisWheel(-170, -445)
	carousel(0, -370)
	stadium(165, -440, 80, 55)
	house(195, -295, 74, 26, 1, { 70, 50, 110 }, { 200, 60, 120 }, "CINE PUERTO")
	house(100, -295, 50, 18, 1, { 240, 120, 170 }, roofColor(5), "Arcade Neón")
	for i = 0, 23 do
		local t = i * math.pi * 2 / 24
		column("Goma", 6, 3, -185 + math.cos(t) * 60, 1.5, -312 + math.sin(t) * 28, if i % 2 == 0 then RED else WHITE)
	end
	for i = 0, 2 do
		add("Karting", { 7, 2, 4 }, { -215 + i * 26, 1.4, -288 }, paint(i + 2))
	end
	for x = -260, 260, 65 do
		lamp(x, -510)
		ball("Globo", 5, x + 20, 17, -258, paint(x // 65 + 6)).collide = false
		column("Hilo", 0.3, 15, x + 20, 7.5, -258, WHITE).collide = false
	end
	gateway(0, -274, "CIUDAD DIVERSIÓN", true)
end

-- Polo Industrial ------------------------------------------------------------------------
local function factory(x: number, z: number, color: Vec, name: string)
	add("Nave", { 110, 24, 58 }, { x, 12, z }, color, "Concrete")
	for i = -1, 1 do
		wedge("Diente", { 58, 10, 36 }, { x + i * 36.5, 29, z }, { 96, 100, 112 }, 90, "Metal")
	end
	board("Cartel", { 60, 7, 0.6 }, { x, 15, z + 29.3 }, name, { "Back" })
	add("Porton", { 16, 11, 0.5 }, { x - 40, 5.5, z + 29.25 }, DARK, "Metal")
	for _, dx in { 30, 45 } do
		column("Chimenea", 8, 58, x + dx, 29, z - 38, { 180, 100, 80 }, "Brick")
		column("Banda", 8.6, 5, x + dx, 52, z - 38, WHITE)
		for i = 1, 3 do
			local smoke = ball("Humo", 7 + i * 3, x + dx + i * 4, 58 + i * 9, z - 38, { 220, 222, 228 })
			smoke.transparency = 0.45
			smoke.collide = false
		end
	end
end

local function truck(x: number, z: number, color: Vec)
	add("Cabina", { 9, 9, 7 }, { x, 6, z }, color)
	add("Acoplado", { 10, 11, 22 }, { x, 7, z - 15.5 }, WHITE, "Metal")
	for _, dx in { -4.5, 4.5 } do
		for _, dz in { 1, -8, -23 } do
			local wheel = add("Rueda", { 1.4, 3.4, 3.4 }, { x + dx, 1.7, z + dz }, { 30, 30, 34 })
			wheel.shape = "Cylinder"
		end
	end
end

local function industrial()
	group = "Polo Industrial"
	add("Playon", { 400, 0.1, 290 }, { 540, 0.05, -395 }, { 150, 146, 140 }, "Concrete")
	factory(455, -335, { 190, 170, 150 }, "ALIMENTOS DEL PUERTO")
	factory(640, -335, { 150, 165, 185 }, "TEXTIL IMPERIO")
	factory(640, -475, { 176, 160, 130 }, "FÁBRICA DE MUEBLES")
	for i = 0, 1 do
		for j = 0, 1 do
			column("Tanque", 24, 26, 400 + i * 34, 13, -455 - j * 40, { 206, 210, 216 }, "Metal")
		end
	end
	for i = 0, 3 do
		truck(485 + i * 20, -490, paint(i + 3))
	end
	for x = 360, 740, 95 do
		lamp(x, -265)
	end
	gateway(420, -252, "POLO INDUSTRIAL", true)
end

-- Playa Grande -------------------------------------------------------------------------
local function hotel(x: number, z: number, height: number, color: Vec, name: string)
	add("Hotel", { 70, height, 30 }, { x, height / 2, z }, color)
	for y = 10, height - 6, 10 do
		add("Balcon", { 72, 1, 34 }, { x, y, z }, WHITE, "Concrete")
		add("Vidrios", { 70.4, 5, 30.4 }, { x, y + 4, z }, GLASS, "Glass")
	end
	add("Terraza", { 74, 2, 34 }, { x, height + 1, z }, WHITE, "Concrete")
	board("Cartel", { 46, 6, 0.6 }, { x, height + 6, z + 15 }, name, { "Back", "Front" })
end

local function beach()
	group = "Playa Grande"
	add("Arena", { 780, 0.14, 252 }, { 390, 0.07, -706 }, SAND, "Sand")
	add("Orilla", { 780, 0.3, 68 }, { 390, 0.15, -866 }, WATER, "Glass")
	hotel(80, -640, 56, { 244, 160, 130 }, "HOTEL CORAL")
	hotel(220, -640, 72, { 250, 224, 150 }, "GRAN RESORT")
	hotel(520, -640, 64, { 150, 214, 214 }, "HOTEL MAREA")
	hotel(670, -640, 48, { 214, 170, 224 }, "HOSTEL SOL")
	for i = 0, 19 do
		local x = 30 + i * 37 + random(-6, 6)
		palm(x, random(-712, -680))
	end
	for i = 0, 17 do
		local x, z = 45 + i * 40, random(-800, -745)
		column("Mastil", 0.4, 7, x, 3.5, z, WHITE).collide = false
		column("Sombrilla", 10, 0.7, x, 7.3, z, paint(i + 1), "Fabric")
		add("Toalla", { 4, 0.15, 8 }, { x + 7, 0.3, z }, paint(i + 4), "Fabric").collide = false
	end
	for _, x in { 140, 400, 650 } do
		for _, dx in { -3, 3 } do
			add("Pata", { 0.8, 10, 0.8 }, { x + dx, 5, -815 }, WOOD, "Wood")
		end
		add("Casilla", { 9, 6, 8 }, { x, 13, -815 }, RED)
		add("TechoCasilla", { 11, 1, 10 }, { x, 16.5, -815 }, WHITE)
	end
	house(310, -640, 40, 14, 1, { 120, 200, 220 }, roofColor(1), "Surf y Kayak")
	house(420, -640, 44, 30, 1, { 90, 170, 200 }, roofColor(3), "ACUARIO")
	gateway(360, -580, "PLAYA GRANDE", true)
end

-- Distrito Financiero ----------------------------------------------------------------------
local function finance()
	group = "Distrito Financiero"
	add("Piso", { 590, 0.1, 300 }, { 0, 0.05, 725 }, { 176, 180, 190 }, "Concrete")
	tower(-200, 660, 52, 110, { 110, 170, 220 }, "BANCO IMPERIO")
	tower(-75, 655, 50, 150, { 140, 200, 200 }, nil)
	tower(75, 660, 54, 96, { 190, 160, 230 }, "CANAL 8")
	tower(200, 655, 50, 132, { 120, 150, 210 }, nil)
	tower(-200, 790, 50, 90, { 220, 190, 120 }, "SEGUROS")
	tower(-75, 800, 54, 124, { 110, 180, 235 }, nil)
	tower(75, 795, 50, 170, { 150, 190, 230 }, "TORRE IMPERIO")
	tower(200, 800, 52, 104, { 130, 210, 180 }, "ESTUDIO")
	column("Antena", 2, 30, 75, 122, 660, DARK, "Metal")
	ball("Luz", 4, 75, 138, 660, RED, "Neon")
	for x = -250, 250, 50 do
		tree(x, 725, 9)
		lamp(x + 25, 735)
		bench(x, 710, false)
	end
	gateway(0, 612, "DISTRITO FINANCIERO", true)
end

-- Aeropuerto ---------------------------------------------------------------------------------
local function plane(x: number, z: number, color: Vec)
	local body = add("Fuselaje", { 48, 10, 10 }, { x, 9, z }, WHITE, "Metal")
	body.shape = "Cylinder"
	ball("Nariz", 10, x + 24, 9, z, WHITE, "Metal")
	add("Franja", { 44, 1.4, 10.4 }, { x, 9, z }, color)
	add("Alas", { 11, 1, 54 }, { x, 8, z }, { 210, 214, 220 }, "Metal")
	add("Timon", { 7, 12, 1 }, { x - 22, 18, z }, color)
	add("Estabilizador", { 6, 0.8, 20 }, { x - 22, 11, z }, { 210, 214, 220 }, "Metal")
	for _, dz in { -13, 13 } do
		local engine = add("Turbina", { 10, 4, 4 }, { x + 2, 5.5, z + dz }, DARK, "Metal")
		engine.shape = "Cylinder"
		column("Rueda", 2.4, 4, x - 2, 2, z + dz * 0.3, { 30, 30, 34 })
	end
	column("Rueda", 2.4, 4, x + 18, 2, z, { 30, 30, 34 })
end

local function airport()
	group = "Aeropuerto"
	add("Playon", { 404, 0.1, 290 }, { 543, 0.05, 728 }, { 160, 162, 166 }, "Concrete")
	add("Pista", { 404, 0.16, 62 }, { 543, 0.08, 825 }, { 52, 54, 60 }, "Asphalt")
	for x = 360, 730, 34 do
		add("Marca", { 16, 0.05, 1.6 }, { x, 0.2, 825 }, LINE).collide = false
	end
	for x = 355, 735, 38 do
		for _, z in { 792, 858 } do
			ball("Baliza", 1.4, x, 0.8, z, YELLOW, "Neon").collide = false
		end
	end
	add("Terminal", { 150, 22, 42 }, { 500, 11, 640 }, { 225, 230, 238 })
	add("Vidrios", { 150.4, 12, 42.4 }, { 500, 11, 640 }, GLASS, "Glass")
	add("TechoTerminal", { 158, 2, 50 }, { 500, 23, 640 }, { 90, 110, 150 }, "Metal")
	board("Cartel", { 70, 7, 0.6 }, { 500, 28, 619 }, "AEROPUERTO INTERNACIONAL", { "Front" })
	column("TorreControl", 14, 52, 705, 26, 650, STONE, "Concrete")
	column("Cabina", 28, 11, 705, 57.5, 650, GLASS, "Glass")
	column("TechoTorre", 32, 2, 705, 64, 650, DARK, "Metal")
	ball("Radar", 7, 705, 68.5, 650, RED, "Neon")
	for _, x in { 420, 540 } do
		add("Hangar", { 80, 20, 40 }, { x, 10, 702 }, { 150, 156, 168 }, "Metal")
		gable(x, 20, 702, 82, 12, 44, { 110, 116, 130 })
		add("Porton", { 50, 15, 0.5 }, { x, 7.5, 722.25 }, DARK, "Metal")
	end
	plane(450, 757, BLUE)
	plane(640, 757, RED)
	plane(560, 825, YELLOW)
	gateway(400, 596, "AEROPUERTO", true)
end

-- El Puerto -----------------------------------------------------------------------------------
local function crane(x: number, z: number)
	for _, dx in { -8, 8 } do
		for _, dz in { -8, 8 } do
			add("Pata", { 2, 44, 2 }, { x + dx, 23, z + dz }, YELLOW, "Metal")
		end
	end
	add("Viga", { 20, 3, 20 }, { x, 46, z }, YELLOW, "Metal")
	add("Brazo", { 70, 3, 4 }, { x + 30, 49, z }, YELLOW, "Metal")
	add("Casilla", { 8, 7, 8 }, { x - 2, 51, z }, WHITE)
	column("Cable", 0.4, 22, x + 52, 36.5, z, DARK).collide = false
	add("Gancho", { 9, 5, 5 }, { x + 52, 23, z }, RED, "Metal").collide = false
end

local function harbor()
	group = "El Puerto"
	add("Mar", { 580, 0.3, 1800 }, { 1110, 0.15, 0 }, WATER, "Glass")
	add("Darsena", { 160, 1.2, 180 }, { 900, 0.6, -130 }, { 150, 146, 140 }, "Concrete")
	local colors = { { 70, 130, 180 }, { 220, 140, 50 }, { 80, 150, 100 }, { 170, 80, 140 }, { 190, 60, 55 } }
	for row = 0, 2 do
		for i = 0, 3 do
			local z = -195 + i * 36
			local height = (row + i) % 3
			for level = 0, height do
				add("Contenedor", { 14, 7, 30 }, { 838 + row * 20, 4.7 + level * 7, z }, colors[(row + i + level) % #colors + 1], "Metal")
			end
		end
	end
	crane(950, -180)
	crane(950, -80)
	-- carguero
	add("Casco", { 54, 16, 170 }, { 1040, 8, -130 }, { 150, 50, 50 }, "Metal")
	add("Cubierta", { 56, 1, 174 }, { 1040, 16.5, -130 }, WOOD, "WoodPlanks")
	add("Puente", { 34, 18, 24 }, { 1040, 26, -195 }, WHITE)
	column("Chimenea", 9, 14, 1040, 42, -195, RED, "Metal")
	for i = 0, 2 do
		for _, dx in { -14, 0, 14 } do
			add("Carga", { 12, 8, 30 }, { 1040 + dx, 21, -140 + i * 34 }, colors[(i + dx // 14 + 1) % #colors + 1], "Metal")
		end
	end
	-- faro
	column("Islote", 44, 3, 1180, 1.5, -400, STONE, "Slate")
	for i = 0, 5 do
		column("Faro", 14 - i, 9, 1180, 7.5 + i * 9, -400, if i % 2 == 0 then RED else WHITE)
	end
	column("Linterna", 8, 6, 1180, 60, -400, { 255, 230, 140 }, "Neon")
	column("Gorro", 11, 2, 1180, 64, -400, DARK, "Metal")
	house(800, -390, 40, 18, -1, paint(7), roofColor(3), "Aduana")
	gateway(800, -80, "EL PUERTO", true)
end

-- Costanera -------------------------------------------------------------------------------------
local function waterfront()
	group = "Costanera"
	add("Rambla", { 36, 0.5, 582 }, { 800, 0.25, 251 }, { 200, 170, 130 }, "WoodPlanks")
	add("Bicisenda", { 8, 0.05, 582 }, { 794, 0.54, 251 }, { 200, 80, 70 }).collide = false
	for z = -10, 530, 60 do
		lamp(785, z)
		bench(814, z + 30, true)
		palm(814, z)
	end
	local trucks = { "Pochoclos", "Choripán", "Licuados", "Wafles" }
	for i, name in trucks do
		local z = -20 + i * 100 + (if i > 2 then 40 else 0)
		add("FoodTruck", { 7, 8, 16 }, { 808, 6, z }, paint(i + 1))
		board("Carta", { 0.4, 3, 12 }, { 804.3, 8, z }, name, { "Left" })
		add("Toldito", { 3, 0.4, 14 }, { 803, 10.4, z }, WHITE, "Fabric")
		for _, dz in { -5, 5 } do
			local wheel = add("Rueda", { 7.6, 2.6, 2.6 }, { 808, 1.8, z + dz }, { 30, 30, 34 })
			wheel.shape = "Cylinder"
		end
	end
	add("Muelle", { 90, 0.8, 16 }, { 864, 1, 120 }, WOOD, "WoodPlanks")
	for x = 830, 900, 14 do
		for _, z in { 113, 127 } do
			column("Pilote", 1.8, 2.4, x, 0.7, z, TRUNK, "Wood")
		end
	end
	add("Ferry", { 60, 7, 24 }, { 935, 3.8, 145 }, WHITE, "Metal")
	add("Cabina", { 34, 8, 18 }, { 928, 11.3, 145 }, BLUE)
	gateway(800, 220, "COSTANERA", true)
end

-- Islas y Base Espacial -------------------------------------------------------------------------
local function space()
	group = "Islas y Base Espacial"
	column("Isla", 260, 2, 1060, 0, 660, SAND, "Sand")
	column("Cesped", 200, 0.3, 1075, 1.1, 670, { 100, 160, 90 }, "Grass")
	add("Puente", { 140, 1, 28 }, { 880, 0.5, 620 }, STONE, "Concrete")
	for x = 815, 945, 26 do
		for _, z in { 607, 633 } do
			add("Baranda", { 1, 4, 1 }, { x, 3, z }, WHITE, "Metal")
		end
	end
	-- cohete
	column("PlataformaLanzamiento", 56, 3, 1110, 2.5, 700, { 90, 92, 100 }, "Concrete")
	column("Cohete", 20, 70, 1110, 39, 700, WHITE, "Metal")
	column("Banda", 20.6, 6, 1110, 52, 700, RED)
	column("Banda", 20.6, 6, 1110, 22, 700, RED)
	column("Ojiva", 14, 10, 1110, 79, 700, RED, "Metal")
	column("Ojiva", 8, 8, 1110, 88, 700, RED, "Metal")
	ball("Punta", 7, 1110, 93, 700, WHITE, "Metal")
	for i, turn in { 0, 90, 180, 270 } do
		local dx, dz = if i == 2 then 13 elseif i == 4 then -13 else 0, if i == 1 then -13 elseif i == 3 then 13 else 0
		wedge("Aleta", { 1.6, 18, 7 }, { 1110 + dx, 13, 700 + dz }, RED, turn, "Metal")
	end
	add("TorreLanzamiento", { 5, 88, 5 }, { 1082, 45, 700 }, { 200, 90, 50 }, "Metal")
	for y = 20, 80, 20 do
		add("Brazo", { 20, 1.4, 2 }, { 1090, y, 700 }, { 200, 90, 50 }, "Metal")
	end
	ball("Domo", 56, 1030, 2, 730, { 200, 220, 240 }, "Glass")
	board("Cartel", { 50, 8, 1 }, { 1030, 38, 730 }, "BASE ESPACIAL", { "Front", "Back" })
	for _, dx in { -20, 20 } do
		add("Poste", { 1.5, 34, 1.5 }, { 1030 + dx, 17, 730 }, DARK, "Metal")
	end
	for i = 0, 9 do
		local t = i * math.pi / 5 + 0.3
		palm(1060 + math.cos(t) * 118, 660 + math.sin(t) * 118)
	end
	-- isla privada, todavia en venta
	column("IslaPrivada", 170, 2, 1240, 0, 220, SAND, "Sand")
	column("Cesped", 120, 0.3, 1240, 1.1, 220, { 100, 160, 90 }, "Grass")
	board("Cartel", { 30, 8, 1 }, { 1240, 10, 220 }, "ISLA EN VENTA", { "Front", "Back" })
	for i = 0, 5 do
		local t = i * math.pi / 3
		palm(1240 + math.cos(t) * 68, 220 + math.sin(t) * 68)
	end
end

-- Terrenos libres de las afueras, bordes y verde -------------------------------------------------
local function outskirts()
	lots(-1120, -540, -780, -250)
	lots(-1120, -205, -780, 205)
	lots(-1120, 250, -780, 540)
	lots(-1120, -880, -20, -580)
	lots(-1120, 580, -340, 880)
	lots(345, 250, 740, 540)
end

local function nature()
	group = "Naturaleza"
	for x = -1170, 780, 54 do
		if x < -10 then
			tree(x, -890, random(8, 12))
		end
		tree(x, 890, random(8, 12))
	end
	for z = -860, 860, 54 do
		tree(-1188, z, random(8, 12))
	end
end

local function borders()
	group = "Bordes"
	local HEDGE = { 60, 110, 60 }
	for _, z in { -899, 899 } do
		add("Cerco", { 2020, 5, 2 }, { -190, 2.5, z }, HEDGE, "Grass")
		add("Boyas", { 580, 4, 2 }, { 1110, 2, z }, STONE, "Concrete")
	end
	add("Cerco", { 2, 5, 1796 }, { -1199, 2.5, 0 }, HEDGE, "Grass")
	add("Boyas", { 2, 4, 1796 }, { 1399, 2, 0 }, STONE, "Concrete")
	-- baranda de la costa, abierta en la darsena, el muelle y el puente
	for _, part in segments(-898, 898, { { -220, -40 }, { 110, 130 }, { 606, 634 } }) do
		add("Baranda", { 1.4, 3.6, part[2] - part[1] }, { 819.3, 1.8, (part[1] + part[2]) / 2 }, STONE, "Concrete")
	end
end

streets()
oldTown()
downtown()
mall()
foodWalk()
farm()
forest()
funCity()
industrial()
beach()
finance()
airport()
harbor()
waterfront()
space()
outskirts()
nature()
borders()

return pieces
