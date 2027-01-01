-- Corre todas las pruebas: lune run tests/run
local fs = require("@lune/fs")
local process = require("@lune/process")
local Harness = require("./harness")

local passed, failed = 0, 0
local t = {}

function t.test(name: string, body: () -> ())
	local ok, err = xpcall(body, function(e)
		return tostring(e) .. "\n" .. debug.traceback()
	end)
	if ok then
		passed += 1
	else
		failed += 1
		print("FALLA: " .. name .. "\n" .. tostring(err))
	end
end

function t.eq(actual: any, expected: any, message: string?)
	if actual ~= expected then
		error(`{message or "distinto"}: esperaba {tostring(expected)}, dio {tostring(actual)}`, 2)
	end
end

function t.ok(value: any, message: string?)
	if not value then
		error(message or "esperaba verdadero", 2)
	end
end

local files = fs.readDir("tests")
table.sort(files)
for _, file in files do
	local name = string.match(file, "^(.+%.spec)%.luau$")
	if name and (process.args[1] == nil or string.find(name, process.args[1], 1, true)) then
		local spec = (require :: any)("./" .. name)
		local world = Harness.new()
		spec(t, world.load, Harness)
	end
end

print(`{passed} pasaron, {failed} fallaron`)
process.exit(if failed == 0 then 0 else 1)
