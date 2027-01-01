--!strict
return {
	id = "greengrocer", -- NUNCA cambiar: se usa en el guardado
	order = 4,
	name = "Verdulería",
	action = "Reponer",
	emoji = "🥕",
	decor = "produce",
	color = { 96, 176, 72 },
	hireCost = 2500,
	mechanic = "stock",
	stock = 8,
	customerEvery = 1.8,
	tipStock = 3,
	actionSeconds = 8,
	texts = { restock = "Cajones llenos" },
}
