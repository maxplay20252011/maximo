--!strict
-- El mundo como datos: cambiar algo aca y correr `lune run tools/world` lo regenera.
-- Datos puros, sin APIs de Roblox. Medidas en studs; el piso esta en y = 0.
-- Las parcelas (x de -124 a 124, z de 25 a 65 a cada lado) las crea el juego: no pisarlas.

export type Vec = { number }
export type Piece = {
	group: string,
	name: string,
	size: Vec,
	pos: Vec,
	color: Vec,
	shape: string?, -- "Block" (default), "Ball", "Cylinder"
	rot: Vec?, -- grados
	material: string?,
	transparency: number?,
	collide: boolean?,
	sign: string?,
	faces: { string }?,
}

local pieces: { Piece } = {}

local function add(piece: Piece)
	table.insert(pieces, piece)
end

local ASPHALT, SIDEWALK, LINE = { 66, 68, 76 }, { 190, 186, 178 }, { 240, 240, 235 }
local WOOD, WHITE, STONE = { 140, 98, 66 }, { 240, 238, 232 }, { 165, 160, 150 }
local GLASS, LEAF, TRUNK = { 150, 200, 235 }, { 70, 150, 70 }, { 110, 78, 50 }
local DARK, GOLD, WATER = { 45, 48, 58 }, { 255, 200, 40 }, { 50, 130, 200 }

local function block(group: string, name: string, size: Vec, pos: Vec, color: Vec, material: string?)
	add({ group = group, name = name, size = size, pos = pos, color = color, material = material })
end

-- Cilindro parado (en Roblox el eje del cilindro es X, por eso se gira).
local function column(group: string, name: string, diameter: number, height: number, pos: Vec, color: Vec, material: string?)
	add({
		group = group,
		name = name,
		shape = "Cylinder",
		size = { height, diameter, diameter },
		pos = pos,
		rot = { 0, 0, 90 },
		color = color,
		material = material,
	})
end

local function ball(group: string, name: string, diameter: number, pos: Vec, color: Vec, material: string?)
	add({
		group = group,
		name = name,
		shape = "Ball",
		size = { diameter, diameter, diameter },
		pos = pos,
		color = color,
		material = material,
	})
end

-- Calles ---------------------------------------------------------------------
local function streets()
	block("Calles", "Principal", { 376, 0.2, 28 }, { -22, 0.1, 0 }, ASPHALT, "Asphalt")
	for _, x in { -150, 150 } do
		block("Calles", "Transversal", { 20, 0.24, 178 }, { x, 0.12, 0 }, ASPHALT, "Asphalt")
	end
	for _, z in { -80, 80 } do
		block("Calles", "Trasera", { 320, 0.22, 18 }, { 0, 0.11, z }, ASPHALT, "Asphalt")
	end
	for _, z in { -19, 19 } do
		block("Calles", "Vereda", { 280, 0.5, 10 }, { 0, 0.25, z }, SIDEWALK, "Concrete")
	end
	for x = -132, 132, 16 do
		block("Calles", "Linea", { 7, 0.05, 0.7 }, { x, 0.23, 0 }, LINE)
	end
	for _, x in { -130, 0, 130 } do
		for z = -11, 11, 4 do
			block("Calles", "Cebra", { 6, 0.08, 2 }, { x, 0.25, z }, LINE)
		end
	end
end

-- Arboles y faroles ----------------------------------------------------------
local function tree(x: number, z: number, size: number)
	column("Naturaleza", "Tronco", size * 0.22, size * 0.9, { x, size * 0.45, z }, TRUNK, "Wood")
	ball("Naturaleza", "Copa", size, { x, size * 1.15, z }, LEAF, "Grass")
end

local function lamp(x: number, z: number)
	column("Calles", "Farol", 0.8, 11, { x, 5.5, z }, DARK, "Metal")
	ball("Calles", "Lampara", 1.8, { x, 11.6, z }, { 255, 236, 170 }, "Neon")
end

local function greenery()
	for _, z in { -20, 20 } do
		for _, x in { -128, -64, 16, 64, 128 } do
			tree(x, z, 7)
		end
		for _, x in { -96, -32, 32, 96 } do
			lamp(x, z * 1.15)
		end
	end
	for _, z in { -68, 68 } do
		for x = -128, 128, 32 do
			tree(x, z, 5)
		end
	end
	-- parque del oeste
	for x = -270, -185, 28 do
		for _, z in { -150, -105, -60, 45, 95, 145 } do
			tree(x + (z % 3) * 4, z, 9 + (x + z) % 4)
		end
	end
	for _, hill in { { -255, -175, 44 }, { -270, 10, 36 }, { -225, 172, 40 } } do
		ball("Naturaleza", "Loma", hill[3], { hill[1], -hill[3] * 0.28, hill[2] }, { 92, 152, 78 }, "Grass")
	end
end

-- Casas y locales ------------------------------------------------------------
-- facing: 1 mira hacia +z, -1 hacia -z.
local function house(x: number, z: number, width: number, height: number, facing: number, color: Vec, roof: Vec, name: string?)
	local front = z + facing * 11
	block("Casas", "Cuerpo", { width, height, 22 }, { x, height / 2, z }, color)
	block("Casas", "Techo", { width + 2, 1.5, 24 }, { x, height + 0.75, z }, roof, "Slate")
	block("Casas", "Altillo", { width * 0.5, 2, 14 }, { x, height + 2.5, z }, roof, "Slate")
	block("Casas", "Zocalo", { width + 0.4, 1, 22.4 }, { x, 0.5, z }, STONE, "Concrete")
	block("Casas", "Puerta", { 4.5, 7, 0.4 }, { x, 3.5, front + facing * 0.3 }, WOOD, "Wood")
	for floorY = 5, height - 4, 8 do
		for _, side in { -1, 1 } do
			local wx = x + side * width * 0.3
			block("Casas", "Marco", { 5, 4.4, 0.3 }, { wx, floorY, front + facing * 0.15 }, WHITE)
			block("Casas", "Ventana", { 4.2, 3.6, 0.3 }, { wx, floorY, front + facing * 0.35 }, GLASS, "Glass")
		end
	end
	if name then
		block("Casas", "Toldo", { width * 0.8, 0.6, 4 }, { x, 8.4, front + facing * 2 }, roof, "Fabric")
		add({
			group = "Casas",
			name = "Cartel",
			size = { width * 0.8, 3, 0.4 },
			pos = { x, 11, front + facing * 0.4 },
			color = DARK,
			sign = name,
			faces = { if facing == 1 then "Back" else "Front" },
		})
	end
end

local function buildings()
	local south = {
		{ -122, 26, 16, { 226, 125, 96 }, { 140, 60, 50 }, "Correo" },
		{ -90, 24, 22, { 240, 208, 130 }, { 120, 84, 60 }, nil },
		{ -58, 28, 15, { 132, 178, 196 }, { 52, 92, 120 }, "Lo de Doña Rosa" },
		{ -22, 30, 26, { 225, 222, 214 }, { 70, 80, 100 }, "Banco del Puerto" },
		{ 16, 24, 14, { 168, 196, 138 }, { 80, 112, 66 }, nil },
		{ 50, 28, 19, { 204, 150, 190 }, { 110, 70, 110 }, "Club del Barrio" },
		{ 86, 26, 23, { 236, 170, 110 }, { 132, 72, 48 }, nil },
		{ 120, 28, 15, { 150, 160, 180 }, { 60, 68, 88 }, "Taller de Tito" },
	}
	for _, h in south do
		house(h[1], -110, h[2], h[3], 1, h[4], h[5], h[6])
	end
	local north = {
		{ -118, 28, 18, { 190, 205, 140 }, { 96, 110, 60 }, "Vivero" },
		{ -82, 26, 24, { 232, 146, 130 }, { 120, 56, 56 }, nil },
		{ -62, 12, 13, { 246, 226, 170 }, { 150, 100, 60 }, nil },
		{ 62, 12, 13, { 180, 214, 226 }, { 60, 100, 130 }, nil },
		{ 84, 26, 21, { 214, 190, 160 }, { 100, 70, 50 }, "Museo" },
		{ 118, 28, 16, { 150, 190, 160 }, { 56, 104, 80 }, nil },
	}
	for _, h in north do
		house(h[1], 110, h[2], h[3], -1, h[4], h[5], h[6])
	end
end

-- Plaza, torre y arco --------------------------------------------------------
local function bench(x: number, z: number, turned: boolean)
	local sx, sz = if turned then 1.8 else 7, if turned then 7 else 1.8
	block("Plaza", "Asiento", { sx, 0.5, sz }, { x, 2, z }, WOOD, "Wood")
	block("Plaza", "Base", { sx * 0.8, 1.4, sz * 0.8 }, { x, 1.1, z }, DARK, "Metal")
end

local function plaza()
	block("Plaza", "Piso", { 96, 0.4, 70 }, { 0, 0.2, 126 }, { 205, 196, 180 }, "Cobblestone")
	column("Plaza", "Fuente", 24, 2, { 0, 1.4, 118 }, STONE, "Marble")
	column("Plaza", "Agua", 21, 0.4, { 0, 2.6, 118 }, WATER, "Glass")
	column("Plaza", "Pilar", 4, 7, { 0, 6, 118 }, WHITE, "Marble")
	column("Plaza", "Plato", 9, 0.8, { 0, 9.9, 118 }, STONE, "Marble")
	ball("Plaza", "Remate", 3, { 0, 11.6, 118 }, GOLD, "Metal")
	bench(-18, 118, true)
	bench(18, 118, true)
	bench(0, 100, false)
	for _, x in { -40, 40 } do
		for _, z in { 100, 150 } do
			tree(x, z, 9)
		end
		lamp(x * 0.6, 100)
	end
	-- torre del reloj
	block("Plaza", "Torre", { 12, 36, 12 }, { 0, 18, 152 }, { 214, 184, 140 }, "Brick")
	block("Plaza", "Cornisa", { 15, 2, 15 }, { 0, 37, 152 }, STONE, "Concrete")
	block("Plaza", "Punta", { 7, 7, 7 }, { 0, 41.5, 152 }, { 140, 60, 50 }, "Slate")
	add({
		group = "Plaza",
		name = "Reloj",
		size = { 9, 9, 0.5 },
		pos = { 0, 30, 145.75 },
		color = WHITE,
		sign = "12:00",
		faces = { "Front" },
	})
	add({
		group = "Plaza",
		name = "Nombre",
		size = { 11.5, 4, 0.5 },
		pos = { 0, 21, 145.75 },
		color = DARK,
		sign = "Puerto Imperio",
		faces = { "Front" },
	})
	-- arco de entrada sobre la calle principal
	for _, z in { -17, 17 } do
		block("Plaza", "Pilar", { 3, 20, 3 }, { -172, 10, z }, STONE, "Brick")
	end
	add({
		group = "Plaza",
		name = "Arco",
		size = { 2, 6, 40 },
		pos = { -172, 23, 0 },
		color = DARK,
		sign = "PUERTO IMPERIO",
		faces = { "Left", "Right" },
	})
end

-- Puerto ---------------------------------------------------------------------
local function harbor()
	add({
		group = "Puerto",
		name = "Mar",
		size = { 110, 0.3, 398 },
		pos = { 245, 0.15, 0 },
		color = WATER,
		material = "Glass",
	})
	block("Puerto", "Rambla", { 22, 0.5, 300 }, { 179, 0.25, 0 }, { 200, 170, 130 }, "WoodPlanks")
	for z = -140, 140, 20 do
		if math.abs(z) > 20 then
			column("Puerto", "Poste", 1.4, 3, { 189, 1.5, z }, DARK, "Metal")
		end
	end
	block("Puerto", "Muelle", { 52, 0.8, 14 }, { 216, 1.2, -40 }, WOOD, "WoodPlanks")
	for x = 196, 238, 14 do
		for _, z in { -46, -34 } do
			column("Puerto", "Pilote", 1.6, 2, { x, 0.6, z }, TRUNK, "Wood")
		end
	end
	-- barco
	block("Puerto", "Casco", { 34, 5, 13 }, { 230, 2.8, -64 }, { 180, 60, 60 })
	block("Puerto", "Cubierta", { 36, 0.6, 15 }, { 230, 5.6, -64 }, WOOD, "WoodPlanks")
	block("Puerto", "Cabina", { 11, 7, 9 }, { 222, 9.4, -64 }, WHITE)
	column("Puerto", "Mastil", 1, 24, { 238, 17.9, -64 }, TRUNK, "Wood")
	block("Puerto", "Vela", { 0.3, 14, 11 }, { 238.8, 20, -64 }, WHITE, "Fabric")
	-- faro
	column("Puerto", "Islote", 30, 2, { 235, 1, 110 }, STONE, "Slate")
	for i = 0, 5 do
		local color = if i % 2 == 0 then { 225, 70, 60 } else WHITE
		column("Puerto", "Faro", 11 - i * 0.8, 6, { 235, 5 + i * 6, 110 }, color)
	end
	column("Puerto", "Linterna", 6, 4, { 235, 40, 110 }, { 255, 230, 140 }, "Neon")
	column("Puerto", "Gorro", 8, 1.5, { 235, 42.75, 110 }, DARK, "Metal")
	-- contenedores
	local colors = { { 70, 130, 180 }, { 220, 140, 50 }, { 80, 150, 100 }, { 170, 80, 140 } }
	for i, spot in { { 176, 3.5, 50 }, { 176, 3.5, 66 }, { 176, 9.5, 58 }, { 176, 3.5, 82 } } do
		block("Puerto", "Contenedor", { 9, 6, 14 }, spot, colors[i], "Metal")
	end
end

-- Bordes para que nadie se caiga del mapa --------------------------------------
local function borders()
	for _, z in { -199, 199 } do
		block("Bordes", "Cerco", { 490, 5, 2 }, { -55, 2.5, z }, { 60, 110, 60 }, "Grass")
		block("Bordes", "Baranda", { 110, 4, 2 }, { 245, 2, z }, STONE, "Concrete")
	end
	block("Bordes", "Cerco", { 2, 5, 396 }, { -299, 2.5, 0 }, { 60, 110, 60 }, "Grass")
	block("Bordes", "Baranda", { 1, 4, 396 }, { 300.5, 2, 0 }, STONE, "Concrete")
end

streets()
greenery()
buildings()
plaza()
harbor()
borders()

return pieces
