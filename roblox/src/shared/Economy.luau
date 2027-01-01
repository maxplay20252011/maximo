--!strict
local Balance = require(script.Parent.Config.Balance)

local Economy = {}

-- Redondea a 2 cifras significativas.
function Economy.round2(x: number): number
	if x == 0 then
		return 0
	end
	local exponent = math.floor(math.log10(math.abs(x))) - 1
	if exponent >= 0 then
		local scale = 10 ^ exponent
		return math.floor(x / scale + 0.5) * scale
	end
	local scale = 10 ^ -exponent
	return math.floor(x * scale + 0.5) / scale
end

function Economy.baseIncome(order: number): number
	return Economy.round2(Balance.firstIncome * Balance.incomeRatio ^ (order - 1))
end

function Economy.cost(order: number): number
	if order <= 1 then
		return 0
	end
	local previous = 0
	for i = 1, order - 1 do
		previous += Economy.baseIncome(i)
	end
	return Economy.round2(previous * Balance.costFactor * Balance.costRatio ^ (order - 2))
end

function Economy.income(order: number, level: number): number
	local income = Economy.baseIncome(order) * (1 + Balance.levelBonus * level)
	for _, threshold in Balance.doubleAt do
		if level >= threshold then
			income *= 2
		end
	end
	return income
end

function Economy.upgradeCost(order: number, level: number): number
	local base = Economy.cost(order)
	if base == 0 then
		base = Balance.freeBusinessUpgradeBase
	end
	local cost = base * Balance.upgradeFactor * Balance.upgradeRatio ^ level
	return math.max(1, math.floor(cost + 0.5))
end

-- Cuantos niveles y cuanto cuestan. Con "max" compra lo que alcanza; si no alcanza
-- ni uno devuelve 0 y el precio del siguiente.
function Economy.upgradePlan(order: number, level: number, quantity: number | string, cash: number): (number, number)
	local count, total = 0, 0
	local wanted = if quantity == "max" then Balance.maxLevel else quantity :: number
	while count < wanted and level + count < Balance.maxLevel do
		local cost = Economy.upgradeCost(order, level + count)
		if quantity == "max" and total + cost > cash then
			break
		end
		total += cost
		count += 1
	end
	if quantity == "max" and count == 0 then
		return 0, Economy.upgradeCost(order, level)
	end
	return count, total
end

return Economy
