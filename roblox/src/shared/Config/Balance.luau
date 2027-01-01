--!strict
-- Numeros del juego. Los de la primera seccion salen del documento de diseno.
return {
	firstIncome = 2,
	incomeRatio = 1.42,
	costFactor = 55,
	costRatio = 1.085,
	upgradeFactor = 0.08,
	upgradeRatio = 1.14,
	freeBusinessUpgradeBase = 25, -- la limonada abre gratis
	levelBonus = 0.10,
	doubleAt = { 25, 50 },
	maxLevel = 50,

	-- Decisiones propias (el documento no las define)
	tipFactor = 0.5, -- atender a mano con empleado suma este porcentaje de una venta
	tapInterval = 0.2, -- segundos minimos entre toques validos
	staffEfficiency = 0.8, -- el empleado rinde 80% de la calidad maxima
}
