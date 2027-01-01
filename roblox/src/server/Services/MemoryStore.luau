--!strict
-- Reemplazo en memoria del DataStore, SOLO para probar en Studio sin acceso a la API.
local MemoryStore = {}

function MemoryStore.new()
	local data: { [string]: any } = {}
	local store = {}
	function store.UpdateAsync(_self: any, key: string, transform: (any) -> any): any
		local new = transform(data[key])
		if new ~= nil then
			data[key] = new
		end
		return new
	end
	return store
end

return MemoryStore
