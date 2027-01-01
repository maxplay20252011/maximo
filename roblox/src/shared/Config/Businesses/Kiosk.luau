--!strict
return {
	id = "kiosk", -- NUNCA cambiar: se usa en el guardado
	order = 2,
	name = "Kiosco",
	action = "Reponer",
	emoji = "🏪",
	decor = "shelves",
	color = { 66, 135, 245 },
	hireCost = 500,
	mechanic = "stock",
	stock = 6, -- unidades en la gondola
	customerEvery = 2, -- segundos entre clientes
	tipStock = 2, -- con empleado, reponer con esto o menos da propina
	actionSeconds = 6, -- base de la propina
}
