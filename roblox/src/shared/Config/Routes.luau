--!strict
-- Circuitos cerrados para el transito y los peatones de adorno (x, z).
local function loop(x1: number, z1: number, x2: number, z2: number): { { number } }
	return { { x1, z1 }, { x2, z1 }, { x2, z2 }, { x1, z2 } }
end

return {
	cars = {
		loop(-314, -224, 314, 224),
		loop(-326, -236, 326, 236),
		loop(-754, -224, -326, 224),
		loop(326, -224, 754, 224),
		loop(-314, 236, 314, 554),
		loop(-314, -554, 314, -236),
		loop(-1146, -554, -326, 554),
		loop(326, -554, 766, 554),
	},
	people = {
		loop(-296, -30, 296, 30),
		loop(-740, -30, -345, 30),
		loop(345, -30, 740, 30),
		loop(-290, 262, 290, 528),
		loop(-290, -528, 290, -262),
		loop(-290, 592, 290, 860),
		loop(-296, -212, 296, -150),
		loop(-296, 150, 296, 212),
	},
}
