-- Genera world/Mundo.rbxmx a partir de world/Layout.luau:  lune run tools/world
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local pieces = require("../world/Layout")

local Instance, Enum = roblox.Instance, roblox.Enum

local world = Instance.new("Model")
world.Name = "Mundo"
local groups = {}

local function groupFor(name)
	if not groups[name] then
		groups[name] = Instance.new("Folder")
		groups[name].Name = name
		groups[name].Parent = world
	end
	return groups[name]
end

local function addSign(part, text, face)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Texto" .. face
	gui.Face = Enum.NormalId[face]
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 25
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = roblox.UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = if part.Color.R > 0.5 then roblox.Color3.new(0, 0, 0) else roblox.Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
end

for _, piece in pieces do
	local part = Instance.new("Part")
	part.Name = piece.name
	part.Anchored = true
	part.Shape = Enum.PartType[piece.shape or "Block"]
	part.Size = roblox.Vector3.new(table.unpack(piece.size))
	local rot = piece.rot or { 0, 0, 0 }
	part.CFrame = roblox.CFrame.new(table.unpack(piece.pos))
		* roblox.CFrame.Angles(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
	part.Color = roblox.Color3.fromRGB(table.unpack(piece.color))
	part.Material = Enum.Material[piece.material or "SmoothPlastic"]
	part.Transparency = piece.transparency or 0
	part.CanCollide = piece.collide ~= false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = groupFor(piece.group)
	if piece.sign then
		for _, face in piece.faces or { "Front" } do
			addSign(part, piece.sign, face)
		end
	end
end

fs.writeFile("world/Mundo.rbxmx", roblox.serializeModel({ world }, true))
print(`Mundo: {#pieces} piezas`)
