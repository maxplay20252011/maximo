--!strict
-- Carga todos los negocios de Config/Businesses. Agregar uno = agregar un archivo.
export type Business = {
	id: string,
	order: number,
	name: string,
	action: string,
	emoji: string,
	decor: string,
	texts: { [string]: string }?,
	progressText: string?,
	extra: { name: string, cost: number, multiplier: number, cooldown: number }?,
	color: { number },
	hireCost: number,
	mechanic: string,
	actionSeconds: number,
	taps: number?,
	cooldown: number?,
	stock: number?,
	customerEvery: number?,
	tipStock: number?,
	readyAt: number?,
	perfectUntil: number?,
	burnsAfter: number?,
	perfectBonus: number?,
}

local list: { Business } = {}
local byId: { [string]: Business } = {}

for _, module in script.Parent.Config.Businesses:GetChildren() do
	local business = (require :: any)(module) :: Business
	assert(byId[business.id] == nil, "id repetido: " .. business.id)
	table.insert(list, business)
	byId[business.id] = business
end

table.sort(list, function(a, b)
	return a.order < b.order
end)

return { list = list, byId = byId }
