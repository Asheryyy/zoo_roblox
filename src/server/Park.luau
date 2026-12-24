-- All scenery is non-interactive. Keep the centre of the egg plaza and plots clear.
local Park = {}
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local wood, sand, jade = rgb(113, 68, 47), rgb(246, 208, 143), rgb(29, 112, 98)
local M = Enum.Material
local cream, gold, coral = rgb(255,249,226), rgb(255,202,48), rgb(255,111,85)

local function part(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Anchored = name, true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.Size, p.CFrame, p.Color = size, cf, color
	p.Material = material or M.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Parent = parent
	return p
end

local function disc(parent, name, x, y, z, diameter, height, color, material)
	return part(
		parent,
		name,
		V(height, diameter, diameter),
		C(x, y, z) * CFrame.Angles(0, 0, math.pi / 2),
		color,
		material,
		Enum.PartType.Cylinder
	)
end

local function paw(parent,cf,size,color)
	local function pad(x,z,w,d)
		part(parent,"Print",V(w*size,.05,d*size),cf*C(x*size,0,z*size),color,nil,Enum.PartType.Ball)
	end
	pad(0,.33,1.55,1.06)
	for i=-1,1 do pad(i*.72,-.58+.2*math.abs(i),.53,.68) end
end

function Park.gate(z, width)
	local base = z.cf * C(0, 0, width / 2)
	local function beam(name, x, y, w, h, d, color)
		return part(z.model, name, V(w, h, d), base * C(x, y, 0), color, M.Wood)
	end
	for _, side in { -1, 1 } do
		beam("Pillar", side * 12, 6, 2, 12, 2, wood)
		beam("Plinth", side * 12, 1, 3, 2, 3, sand)
		beam("Cap", side * 12, 10, 3, 1, 3, sand)
		local lamp=beam("Lantern",side*9,9.8,1.4,2,1.4,gold)
		lamp.Material=M.Neon
		local glow=Instance.new("PointLight",lamp)
		glow.Color,glow.Range,glow.Brightness=gold,15,1.6
		beam("LampBase",side*9,8.7,1.7,.3,1.7,jade)
		beam("Planter",side*16,1,5,2,3,jade)
		beam("Rim",side*16,2,5.3,.4,3.3,cream)
		for j=-1,1 do
			local x=side*(16+j*1.4)
			part(z.model,"Shrub",V(2,2.4,2.4),base*C(x,2.6,0),rgb(83,181,86),nil,Enum.PartType.Ball)
			part(z.model,"Bloom",V(1,1,1),base*C(x,3.6,.55),j==0 and gold or coral,nil,Enum.PartType.Ball)
		end
		for j=1,4 do
			local x=side*(1.1+j*1.62)
			local flag=beam("Bunting",x,10.6,1.32,1.32,.2,j%2==0 and gold or coral)
			flag.CFrame*=CFrame.Angles(0,0,math.pi/4)
		end
	end
	local gate = beam("Gate", 0, 12, 28, 2.4, 3, wood)
	beam("Eaves", 0, 13.4, 32, 0.6, 6, sand)
	beam("Roof", 0, 14.3, 31, 1.4, 5.8, jade)
	beam("Ridge", 0, 15.4, 28, 1, 3, jade)
	for i=-3,3 do
		part(z.model,"RoofTrim",V(.45,1.6,6),base*C(i*4,14.32,0),cream)
	end
	for i=0,3 do
		paw(z.model,base*C((i%2-.5)*3,.18,-12-i*4),1.25,cream)
	end
	for _, side in { -1, 1 } do
		part(z.model, "Paw", V(2, 1.6, 0.4), base * C(0, 11.7, side * 1.5), sand, nil, Enum.PartType.Ball)
		for x = -1, 1 do
			part(
				z.model,
				"Toe",
				V(0.58, 0.65, 0.4),
				base * C(x * 0.8, 12.85 - 0.23 * math.abs(x), side * 1.5),
				sand,
				nil,
				Enum.PartType.Ball
			)
		end
	end
	return gate
end

function Park.perch(z, pos)
	local tree = Instance.new("Model")
	tree.Name = "ClimbingTree"
	local base = C(pos)
	part(tree, "Trunk", V(1.4,10,1.4), base*C(0,5,0),wood,M.Wood)
	part(tree, "Branch", V(5,.6,1), base*C(1,6,0)*CFrame.Angles(0,0,.15),wood,M.Wood)
	part(tree, "Canopy", V(7,5,6), base*C(0,11,0)*CFrame.Angles(.15,.4,.24),rgb(69,153,77),M.Grass)
	part(tree, "Leaves", V(4,4,4), base*C(2.4,9,0)*CFrame.Angles(0,.2,-.25),rgb(126,189,76),M.Grass)
	tree.Parent=z.model.Pens
	return tree
end

function Park.build(zoo)
	local floor = workspace:FindFirstChild("Baseplate")
	if floor and floor:IsA("BasePart") then
		floor.CFrame = C(0, -floor.Size.Y / 2, 0)
		floor.Material, floor.Color = M.Grass, rgb(114, 175, 101)
		floor.TopSurface = Enum.SurfaceType.Smooth
	end
	local park = Instance.new("Folder")
	park.Name = "SafariPark"
	local rng = Random.new(603)
	local function tree(x, z, s)
		local cf = C(x, 0, z)
		part(park, "Trunk", V(1.6, 8, 1.6) * s, cf * C(0, 4 * s, 0), wood, M.Wood)
		local tone = rng:NextNumber()
		if tone>.55 then
			for j=-1,1 do
				part(park,"Fruit",V(1.6,1.6,1.6)*s,cf*C(j*2.8*s,(8.5-math.abs(j))*s,(3+j)*s),j==0 and coral or gold,nil,Enum.PartType.Ball)
			end
		end
		for i = -1, 1 do
			local size = (i == 0 and 8 or 6) * s
			local col = Color3.fromHSV(0.22 + tone * 0.16, 0.58, i == 0 and 0.76 or 0.61)
			part(
				park,
				"Canopy",
				V(size, size, size),
				cf * C(3 * i * s, (i == 0 and 11 or 8) * s, i * s) * CFrame.Angles(0.2, tone, 0.36),
				col,
				M.Grass
			)
		end
	end
	-- A low mosaic leaves the landing and egg pickups clear.
	local diameter=zoo.PLAZA_RADIUS*2
	disc(park,"Border",0,.38,0,diameter+1,.09,jade)
	disc(park,"Inlay",0,.415,0,diameter-1,.06,gold)
	disc(park,"Court",0,.44,0,diameter-3,.06,sand,M.Sandstone)
	disc(park,"Medallion",0,.47,0,17,.06,cream)
	disc(park,"Medallion",0,.5,0,15,.06,jade)
	paw(park,C(0,.54,0),5,gold)
	for i=1,16 do
		local cf=CFrame.Angles(0,i*math.pi/8,0)*C(0,.48,25)
		part(park,"Mosaic",V(2,.06,2),cf*CFrame.Angles(0,math.pi/4,0),i%2==0 and jade or cream)
	end
	local function road(x, z, xx, zz)
		local a, b = V(x, 0.015, z), V(xx, 0.015, zz)
		local n = math.ceil((b - a).Magnitude / 7)
		local axis=CFrame.lookAt(a,b)
		for _,side in {-1,1} do
			part(park,"Kerb",V(.65,.2,(b-a).Magnitude),axis*C(side*6.25,0,-(b-a).Magnitude/2),cream,M.Sandstone)
		end
		for i=2,n-1,5 do
			paw(park,axis*C(0,.06,-i*(b-a).Magnitude/n),1.4,jade)
		end
		for i = 1, n do
			local pos = a:Lerp(b, (i - 0.5) / n)
			part(
				park,
				"Paving",
				V(12, 0.1, (b - a).Magnitude / n - 0.12),
				CFrame.lookAt(pos, pos + b - a),
				i % 2 == 0 and sand or rgb(232, 194, 138),
				M.Sandstone
			)
		end
	end
	for _, c in zoo.PLOT_CENTERS do
		local x, z = c[1], c[2] + zoo.PLOT_SIZE / 2
		local sign = math.sign(x)
		local lane = z + 15
		road(x, z, x, lane)
		road(x, lane, sign * 9, lane)
		if z > 0 then
			road(sign * 9, lane, sign * 9, 23)
		end
		for _, side in { -1, 1 } do
			tree(x + side * 21, z + 9, 1.2)
			tree(x + side * 32, z + 6, 0.82)
		end
	end
	for i = 1, 4 do
		local rot = CFrame.Angles(0, i * math.pi / 2, 0)
		for j = -5, 5 do
			local height = rng:NextNumber(26, 69)
			local cf = rot * C(j * 49, 0, 267) * CFrame.Angles(0, rng:NextNumber(), 0.68)
			part(
				park,
				"Peak",
				V(height, height, height),
				cf,
				j % 2 == 0 and rgb(97, 142, 133) or rgb(111, 151, 127),
				M.Slate
			)
			local pos = rot * V(j * 40, 0, 222)
			tree(pos.X, pos.Z, rng:NextNumber(0.8, 1.6))
		end
	end
	for _, s in { -1, 1 } do
		disc(park, "Shore", s * 187, 0.04, 0, 56, 0.12, sand, M.Sand)
		disc(park, "Lagoon", s * 187, 0.12, 0, 51, 0.14, rgb(50, 181, 197), M.Glass)
		for j = 1, 10 do
			local a = j * math.pi / 5
			local x, z = s * 187 + 30 * math.cos(a), 30 * math.sin(a)
			part(park, "Boulder", V(6, 4, 5), C(x, 1, z) * CFrame.Angles(0.35, a, 0.2), rgb(139, 151, 144), M.Rock)
			if j % 3 == 0 then
				tree(x, z, 1)
			end
		end
		for j = 1, 6 do
			tree(s * 31, j * 26 + 10, rng:NextNumber(0.7, 1.1))
			tree(s * 29, -j * 31 - 14, rng:NextNumber(0.8, 1.4))
		end
	end
	-- Fountain at the north lip so the teleport landing and egg spawns stay open.
	local z = -32
	disc(park, "Basin", 0, 0.55, z, 14, 1.1, sand, M.Sandstone)
	disc(park, "Water", 0, 1.1, z, 12, 0.25, rgb(64, 204, 224), M.Glass)
	disc(park, "Stem", 0, 2.6, z, 2, 3, jade)
	disc(park, "Bowl", 0, 4, z, 7, 0.65, sand)
	local jet = disc(park, "Spring", 0, 4.4, z, 1, 0.4, rgb(106, 231, 255))
	local water = Instance.new("ParticleEmitter")
	water.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	water.EmissionDirection = Enum.NormalId.Right
	water.Color = ColorSequence.new(rgb(153, 235, 255))
	water.Speed, water.Lifetime, water.Rate = NumberRange.new(16, 20), NumberRange.new(1.4), 55
	water.SpreadAngle, water.Acceleration = Vector2.new(19, 19), V(0, -32, 0)
	water.Size = NumberSequence.new(0.6)
	water.Parent = jet
	park.Parent = workspace
end

return Park
