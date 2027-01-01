--!strict
-- HUD pensado para un dedo: plata arriba, botones a la izquierda, paneles con lista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Economy)
local Balance = require(Shared.Config.Balance)
local Districts = require(Shared.Config.Districts)
local Format = require(Shared.Format)
local Goals = require(Shared.Goals)
local Rules = require(Shared.Rules)

local DARK = Color3.fromRGB(28, 32, 44)
local ROW = Color3.fromRGB(45, 51, 68)
local GREEN = Color3.fromRGB(52, 168, 83)
local BLUE = Color3.fromRGB(58, 120, 220)
local GRAY = Color3.fromRGB(100, 104, 115)
local ORANGE = Color3.fromRGB(230, 130, 40)
local WHITE = Color3.new(1, 1, 1)

local ROW_HEIGHT = 58

local QUANTITIES = {
	{ label = "x1", value = 1 :: number | string, action = "upgrade" },
	{ label = "x10", value = 10 :: number | string, action = "upgrade10" },
	{ label = "Máx", value = "max" :: number | string, action = "upgradeMax" },
}

local UIController = {}
UIController.__index = UIController

local function create(class: string, properties: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(class)
	for key, value in properties do
		(instance :: any)[key] = value
	end
	instance.Parent = parent
	return instance
end

local function round(parent: Instance)
	create("UICorner", { CornerRadius = UDim.new(0, 12) }, parent)
end

local function outline(parent: Instance)
	create("UIStroke", {
		Color = Color3.new(0, 0, 0),
		Transparency = 0.45,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

-- Degrade suave de arriba hacia abajo.
local function shine(parent: Instance)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(185, 185, 195)),
	}, parent)
end

local function label(parent: Instance, properties: { [string]: any }): TextLabel
	local merged: { [string]: any } = {
		BackgroundTransparency = 1,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextWrapped = true,
		Text = "",
	}
	for key, value in properties do
		merged[key] = value
	end
	return create("TextLabel", merged, parent)
end

local function button(parent: Instance, properties: { [string]: any }): TextButton
	local merged: { [string]: any } = {
		BackgroundColor3 = GREEN,
		TextColor3 = WHITE,
		TextStrokeTransparency = 0.6,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextWrapped = true,
		Text = "",
		BorderSizePixel = 0,
	}
	for key, value in properties do
		merged[key] = value
	end
	local instance = create("TextButton", merged, parent)
	round(instance)
	shine(instance)
	return instance
end

-- Panel con titulo, boton de cerrar y una lista que se desliza.
local function panelWithList(gui: Instance, name: string, title: string, rows: number, rowHeight: number)
	local panel = create("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 92),
		Size = UDim2.new(0.94, 0, 1, -104),
		BackgroundColor3 = DARK,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 2,
	}, gui)
	round(panel)
	outline(panel)
	create("UISizeConstraint", { MaxSize = Vector2.new(470, 46 + rows * rowHeight + 6) }, panel)
	label(panel, { Name = "Title", Size = UDim2.new(1, 0, 0, 44), TextSize = 18, Text = title })
	local close = button(panel, {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 0),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = GRAY,
		Text = "X",
	})
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	local list = create("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 1, -50),
		CanvasSize = UDim2.fromOffset(0, rows * rowHeight),
		ScrollBarThickness = 6,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, panel)
	return panel, list
end

-- send(accion, id) es lo unico que sale hacia el servidor. sprint() es solo local.
function UIController.new(playerGui: Instance, send: (string, string) -> (), sprint: (boolean) -> ())
	local gui = create("ScreenGui", { Name = "ImperioHUD", ResetOnSpawn = false }, playerGui)
	local self = setmetatable({ gui = gui, rows = {} :: { [string]: any }, quantity = 1, state = nil :: any, toastId = 0 }, UIController)

	local top = create("Frame", {
		Name = "Money",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(300, 84),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
	}, gui)
	round(top)
	outline(top)
	self.cash = label(top, {
		Name = "Cash",
		Size = UDim2.new(1, 0, 0, 32),
		TextSize = 29,
		Text = "$0",
		TextColor3 = Color3.fromRGB(140, 255, 150),
		TextStrokeTransparency = 0.4,
	})
	self.rate = label(top, { Name = "Rate", Position = UDim2.fromOffset(0, 31), Size = UDim2.new(1, 0, 0, 14), TextSize = 12 })
	self.goal = label(top, { Name = "Goal", Position = UDim2.fromOffset(6, 47), Size = UDim2.new(1, -12, 0, 20), TextSize = 13 })
	local bar = create("Frame", {
		Name = "Bar",
		Position = UDim2.new(0, 10, 1, -12),
		Size = UDim2.new(1, -20, 0, 7),
		BackgroundColor3 = GRAY,
		BorderSizePixel = 0,
	}, top)
	self.fill = create("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = GREEN, BorderSizePixel = 0 }, bar)
	round(bar)
	round(self.fill)

	-- dos columnas a media altura: no tapan joystick ni salto
	local function side(name: string, column: number, row: number, color: Color3, text: string): TextButton
		local instance = button(gui, {
			Name = name,
			Position = UDim2.new(0, 8 + column * 92, 0.38, row * 54 - 26),
			Size = UDim2.fromOffset(86, 48),
			BackgroundColor3 = color,
			Text = text,
			TextSize = 14,
		})
		outline(instance)
		return instance
	end
	local openButton = side("OpenPanel", 0, 0, BLUE, "Imperio")
	local mapButton = side("OpenMap", 1, 0, ORANGE, "🗺 Mapa")
	local home = side("Home", 0, 1, GRAY, "🏠 Mi negocio")
	local run = side("Run", 1, 1, GRAY, "🏃 Correr")
	self.openButton = openButton

	local panel, list = panelWithList(gui, "Panel", "Mis negocios", #Catalog.list, ROW_HEIGHT)
	local map, places = panelWithList(gui, "Map", "Puerto Imperio", math.ceil(#Districts.list / 2), 52)
	self.panel = panel

	local quantity = button(panel, {
		Name = "Quantity",
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(64, 44),
		BackgroundColor3 = BLUE,
		Text = "x1",
	})

	for index, def in Catalog.list do
		local row = create("Frame", {
			Name = def.id,
			Position = UDim2.fromOffset(6, (index - 1) * ROW_HEIGHT),
			Size = UDim2.new(1, -16, 0, ROW_HEIGHT - 4),
			BackgroundColor3 = ROW,
			BorderSizePixel = 0,
		}, list)
		round(row)
		local entry = {
			name = label(row, {
				Name = "Title",
				Position = UDim2.fromOffset(8, 4),
				Size = UDim2.new(0.42, -8, 0, 28),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			info = label(row, {
				Name = "Info",
				Position = UDim2.fromOffset(8, 33),
				Size = UDim2.new(0.42, -8, 0, 17),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			main = button(row, { Name = "Main", Position = UDim2.new(0.42, 2, 0, 5), Size = UDim2.new(0.29, -4, 0, 44), TextSize = 13 }),
			second = button(row, {
				Name = "Second",
				Position = UDim2.new(0.71, 2, 0, 5),
				Size = UDim2.new(0.29, -6, 0, 44),
				TextSize = 13,
				BackgroundColor3 = BLUE,
			}),
			mainAction = "open",
			secondAction = "hire",
		}
		self.rows[def.id] = entry
		entry.main.Activated:Connect(function()
			send(entry.mainAction, def.id)
		end)
		entry.second.Activated:Connect(function()
			send(entry.secondAction, def.id)
		end)
	end

	for index, district in Districts.list do
		local column, row = (index - 1) % 2, (index - 1) // 2
		local place = button(places, {
			Name = district.id,
			Position = UDim2.new(column * 0.5, 6, 0, row * 52),
			Size = UDim2.new(0.5, -12, 0, 48),
			BackgroundColor3 = ROW,
			Text = `{district.emoji} {district.name}`,
			TextSize = 13,
		})
		place.Activated:Connect(function()
			map.Visible = false
			send("travel", district.id)
		end)
	end

	self.toast = label(gui, {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.74),
		Size = UDim2.fromOffset(340, 36),
		TextSize = 24,
		TextStrokeTransparency = 0,
		ZIndex = 3,
	})

	openButton.Activated:Connect(function()
		map.Visible = false
		panel.Visible = not panel.Visible
	end)
	mapButton.Activated:Connect(function()
		panel.Visible = false
		map.Visible = not map.Visible
	end)
	home.Activated:Connect(function()
		panel.Visible = false
		map.Visible = false
		send("home", "")
	end)
	local running = false
	run.Activated:Connect(function()
		running = not running
		run.BackgroundColor3 = if running then GREEN else GRAY
		sprint(running)
	end)
	quantity.Activated:Connect(function()
		self.quantity = self.quantity % #QUANTITIES + 1
		quantity.Text = QUANTITIES[self.quantity].label
		if self.state then
			self:update(self.state)
		end
	end)

	return self
end

local function updateRow(self: any, position: number, def: any, state: any)
	local row = self.rows[def.id]
	local business = state.businesses[def.id]

	if not business then
		local previous = Catalog.list[position - 1]
		local locked = previous ~= nil and not state.businesses[previous.id]
		local cost = Economy.cost(def.order)
		row.name.Text = `{if locked then "🔒" else def.emoji} {def.name}`
		row.info.Text = if locked then "Abrí el anterior primero" else "Cerrado"
		row.mainAction = "open"
		row.main.Text = `Abrir\n{Format.money(cost)}`
		row.main.BackgroundColor3 = if not locked and state.cash >= cost then GREEN else GRAY
		row.second.Visible = false
		return
	end

	row.name.Text = `{def.emoji} {def.name} · Nv {business.level}`
	row.info.Text = if business.staff
		then Format.rate(Rules.staffRate(def, business)) .. " solo"
		else "Atendelo para ganar"

	local choice = QUANTITIES[self.quantity]
	row.mainAction = choice.action
	if business.level >= Balance.maxLevel then
		row.main.Text = "Nivel máximo"
		row.main.BackgroundColor3 = GRAY
	else
		local count, cost = Economy.upgradePlan(def.order, business.level, choice.value, state.cash)
		local levels = if choice.value == 1 then "" else ` +{math.max(count, 1)}`
		row.main.Text = `Mejorar{levels}\n{Format.money(cost)}`
		row.main.BackgroundColor3 = if count > 0 and state.cash >= cost then GREEN else GRAY
	end

	-- el segundo boton es la proxima compra unica: cartel y despues empleado
	row.second.Visible = true
	if def.extra and not business.extra then
		row.secondAction = "extra"
		row.second.Text = `{def.extra.name}\n{Format.money(def.extra.cost)}`
		row.second.BackgroundColor3 = if state.cash >= def.extra.cost then BLUE else GRAY
	elseif not business.staff then
		row.secondAction = "hire"
		row.second.Text = `Contratar\n{Format.money(def.hireCost)}`
		row.second.BackgroundColor3 = if state.cash >= def.hireCost then BLUE else GRAY
	else
		row.secondAction = "hire"
		row.second.Text = "Con empleado"
		row.second.BackgroundColor3 = GRAY
	end
end

function UIController.update(self: any, state: any)
	self.state = state
	self.cash.Text = Format.money(state.cash)
	self.rate.Text = if state.perSecond > 0 then "Automático: " .. Format.rate(state.perSecond) else "Atendé para ganar"

	local goal = Goals.next(state)
	if goal then
		-- un jugador nuevo no sabe que las compras estan detras del boton
		local affordable = state.cash >= goal.cost
		self.goal.Text = if affordable then "¡Ya te alcanza! Tocá Imperio" else `{goal.text} · {Format.money(goal.cost)}`
		self.openButton.Text = if affordable then "¡Comprar!" else "Imperio"
		self.openButton.BackgroundColor3 = if affordable then GREEN else BLUE
		self.fill.Size = UDim2.fromScale(math.clamp(state.cash / goal.cost, 0, 1), 1)
	else
		self.goal.Text = "¡Tu imperio está completo!"
		self.openButton.Text = "Imperio"
		self.openButton.BackgroundColor3 = BLUE
		self.fill.Size = UDim2.fromScale(1, 1)
	end

	for position, def in Catalog.list do
		updateRow(self, position, def, state)
	end
end

local MESSAGES: { [string]: string } = {
	sale = "+{amount}",
	tip = "Propina +{amount}",
	perfect = "¡Perfecto! +{amount}",
	ok = "+{amount}",
	burnt = "¡Se quemó!",
	early = "Todavía está crudo",
	bake_start = "Horneando…",
	progress = "{verb} {taps}",
	restock = "Góndola llena",
	open = "¡Negocio abierto!",
	upgrade = "¡Mejorado!",
	extra = "¡Ahora llegan más clientes!",
	hire = "¡Empleado contratado!",
	money = "Te falta plata",
	locked = "Abrí el anterior primero",
}

function UIController.feedback(self: any, id: string, result: any)
	local def = Catalog.byId[id]
	if not def then
		return
	end
	local template = (def.texts and def.texts[result.kind]) or MESSAGES[result.kind]
	if not template then
		return
	end
	local text = string.gsub(template, "{amount}", Format.money(result.amount))
	text = string.gsub(text, "{verb}", def.progressText or def.action)
	text = string.gsub(text, "{taps}", if result.taps and def.taps then `{result.taps}/{def.taps}` else "")

	self.toastId += 1
	local current = self.toastId
	self.toast.Text = text
	self.toast.TextTransparency = 0
	self.toast.TextStrokeTransparency = 0
	task.delay(1, function()
		if self.toastId == current then
			TweenService:Create(self.toast, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

return UIController
