--!strict
return {
	id = "laundry", -- NUNCA cambiar: se usa en el guardado
	order = 7,
	name = "Lavandería",
	action = "Lavar ropa",
	emoji = "🧺",
	decor = "washers",
	color = { 121, 134, 203 },
	hireCost = 12000,
	mechanic = "bake",
	readyAt = 3.5,
	perfectUntil = 5,
	burnsAfter = 7,
	perfectBonus = 1.5,
	actionSeconds = 4.5,
	texts = { bake_start = "Lavando…", early = "Todavía está sucia", burnt = "¡Se encogió!" },
}
