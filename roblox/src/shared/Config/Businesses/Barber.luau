--!strict
return {
	id = "barber", -- NUNCA cambiar: se usa en el guardado
	order = 10,
	name = "Peluquería",
	action = "Cortar",
	emoji = "✂",
	decor = "pole",
	color = { 229, 83, 80 },
	hireCost = 50000,
	mechanic = "bake",
	readyAt = 2,
	perfectUntil = 3.2,
	burnsAfter = 5,
	perfectBonus = 1.5,
	actionSeconds = 3,
	texts = { bake_start = "Cortando…", early = "Falta un poco", burnt = "¡Quedó pelado!" },
}
