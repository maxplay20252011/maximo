--!strict
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa" }

-- Siempre redondea hacia abajo: nunca mostrar mas plata de la que hay.
function Format.money(amount: number): string
	local value = math.max(0, amount)
	local index = 1
	while value >= 1000 and index < #SUFFIXES do
		value /= 1000
		index += 1
	end
	if index == 1 or value >= 100 then
		return "$" .. tostring(math.floor(value)) .. SUFFIXES[index]
	end
	local tenths = math.floor(value * 10 + 1e-6)
	local text = tostring(tenths // 10)
	if tenths % 10 ~= 0 then
		text ..= "." .. tostring(tenths % 10)
	end
	return "$" .. text .. SUFFIXES[index]
end

function Format.rate(perSecond: number): string
	if perSecond < 100 then
		local tenths = math.floor(perSecond * 10 + 1e-6)
		local text = tostring(tenths // 10)
		if tenths % 10 ~= 0 then
			text ..= "." .. tostring(tenths % 10)
		end
		return "$" .. text .. "/s"
	end
	return Format.money(perSecond) .. "/s"
end

return Format
