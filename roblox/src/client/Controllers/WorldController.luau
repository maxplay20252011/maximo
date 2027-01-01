--!strict
-- Lo que solo ve el duenio: clientes, gondola, barra del horno, animaciones y sonidos.
-- Dibuja segun la mecanica de cada negocio, no segun su nombre.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)

-- Sonidos que vienen incluidos con Roblox.
local SOUNDS = {
	coin = "rbxasset://sounds/clickfast.wav",
	buy = "rbxasset://sounds/electronicpingshort.wav",
}
local PURCHASES = { open = true, upgrade = true, extra = true, hire = true }
local SALES = { sale = true, tip = true, perfect = true, ok = true }

local WorldController = {}
WorldController.__index = WorldController

local function block(parent: Instance, name: string, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Size = size
	part.Color = color
	part.Parent = parent
	return part
end

local function billboard(parent: BasePart, name: string, size: UDim2, height: number): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = name
	gui.Size = size
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 80
	gui.Parent = parent
	return gui
end

function WorldController.new(player: Player)
	local folder = Instance.new("Folder")
	folder.Name = "LocalView"
	folder.Parent = Workspace
	return setmetatable({
		player = player,
		folder = folder,
		state = nil :: any,
		views = {} :: { [string]: any }, -- dibujos por negocio
		sold = false,
	}, WorldController)
end

function WorldController.ownPlot(self: any): Instance?
	local plots = Workspace:FindFirstChild("Plots")
	if not plots then
		return nil
	end
	for _, plot in plots:GetChildren() do
		if plot:GetAttribute("OwnerUserId") == self.player.UserId then
			return plot
		end
	end
	return nil
end

local function counterOf(plot: Instance, id: string): BasePart?
	local folder = plot:FindFirstChild(id)
	return folder and folder:FindFirstChild("Counter") :: BasePart?
end

-- Los ProximityPrompt ajenos se apagan en esta pantalla (el servidor igual los rechaza).
function WorldController.refreshPrompts(self: any)
	local plots = Workspace:FindFirstChild("Plots")
	if not plots then
		return
	end
	local own = self:ownPlot()
	for _, plot in plots:GetChildren() do
		for _, def in Catalog.list do
			local counter = counterOf(plot, def.id)
			local prompt = counter and counter:FindFirstChild("Prompt")
			if prompt then
				(prompt :: ProximityPrompt).Enabled = plot == own
			end
		end
	end
end

-- Un cliente con piernas, brazos y cara. Las posiciones son relativas a sus pies.
local function newCustomer(shirt: Color3)
	local model = Instance.new("Model")
	model.Name = "Customer"
	local skin = Color3.fromRGB(240, 200, 160)
	local pants = Color3.fromRGB(60, 65, 85)
	local head = block(model, "Head", Vector3.new(1.4, 1.4, 1.4), skin)
	head.Shape = Enum.PartType.Ball
	local parts = {
		{ block(model, "LegL", Vector3.new(0.8, 2, 0.9), pants), CFrame.new(-0.5, 1, 0) },
		{ block(model, "LegR", Vector3.new(0.8, 2, 0.9), pants), CFrame.new(0.5, 1, 0) },
		{ block(model, "Body", Vector3.new(2, 2.1, 1.1), shirt), CFrame.new(0, 3.05, 0) },
		{ block(model, "ArmL", Vector3.new(0.5, 1.9, 0.7), shirt), CFrame.new(-1.25, 3.1, 0) },
		{ block(model, "ArmR", Vector3.new(0.5, 1.9, 0.7), shirt), CFrame.new(1.25, 3.1, 0) },
		{ head, CFrame.new(0, 4.8, 0) },
		{ block(model, "EyeL", Vector3.new(0.2, 0.25, 0.1), Color3.new(0, 0, 0)), CFrame.new(-0.25, 4.95, -0.68) },
		{ block(model, "EyeR", Vector3.new(0.2, 0.25, 0.1), Color3.new(0, 0, 0)), CFrame.new(0.25, 4.95, -0.68) },
	}
	return model, parts
end

-- Mecanica "taps": un cliente que espera frente al mostrador.
local function drawCustomer(self: any, view: any, def: any, counter: BasePart, visible: boolean)
	if not view.customer then
		local shirt = Color3.fromRGB(def.color[3], def.color[1], def.color[2])
		view.customer, view.customerParts = newCustomer(shirt)
	end
	-- parado delante del mostrador, mirandolo
	local feet = counter.CFrame * CFrame.new(0, -1.75, 3.5)
	for _, entry in view.customerParts do
		entry[1].CFrame = feet * entry[2]
	end
	view.customer.Parent = if visible then self.folder else nil
end

local function drawHint(self: any, view: any, counter: BasePart)
	local visible = not self.sold and self.state.cash == 0
	-- con StreamingEnabled el puesto puede volver a crearse: rehacer el cartel
	if not view.hint or view.hint.Parent ~= counter then
		view.hint = billboard(counter, "Hint", UDim2.fromScale(10, 2), 5)
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.TextScaled = true
		text.Font = Enum.Font.GothamBold
		text.TextColor3 = Color3.fromRGB(255, 240, 120)
		text.TextStrokeTransparency = 0
		text.Text = "¡Tocá para servir!"
		text.Parent = view.hint
	end
	view.hint.Enabled = visible
end

-- Mecanica "stock": las unidades que quedan sobre el mostrador.
local function drawShelf(self: any, view: any, def: any, counter: BasePart, stock: number)
	view.items = view.items or {}
	for index = 1, def.stock do
		local item = view.items[index]
		if not item then
			item = block(self.folder, def.id .. "Item" .. index, Vector3.new(1, 1.2, 1), Color3.fromRGB(def.color[1], def.color[2], def.color[3]))
			view.items[index] = item
		end
		item.CFrame = counter.CFrame * CFrame.new(-4.5 + (index - 1) * 9 / (def.stock - 1), 2.6, 0)
		item.Transparency = if index <= stock then 0 else 1
		item.Parent = self.folder
	end
end

-- Mecanica "bake": barra con la zona verde.
local function drawOven(self: any, view: any, def: any, counter: BasePart, started: number?)
	if not view.oven or view.oven.Parent ~= counter then
		local gui = billboard(counter, "OvenBar", UDim2.fromScale(8, 1), 4)
		local back = Instance.new("Frame")
		back.Size = UDim2.fromScale(1, 1)
		back.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
		back.BorderSizePixel = 0
		back.Parent = gui
		local zone = Instance.new("Frame")
		zone.Name = "Perfect"
		zone.Position = UDim2.fromScale(def.readyAt / def.burnsAfter, 0)
		zone.Size = UDim2.fromScale((def.perfectUntil - def.readyAt) / def.burnsAfter, 1)
		zone.BackgroundColor3 = Color3.fromRGB(52, 168, 83)
		zone.BorderSizePixel = 0
		zone.Parent = back
		local needle = Instance.new("Frame")
		needle.Name = "Needle"
		needle.Size = UDim2.new(0, 4, 1.4, 0)
		needle.Position = UDim2.fromScale(0, -0.2)
		needle.BackgroundColor3 = Color3.new(1, 1, 1)
		needle.BorderSizePixel = 0
		needle.Parent = back
		view.oven = gui
		view.needle = needle
	end
	view.oven.Enabled = started ~= nil
	if started then
		local elapsed = Workspace:GetServerTimeNow() - started + self.player:GetNetworkPing()
		view.needle.Position = UDim2.new(math.clamp(elapsed / def.burnsAfter, 0, 1), -2, -0.2, 0)
	end
end

local function playSound(id: string)
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = 0.5
	sound.Parent = SoundService
	sound:Play()
	task.delay(2, function()
		sound:Destroy()
	end)
end

local function sparkle(counter: BasePart, amount: number)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 215, 60))
	emitter.Lifetime = NumberRange.new(0.6, 1)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.SpreadAngle = Vector2.new(60, 60)
	emitter.Parent = counter
	emitter:Emit(amount)
	task.delay(1.5, function()
		emitter:Destroy()
	end)
end

-- El puesto nuevo "se construye": cada parte crece hasta su tamanio.
local function build(folder: Instance?)
	if not folder then
		return -- con StreamingEnabled puede no haber llegado todavia
	end
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") then
			local size = (part :: BasePart).Size
			;(part :: BasePart).Size = size * 0.2
			TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Size = size }):Play()
		end
	end
end

function WorldController.update(self: any, state: any)
	self.state = state
	self:step()
end

function WorldController.feedback(self: any, id: string, result: any)
	local plot = self:ownPlot()
	local counter = plot and counterOf(plot, id)
	if SALES[result.kind] then
		self.sold = true
		playSound(SOUNDS.coin)
		if counter then
			sparkle(counter, 8)
		end
	elseif PURCHASES[result.kind] then
		playSound(SOUNDS.buy)
		if counter then
			sparkle(counter, 30)
			if result.kind == "open" then
				build((plot :: Instance):FindFirstChild(id))
			end
		end
	end
end

-- El puesto no esta cargado (streaming): esconder sus dibujos para que no floten.
local function hide(view: any)
	if view.customer then
		view.customer.Parent = nil
	end
	for _, item in view.items or {} do
		item.Parent = nil
	end
end

-- Se llama en cada cuadro: todo lo de aca es visual.
function WorldController.step(self: any)
	local state = self.state
	local plot = state and self:ownPlot()
	if not plot then
		return
	end
	local now = Workspace:GetServerTimeNow()

	for _, def in Catalog.list do
		local counter = counterOf(plot, def.id)
		if not counter then
			if self.views[def.id] then
				hide(self.views[def.id])
			end
			continue
		end
		local view = self.views[def.id]
		if not view then
			view = {}
			self.views[def.id] = view
		end
		local runtime = state.runtime[def.id]
		if def.mechanic == "taps" then
			drawCustomer(self, view, def, counter, not (runtime and runtime.readyAt and now < runtime.readyAt))
			if def.order == 1 then
				drawHint(self, view, counter)
			end
		elseif def.mechanic == "stock" then
			if runtime and runtime.stock then
				drawShelf(self, view, def, counter, runtime.stock)
			end
		else
			drawOven(self, view, def, counter, runtime and runtime.bakeStartedAt)
		end
	end
end

return WorldController
