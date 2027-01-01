--!strict
return {
	id = "car_wash", -- NUNCA cambiar: se usa en el guardado
	order = 6,
	name = "Lavadero de autos",
	action = "Lavar",
	emoji = "🚗",
	decor = "brushes",
	color = { 38, 166, 190 },
	hireCost = 7500,
	mechanic = "bake",
	readyAt = 3,
	perfectUntil = 4.5,
	burnsAfter = 6.5,
	perfectBonus = 1.5,
	actionSeconds = 4,
	texts = { bake_start = "Enjabonando…", early = "Falta enjuagar", burnt = "¡Se secó con manchas!", perfect = "¡Reluciente! +{amount}" },
}
