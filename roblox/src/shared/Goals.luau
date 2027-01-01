--!strict
-- "Siempre hay un proximo objetivo visible".
local Balance = require(script.Parent.Config.Balance)
local Catalog = require(script.Parent.Catalog)
local Economy = require(script.Parent.Economy)

export type Goal = { kind: string, id: string, cost: number, text: string }

local Goals = {}

local function cheapest(goals: { Goal }): Goal?
	local best: Goal? = nil
	for _, goal in goals do
		if not best or goal.cost < best.cost then
			best = goal
		end
	end
	return best
end

function Goals.next(profile: any): Goal?
	local big: { Goal } = {}
	for _, def in Catalog.list do
		local business = profile.businesses[def.id]
		if not business then
			local previous = Catalog.list[def.order - 1]
			if not previous or profile.businesses[previous.id] then
				table.insert(big, { kind = "open", id = def.id, cost = Economy.cost(def.order), text = "Abrí: " .. def.name })
			end
		else
			if def.extra and not business.extra then
				local text = "Comprá: " .. def.extra.name
				table.insert(big, { kind = "extra", id = def.id, cost = def.extra.cost, text = text })
			end
			if not business.staff then
				table.insert(big, { kind = "hire", id = def.id, cost = def.hireCost, text = "Contratá en " .. def.name })
			end
		end
	end
	if #big > 0 then
		return cheapest(big)
	end

	local levels: { Goal } = {}
	for _, def in Catalog.list do
		local business = profile.businesses[def.id]
		if business and business.level < Balance.maxLevel then
			local target = Balance.maxLevel
			for _, threshold in Balance.doubleAt do
				if business.level < threshold then
					target = threshold
					break
				end
			end
			table.insert(levels, {
				kind = "level",
				id = def.id,
				cost = Economy.upgradeCost(def.order, business.level),
				text = `{def.name}: llegá al nivel {target}`,
			})
		end
	end
	return cheapest(levels)
end

return Goals
