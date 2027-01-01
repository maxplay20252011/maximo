--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

local Services = script.Parent.Services
local DataService = require(Services.DataService)
local GameService = require(Services.GameService)
local PlotService = require(Services.PlotService)
local MemoryStore = require(Services.MemoryStore)

local STORE_NAME = "ImperioTycoon_v1"

local function openStore(): any
	local ok, store = pcall(function()
		local dataStore = DataStoreService:GetDataStore(STORE_NAME)
		if RunService:IsStudio() then
			dataStore:GetAsync("probe") -- falla si Studio no tiene acceso a la API
		end
		return dataStore
	end)
	if ok then
		return store
	end
	if RunService:IsStudio() then
		warn("[Imperio] Sin acceso a DataStore: el progreso NO se guarda en esta prueba.")
		return MemoryStore.new()
	end
	error("No se pudo abrir el DataStore: " .. tostring(store))
end

local function clock(): number
	return Workspace:GetServerTimeNow()
end

local remotes = Net.create()

local data = DataService.new({
	store = openStore(),
	serverId = if game.JobId ~= "" then game.JobId else HttpService:GenerateGUID(false),
	clock = clock,
	sleep = task.wait,
	guid = function()
		return HttpService:GenerateGUID(false)
	end,
})

local service
local plots = PlotService.new(Workspace, function(plot, id, player)
	service:trigger(plot, id, player)
end)
service = GameService.new({ data = data, plots = plots, remotes = remotes, clock = clock })
service:start()

-- Dia y noche: una vuelta completa cada 20 minutos.
local Lighting = game:GetService("Lighting")
local DAY_SECONDS = 1200
local clockTime = 14
task.spawn(function()
	while true do
		task.wait(1)
		clockTime = (clockTime + 24 / DAY_SECONDS) % 24
		Lighting.ClockTime = clockTime
	end
end)
