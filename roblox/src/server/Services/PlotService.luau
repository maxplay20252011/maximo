--!strict
-- Construye las parcelas con bloques y las mantiene segun el perfil del duenio.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Economy)
local Format = require(Shared.Format)

local PLOTS = 8
local PER_ROW = 4
local SPACING_X = 64
local ROW_Z = 45
local SLOT_X = 18

local WOOD = Color3.fromRGB(150, 105, 70)
local GOLD = Color3.fromRGB(255, 200, 40)
local GRAY = Color3.fromRGB(110, 110, 110)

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
	gui.Size = UDim2.fromScale(12, 2.4)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = 120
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
	-- las dos filas miran a la calle del medio (+Z local)
	if row == 1 then
		origin *= CFrame.Angles(0, math.pi, 0)
	end
	return origin
end

function PlotService.new(parent: Instance, onTrigger: (number, string, Player) -> ())
	local folder = Instance.new("Folder")
	folder.Name = "Plots"

	local self = setmetatable({ plots = {} :: { any }, onTrigger = onTrigger }, PlotService)
	for index = 1, PLOTS do
		local origin = plotOrigin(index)
		local model = Instance.new("Model")
		model.Name = "Plot" .. index
		part(model, "Floor", Vector3.new(56, 1, 40), origin * CFrame.new(0, 0.5, 0), Color3.fromRGB(196, 190, 178))
		local post = part(model, "OwnerPost", Vector3.new(1, 6, 1), origin * CFrame.new(-26, 4, 18), WOOD)
		sign(post, "Parcela libre", 4)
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

-- Posicion x de cada puesto dentro de la parcela, centrados.
local function slotX(order: number): number
	return (order - (#Catalog.list + 1) / 2) * SLOT_X
end

-- Aparece frente al primer puesto, ya al alcance de su boton.
function PlotService.spawnCFrame(self: any, index: number): CFrame
	local origin = self.plots[index].origin
	local x = slotX(1)
	return CFrame.lookAt((origin * CFrame.new(x, 4, 8)).Position, (origin * CFrame.new(x, 4, 0)).Position)
end

function PlotService.counter(self: any, index: number, id: string): BasePart?
	local entry = self.plots[index].built[id]
	return entry and entry.counter
end

local function slotCFrame(plot: any, order: number): CFrame
	return plot.origin * CFrame.new(slotX(order), 1, -2)
end

local function buildStall(self: any, plot: any, def: any, folder: Folder): BasePart
	local base = slotCFrame(plot, def.order)
	local color = Color3.fromRGB(def.color[1], def.color[2], def.color[3])
	local counter = part(folder, "Counter", Vector3.new(10, 3.5, 3), base * CFrame.new(0, 1.75, 2), WOOD)
	part(folder, "PostL", Vector3.new(0.8, 9, 0.8), base * CFrame.new(-5, 4.5, -2), WOOD)
	part(folder, "PostR", Vector3.new(0.8, 9, 0.8), base * CFrame.new(5, 4.5, -2), WOOD)
	local roof = part(folder, "Roof", Vector3.new(12, 1, 7), base * CFrame.new(0, 9.2, 0), color)
	part(folder, "Back", Vector3.new(10, 5, 0.6), base * CFrame.new(0, 2.5, -2.5), color)
	sign(roof, def.name, 2)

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

-- Deja la parcela igual al perfil: puestos abiertos, carteles y adornos de nivel.
function PlotService.render(self: any, index: number, profile: any)
	local plot = self.plots[index]
	for _, def in Catalog.list do
		local business = profile.businesses[def.id]
		local tier = 0
		if business then
			tier = 1 + (if business.level >= 25 then 1 else 0) + (if business.level >= 50 then 1 else 0)
		end
		local entry = plot.built[def.id]
		if not entry then
			local folder = Instance.new("Folder")
			folder.Name = def.id
			folder.Parent = plot.model
			entry = { folder = folder, tier = -1, counter = nil }
			plot.built[def.id] = entry
		end
		if entry.tier ~= tier then
			local base = slotCFrame(plot, def.order)
			if tier == 0 then
				local pad = part(entry.folder, "Pad", Vector3.new(12, 0.2, 8), base * CFrame.new(0, 0.1, 0), GRAY)
				sign(pad, `{def.name}\nAbrir: {Format.money(Economy.cost(def.order))}`, 3)
			else
				if not entry.counter then
					entry.folder:ClearAllChildren()
					entry.counter = buildStall(self, plot, def, entry.folder)
				end
				if tier >= 2 and not entry.folder:FindFirstChild("Trim") then
					part(entry.folder, "Trim", Vector3.new(12.4, 0.5, 7.4), base * CFrame.new(0, 8.5, 0), GOLD)
				end
				if tier >= 3 and not entry.folder:FindFirstChild("Crown") then
					part(entry.folder, "Crown", Vector3.new(3, 3, 3), base * CFrame.new(0, 12.5, 0), GOLD)
				end
			end
			entry.tier = tier
		end
		-- la compra unica se dibuja despues de que el puesto exista
		if business and business.extra and def.extra and not entry.folder:FindFirstChild("Extra") then
			local spot = slotCFrame(plot, def.order) * CFrame.new(6.5, 2, 4)
			local board = part(entry.folder, "Extra", Vector3.new(3, 4, 0.4), spot, GOLD)
			sign(board, def.extra.name, 3)
		end
	end
end

return PlotService
