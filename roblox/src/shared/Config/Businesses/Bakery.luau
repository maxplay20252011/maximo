--!strict
return {
	id = "bakery", -- NUNCA cambiar: se usa en el guardado
	order = 3,
	name = "Panadería",
	action = "Hornear",
	emoji = "🥖",
	decor = "oven",
	color = { 214, 122, 62 },
	hireCost = 1200,
	mechanic = "bake",
	readyAt = 2.5, -- antes de esto esta crudo
	perfectUntil = 4,
	burnsAfter = 5.5,
	perfectBonus = 1.5,
	actionSeconds = 3.5, -- una horneada paga estos segundos de ingreso
}
