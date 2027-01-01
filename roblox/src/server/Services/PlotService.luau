--!strict
-- Construye las parcelas con bloques y las mantiene segun el perfil del duenio.
-- Cada parcela tiene 12 lotes: el negocio numero N usa siempre el lote N.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Economy)
local Format = require(Shared.Format)
local Decor = require(Shared.Decor)

local PLOTS = 8
local PER_ROW = 4
local SPACING_X = 150
local ROW_Z = 90
local LOT = 32
local LOT_COLUMNS = 4
local LOT_ROWS = 3

local WOOD = Color3.fromRGB(150, 105, 70)
local GOLD = Color3.fromRGB(255, 200, 40)
local PAVING = Color3.fromRGB(176, 170, 158)
local FLOOR = Color3.fromRGB(206, 199, 184)
local WHITE = Color3.fromRGB(240, 238, 232)
local GLASS = Color3.fromRGB(160, 205, 235)
local HEDGE = Color3.fromRGB(74, 138, 74)

local PlotService = {}
PlotService.__index = PlotService

local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	local block = Instance.new("Part")
	block.Name = name
	block.Anchored = true
	block.Size = size
	block.CFrame = cframe
	block.Color = color
	block.Material = Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.BottomSurface = Enum.SurfaceType.Smooth
	block.Parent = parent
	return block
end

local function sign(parent: BasePart, text: string, height: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Name = "Sign"
	gui.Size = UDim2.fromScale(12, 2.6)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = 130
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = gui
	gui.Parent = parent
	return label
end

local function plotOrigin(index: number): CFrame
	local column = (index - 1) % PER_ROW
	local row = (index - 1) // PER_ROW
	local x = (column - (PER_ROW - 1) / 2) * SPACING_X
	local origin = CFrame.new(x, 0, if row == 0 then -ROW_Z else ROW_Z)
	-- las dos filas miran a la avenida (+Z local)
	if row == 1 then
		origin *= CFrame.Angles(0, math.pi, 0)
	end
	return origin
end

-- Centro del lote dentro de la parcela: 4 por fila, la primera fila junto a la calle.
local function lotOffset(order: number): (number, number)
	local column = (order - 1) % LOT_COLUMNS
	local row = (order - 1) // LOT_COLUMNS
	return (column - (LOT_COLUMNS - 1) / 2) * LOT, (1 - row) * LOT
end

local function lotCFrame(plot: any, order: number): CFrame
	local x, z = lotOffset(order)
	return plot.origin * CFrame.new(x, 1, z)
end

function PlotService.new(parent: Instance, onTrigger: (number, string, Player) -> ())
	assert(#Catalog.list <= LOT_COLUMNS * LOT_ROWS, "no entran todos los negocios en la parcela")
	local folder = Instance.new("Folder")
	folder.Name = "Plots"

	local self = setmetatable({ plots = {} :: { any }, onTrigger = onTrigger }, PlotService)
	for index = 1, PLOTS do
		local origin = plotOrigin(index)
		local model = Instance.new("Model")
		model.Name = "Plot" .. index
		part(model, "Floor", Vector3.new(128, 1, 96), origin * CFrame.new(0, 0.5, 0), FLOOR)
		part(model, "Fence", Vector3.new(128, 2, 0.8), origin * CFrame.new(0, 2, -47.6), HEDGE)
		part(model, "Fence", Vector3.new(0.8, 2, 96), origin * CFrame.new(-63.6, 2, 0), HEDGE)
		part(model, "Fence", Vector3.new(0.8, 2, 96), origin * CFrame.new(63.6, 2, 0), HEDGE)
		local post = part(model, "OwnerPost", Vector3.new(1, 8, 1), origin * CFrame.new(-61, 5, 45), WOOD)
		sign(post, "Parcela libre", 5)
		model.Parent = folder
		self.plots[index] = { index = index, model = model, origin = origin, owner = nil, built = {} }
	end
	folder.Parent = parent
	return self
end

function PlotService.claim(self: any, player: Player): number?
	for index, plot in self.plots do
		if plot.owner == nil then
			plot.owner = player
			plot.model:SetAttribute("OwnerUserId", player.UserId)
			plot.model.OwnerPost.Sign.Label.Text = "Parcela de " .. player.DisplayName
			return index
		end
	end
	return nil
end

function PlotService.release(self: any, index: number)
	local plot = self.plots[index]
	for _, entry in plot.built do
		entry.folder:Destroy()
	end
	plot.built = {}
	plot.owner = nil
	plot.model:SetAttribute("OwnerUserId", nil)
	plot.model.OwnerPost.Sign.Label.Text = "Parcela libre"
end

-- Aparece frente al primer puesto, ya al alcance de su boton.
function PlotService.spawnCFrame(self: any, index: number): CFrame
	local origin = self.plots[index].origin
	local x, z = lotOffset(1)
	return CFrame.lookAt((origin * CFrame.new(x, 4, z + 13)).Position, (origin * CFrame.new(x, 4, z)).Position)
end

function PlotService.counter(self: any, index: number, id: string): BasePart?
	local entry = self.plots[index].built[id]
	return entry and entry.counter
end

local function subFolder(parent: Instance, name: string): Folder?
	if parent:FindFirstChild(name) then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function buildStall(self: any, plot: any, def: any, folder: Folder): BasePart
	local base = lotCFrame(plot, def.order)
	local color = Color3.fromRGB(def.color[1], def.color[2], def.color[3])
	local counter = part(folder, "Counter", Vector3.new(12, 3.5, 3), base * CFrame.new(0, 1.75, 5), WOOD)
	part(folder, "Top", Vector3.new(12.6, 0.4, 3.6), base * CFrame.new(0, 3.7, 5), WHITE)
	for _, x in { -6.4, 6.4 } do
		part(folder, "Post", Vector3.new(0.8, 9, 0.8), base * CFrame.new(x, 4.5, -5), WOOD)
		part(folder, "Post", Vector3.new(0.8, 9, 0.8), base * CFrame.new(x, 4.5, 6.6), WOOD)
	end
	local roof = part(folder, "Roof", Vector3.new(15, 0.8, 14), base * CFrame.new(0, 9.4, 0.8), color)
	-- toldo a rayas al frente
	for i = 0, 4 do
		local stripe = if i % 2 == 0 then WHITE else color
		part(folder, "Stripe", Vector3.new(3, 1.2, 0.4), base * CFrame.new(-6 + i * 3, 8.6, 7.8), stripe)
	end
	part(folder, "Back", Vector3.new(13.6, 7, 0.6), base * CFrame.new(0, 3.5, -5.4), color)
	sign(roof, `{def.emoji} {def.name}`, 3)

	for _, item in Decor.items(def.decor, def.color) do
		local rotation = if item.upright then CFrame.Angles(0, 0, math.pi / 2) else CFrame.new()
		local piece = part(
			folder,
			"Decor",
			Vector3.new(item.size[1], item.size[2], item.size[3]),
			base * CFrame.new(item.pos[1], item.pos[2], item.pos[3]) * rotation,
			Color3.fromRGB(item.color[1], item.color[2], item.color[3])
		)
		if item.shape then
			piece.Shape = (Enum.PartType :: any)[item.shape]
		end
		if item.material then
			piece.Material = (Enum.Material :: any)[item.material]
		end
		piece.CanCollide = false
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Prompt"
	prompt.ActionText = def.action
	prompt.ObjectText = def.name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = counter
	prompt.Triggered:Connect(function(player: Player)
		self.onTrigger(plot.index, def.id, player)
	end)
	return counter
end

-- Nivel 10: local con paredes. Nivel 25: planta alta. Nivel 50: corona dorada.
local function upgradeLooks(plot: any, def: any, folder: Folder, tier: number)
	local base = lotCFrame(plot, def.order)
	local color = Color3.fromRGB(def.color[1], def.color[2], def.color[3])
	if tier >= 2 then
		local walls = subFolder(folder, "Walls")
		if walls then
			part(walls, "Tile", Vector3.new(18, 0.2, 18), base * CFrame.new(0, 0.1, 0.5), PAVING)
			for _, x in { -7.2, 7.2 } do
				part(walls, "Side", Vector3.new(0.6, 8.8, 10), base * CFrame.new(x, 4.4, -0.6), WHITE)
				local window = part(walls, "Window", Vector3.new(0.8, 3, 5), base * CFrame.new(x, 5, -0.6), GLASS)
				window.Material = Enum.Material.Glass
			end
		end
	end
	if tier >= 3 then
		local upper = subFolder(folder, "Upper")
		if upper then
			part(upper, "Floor2", Vector3.new(14, 6, 11), base * CFrame.new(0, 12.8, -0.5), color)
			for _, x in { -4, 0, 4 } do
				local window = part(upper, "Window", Vector3.new(2.8, 3, 0.4), base * CFrame.new(x, 13, 5.1), GLASS)
				window.Material = Enum.Material.Glass
			end
			part(upper, "Trim", Vector3.new(15, 0.6, 12), base * CFrame.new(0, 16.1, -0.5), GOLD)
		end
	end
	if tier >= 4 then
		local crown = subFolder(folder, "Crown")
		if crown then
			part(crown, "Base", Vector3.new(6, 1, 6), base * CFrame.new(0, 16.9, -0.5), GOLD)
			local gem = part(crown, "Gem", Vector3.new(4, 4, 4), base * CFrame.new(0, 19.4, -0.5), GOLD)
			gem.Shape = Enum.PartType.Ball
			gem.Material = Enum.Material.Neon
		end
	end
end

local function tierOf(business: any): number
	if not business then
		return 0
	end
	local level = business.level
	return 1 + (if level >= 10 then 1 else 0) + (if level >= 25 then 1 else 0) + (if level >= 50 then 1 else 0)
end

-- Deja la parcela igual al perfil: puestos abiertos, carteles y adornos de nivel.
function PlotService.render(self: any, index: number, profile: any)
	local plot = self.plots[index]
	for position, def in Catalog.list do
		local business = profile.businesses[def.id]
		local tier = tierOf(business)
		local previous = Catalog.list[position - 1]
		local isNext = not business and (previous == nil or profile.businesses[previous.id] ~= nil)
		local key = tier * 2 + (if isNext then 1 else 0)

		local entry = plot.built[def.id]
		if not entry then
			local folder = Instance.new("Folder")
			folder.Name = def.id
			folder.Parent = plot.model
			entry = { folder = folder, key = -1, counter = nil }
			plot.built[def.id] = entry
		end

		if entry.key ~= key then
			if tier == 0 then
				entry.folder:ClearAllChildren()
				local base = lotCFrame(plot, def.order)
				local pad = part(entry.folder, "Pad", Vector3.new(20, 0.2, 16), base * CFrame.new(0, 0.1, 0), PAVING)
				-- solo el proximo lote muestra precio: 12 carteles serian ruido
				if isNext then
					sign(pad, `{def.emoji} {def.name}\nAbrir: {Format.money(Economy.cost(def.order))}`, 5)
				end
			else
				if not entry.counter then
					entry.folder:ClearAllChildren()
					entry.counter = buildStall(self, plot, def, entry.folder)
				end
				upgradeLooks(plot, def, entry.folder, tier)
			end
			entry.key = key
		end

		-- la compra unica se dibuja despues de que el puesto exista
		if business and business.extra and def.extra and not entry.folder:FindFirstChild("Extra") then
			local spot = lotCFrame(plot, def.order) * CFrame.new(10, 2, 7)
			local board = part(entry.folder, "Extra", Vector3.new(3, 4, 0.4), spot, GOLD)
			sign(board, def.extra.name, 3)
		end
	end
end

return PlotService
