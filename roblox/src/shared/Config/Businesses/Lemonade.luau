--!strict
return {
	id = "lemonade", -- NUNCA cambiar: se usa en el guardado
	order = 1,
	name = "Puesto de limonada",
	action = "Exprimir",
	emoji = "🍋",
	decor = "lemons",
	progressText = "Exprimiendo",
	color = { 255, 214, 64 },
	hireCost = 280,
	mechanic = "taps",
	taps = 3, -- toques por vaso
	cooldown = 1.5, -- espera hasta el proximo cliente
	actionSeconds = 3, -- un vaso paga estos segundos de ingreso
	extra = { name = "Cartel", cost = 30, multiplier = 1.25, cooldown = 0.8 }, -- llegan mas clientes
}
