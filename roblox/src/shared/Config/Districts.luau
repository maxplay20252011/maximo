--!strict
-- Los 14 barrios de Puerto Imperio. spawn = donde te deja el mapa al viajar.
export type District = { id: string, name: string, emoji: string, spawn: { number } }

local list: { District } = {
	{ id = "old_town", name = "Barrio Viejo", emoji = "🏡", spawn = { 0, 0 } },
	{ id = "downtown", name = "Centro", emoji = "🏛", spawn = { 0, 260 } },
	{ id = "mall", name = "La Peatonal", emoji = "🛍", spawn = { -360, 30 } },
	{ id = "food", name = "Paseo Gastronómico", emoji = "🍽", spawn = { 360, 30 } },
	{ id = "waterfront", name = "Costanera", emoji = "🚲", spawn = { 800, 260 } },
	{ id = "farm", name = "Campo Sur", emoji = "🌾", spawn = { -360, -260 } },
	{ id = "sierra", name = "Bosque y Sierra", emoji = "🌲", spawn = { -360, 260 } },
	{ id = "industrial", name = "Polo Industrial", emoji = "🏭", spawn = { 360, -260 } },
	{ id = "beach", name = "Playa Grande", emoji = "🏖", spawn = { 360, -590 } },
	{ id = "fun", name = "Ciudad Diversión", emoji = "🎡", spawn = { 0, -260 } },
	{ id = "finance", name = "Distrito Financiero", emoji = "🏙", spawn = { 0, 590 } },
	{ id = "harbor", name = "El Puerto", emoji = "⚓", spawn = { 800, -30 } },
	{ id = "airport", name = "Aeropuerto", emoji = "✈", spawn = { 360, 590 } },
	{ id = "space", name = "Islas y Base Espacial", emoji = "🚀", spawn = { 960, 600 } },
}

local byId: { [string]: District } = {}
for _, district in list do
	byId[district.id] = district
end

return { list = list, byId = byId }
