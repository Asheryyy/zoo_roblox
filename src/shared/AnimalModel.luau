-- Builds low-poly animal Models from parts. A hybrid takes its body plan from one parent
-- (legs, neck, stripes, spots, tail) and its head from the other (mane, trunk, beak, ears).
-- Local space: ground at y = 0, facing +Z (towards the visitors).
local Zoo = require(script.Parent.Zoo)
local Genes = require(script.Parent.Genes)

local BLACK = { 25, 25, 25 }
local WHITE = { 245, 245, 245 }

-- Visual spec per species id. Sizes in studs at scale 1.
local SPECS = {
 Tiger={plan="quad",body={2.6,2.5,5},leg=1.7,neck=.3,head={2,2,2},second=BLACK,stripes=true,tail=true,headExtra="ears"},
 Parrot={plan="upright",body={1.6,2,1.6},leg=.6,neck=0,head={1.5,1.5,1.6},second={45,163,214},wings=true,noArms=true,headExtra="beak"},
 Fennec={plan="quad",body={1.7,1.7,3},leg=1.2,neck=.3,head={1.7,1.5,1.6},second=WHITE,tail=true,headExtra="fox"},
 PolarBear={plan="quad",body={3.8,3.2,5.6},leg=1.8,neck=.2,head={2.5,2.4,2.5},second=BLACK,headExtra="bear"},
 Turtle={plan="quad",body={3.3,1.3,4},leg=.5,neck=0,head={1.5,1.2,1.5},second={44,108,87},shell=true},
 LavaDragon={plan="quad",body={3,3,6},leg=2,neck=1,head={2,1.8,2.5},second={255,97,25},tail=true,stripes=true,wings=true,headExtra="dragon"},
 Raptor={plan="quad",body={2.5,2.7,5},leg=2.2,neck=1.1,head={2,1.7,3},second={243,189,63},tail=true,crest=true,headExtra="rex"},
	Monkey = {
		plan = "upright", body = { 2, 2.4, 1.6 }, leg = 1.2, neck = 0, head = { 1.6, 1.5, 1.4 },
		second = { 225, 185, 145 }, tail = true, headExtra = "monkey",
	},
	Penguin = {
		plan = "upright", body = { 2, 2.8, 1.8 }, leg = 0.4, neck = 0, head = { 1.4, 1.3, 1.3 },
		second = WHITE, belly = true, headExtra = "beak",
	},
	Zebra = {
		plan = "quad", body = { 2.4, 2.4, 5 }, leg = 2.6, neck = 1.6, head = { 1.1, 1.3, 2.2 },
		second = BLACK, stripes = true, tail = true, headExtra = "ears",
	},
	Lion = {
		plan = "quad", body = { 2.6, 2.4, 4.6 }, leg = 1.8, neck = 0.4, head = { 2, 2, 2 },
		second = { 140, 80, 30 }, tail = true, headExtra = "mane",
	},
	Giraffe = {
		plan = "quad", body = { 2.4, 2.6, 4 }, leg = 4, neck = 6, head = { 1, 1.1, 2 },
		second = { 120, 70, 30 }, spots = true, tail = true, headExtra = "ossicones",
	},
	Elephant = {
		plan = "quad", body = { 5, 4.4, 7 }, leg = 3, neck = 0, head = { 3.4, 3.4, 3 },
		second = WHITE, tail = true, headExtra = "trunk",
	},
	Hippo = {
		plan = "quad", body = { 4.6, 3.6, 6.4 }, leg = 1.4, neck = 0, head = { 3, 2.4, 3.2 },
		second = { 230, 170, 180 }, tail = true, headExtra = "ears",
	},
	Rhino = {
		plan = "quad", body = { 4, 3.4, 6.8 }, leg = 2, neck = 0.3, head = { 2, 2, 3.4 },
		second = { 230, 225, 210 }, tail = true, headExtra = "rhino",
	},
	Mammoth = {
		plan = "quad", body = { 6, 5.4, 8 }, leg = 3.4, neck = 0, head = { 3.8, 3.8, 3.2 },
		second = { 245, 235, 210 }, tail = true, headExtra = "trunk",
	},
	Unicorn = {
		plan = "quad", body = { 2.4, 2.4, 5 }, leg = 2.8, neck = 1.8, head = { 1.1, 1.3, 2.2 },
		second = { 255, 130, 220 }, tail = true, headExtra = "unicorn",
	},
	Dragon = {
		plan = "quad", body = { 3, 2.8, 6 }, leg = 2.2, neck = 1.4, head = { 1.6, 1.4, 2.6 },
		second = { 255, 190, 60 }, tail = true, wings = true, headExtra = "dragon",
	},
	Phoenix = {
		plan = "upright", body = { 2.2, 3, 2 }, leg = 1, neck = 0, head = { 1.4, 1.3, 1.4 },
		second = { 255, 220, 70 }, wings = true, noArms = true, headExtra = "phoenix",
	},
	GoldenDragon = {
		plan = "quad", body = { 4.8, 4.5, 9.6 }, leg = 3.5, neck = 2.2, head = { 2.6, 2.2, 4.2 },
		second = { 255, 120, 30 }, tail = true, wings = true, headExtra = "dragon",
	},
}

local AnimalModel = {}

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function inheritedDetails(add, b, bodyY, gen, mutation, wings, s2)
	local crest = mutation == "Lava" and {255,94,32} or mutation == "Ice" and {196,253,255} or {255,205,78}
	if gen >= 2 or mutation == "Ice" or mutation == "Lava" then
		for i=-1,1 do
			local height = b[2] * (i==0 and .46 or .28)
			add("Spine",{.38,height,.45},CFrame.new(0,bodyY+b[2]/2+height*.35,i*b[3]*.22)
				*CFrame.Angles(-.38,0,0),crest,nil,mutation and Enum.Material.Neon or Enum.Material.Metal)
		end
	end
	if gen >= 3 then
		for _,side in {-1,1} do
			for j=-1,1 do
				add("Rune",{.08,b[2]*.31,.25},CFrame.new(side*b[1]/2,bodyY,j*b[3]*.21)
					*CFrame.Angles(.65,0,0),crest,nil,Enum.Material.Neon)
			end
		end
	end
	if wings then
		-- thin plates leaning out 30 degrees from the top of the body; the client flaps them around their bottom edge
		local span, tilt = b[2] * 1.3, math.rad(30)
		for _, sx in { -1, 1 } do
			local up = Vector3.new(sx * math.sin(tilt), math.cos(tilt), 0)
			local base = Vector3.new(sx * b[1] * 0.4, bodyY + b[2] / 2, 0)
			local wing = add("Wing", { 0.2, span, b[3] * 0.7 }, CFrame.new(base + up * span / 2) * CFrame.Angles(0, 0, -sx * tilt), s2)
			wing:SetAttribute("Flap", sx)
		end
	end
	return crest
end

-- look = { body = speciesId, head = speciesId }; color = {r,g,b}
-- Returns a Model whose pivot sits on the ground under the animal.
-- aura: legendary/mythic animals sparkle
local function buildBase(look, color, scale, mutant, aura, gen, mutation)
	gen = gen or 0
	local bodySpec = SPECS[look.body] or SPECS.Lion
	local headSpec = SPECS[look.head] or SPECS.Lion
	local model = Instance.new("Model")
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- clients need every limb to animate it

	local onHead = false
	local function add(name, size, pos, c, shape, material)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = true
		p.CanTouch = false
		if onHead then p:SetAttribute("OnHead", true) end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Size = Vector3.new(size[1], size[2], size[3])
		p.CFrame = typeof(pos) == "CFrame" and pos or CFrame.new(pos)
		p.Color = rgb(c or color)
		p.Material = material or Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end

	local builder = look.body == "Lion" and require(script.Parent.FireLion) or require(script.Parent.StuddedPets)[look.body]
	if builder then
		local glow = mutation == "Glow" or (mutant and not mutation)
		local root = builder(add, (gen > 0 or mutation or mutant) and color or nil, glow)
		root.PivotOffset = CFrame.new(-root.Position)
		model.PrimaryPart = root
		model:SetAttribute("Mutation", mutation)
		model:SetAttribute("Species", look.head)
		if gen > 0 or look.wings then
			local size = root.Size
			inheritedDetails(add, {size.X,size.Y,size.Z}, root.Position.Y, gen, mutation, look.wings, bodySpec.second)
		end
		if aura or glow or mutation == "Ice" or mutation == "Lava" then
			local tint = mutation == "Ice" and Color3.fromRGB(196,253,255) or Color3.fromRGB(255,128,35)
			local sparks = Instance.new("Sparkles")
			sparks.SparkleColor = tint
			sparks.Parent = root
			local light = Instance.new("PointLight")
			light.Color = tint
			light.Range = 14
			light.Parent = root
		end
		if scale ~= 1 then model:ScaleTo(scale) end
		return model
	end

	local b, leg = bodySpec.body, bodySpec.leg
	local bodyY = leg + b[2] / 2
	local root = add("Body", b, Vector3.new(0, bodyY, 0), color, nil, (mutation == "Glow" or (mutant and not mutation)) and Enum.Material.Neon or nil)
	root.PivotOffset = CFrame.new(0,-bodyY,0)
	model.PrimaryPart = root
	model:SetAttribute("Mutation", mutation)
	model:SetAttribute("Species", look.head)
	local crest = inheritedDetails(add, b, bodyY, gen, mutation, bodySpec.wings or look.wings, bodySpec.second)

	local h = headSpec.head
	local headPos
	if bodySpec.plan == "quad" then
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local l = add("Leg", { 0.7, leg, 0.7 }, Vector3.new(sx * (b[1] / 2 - 0.4), leg / 2, sz * (b[3] / 2 - 0.6)))
				l:SetAttribute("Swing", sx * sz > 0 and 1 or -1) -- diagonal pairs move together
			end
		end
		local neckTop = leg + b[2] * 0.8 + bodySpec.neck
		if bodySpec.neck > 0 then
			add("Neck", { 0.9, bodySpec.neck + 0.6, 0.9 }, Vector3.new(0, leg + b[2] * 0.8 + bodySpec.neck / 2, b[3] / 2 - 0.5))
		end
		headPos = Vector3.new(0, neckTop + h[2] * 0.2, b[3] / 2 + h[3] / 2 - 0.4)
		if bodySpec.tail then
			add("Tail", { 0.3, 0.3, 1.6 }, CFrame.new(0, leg + b[2] * 0.75, -b[3] / 2 - 0.6) * CFrame.Angles(math.rad(35), 0, 0))
		end
	else
		for _, sx in { -1, 1 } do
			add("Leg", { 0.6, leg, 0.6 }, Vector3.new(sx * b[1] / 4, leg / 2, 0)):SetAttribute("Swing", sx)
			if not bodySpec.noArms then
				-- arms swing against the leg on the same side
				add("Arm", { 0.35, b[2] * 0.6, 0.6 }, Vector3.new(sx * (b[1] / 2 + 0.15), leg + b[2] * 0.55, 0)):SetAttribute("Swing", -sx)
			end
		end
		headPos = Vector3.new(0, leg + b[2] + h[2] / 2 - 0.1, 0)
		if bodySpec.tail then
			add("Tail", { 0.3, 0.3, 1.4 }, CFrame.new(0, leg + b[2] * 0.3, -b[3] / 2 - 0.5) * CFrame.Angles(math.rad(-30), 0, 0))
		end
	end

	-- body patterns use the body species' second color
	local s2 = bodySpec.second
	if bodySpec.shell then
 add("Shell",{3.8,2,4.4},Vector3.new(0,bodyY+.55,0),s2,Enum.PartType.Ball)
 for i=-1,1 do add("Plate",{1.5,.35,.95},Vector3.new(0,bodyY+1.45-.15*math.abs(i),i),{114,146,70}) end
 elseif bodySpec.crest then
 for i=1,5 do add("Plate",{.42,1,.55},Vector3.new(0,bodyY+1.6,i-3),s2) end
 end
 if bodySpec.stripes then
		for i = 1, 4 do
			add("Stripe", { b[1] + 0.06, b[2] + 0.06, 0.35 }, Vector3.new(0, bodyY, -b[3] / 2 + i * b[3] / 5), s2)
		end
	end
	if bodySpec.spots then
		for _, sx in { -1, 1 } do
			for _, o in { { -0.5, -1.2 }, { 0.5, 0 }, { -0.4, 1.2 }, { 0.6, -0.6 } } do
				add("Spot", { 0.08, 0.6, 0.7 }, Vector3.new(sx * (b[1] / 2 + 0.02), bodyY + o[1], o[2]), s2)
			end
		end
	end
	if bodySpec.belly then
		add("Belly", { b[1] * 0.75, b[2] * 0.8, 0.1 }, Vector3.new(0, bodyY, b[3] / 2 + 0.03), s2)
	end

	-- head and its features use the head species' second color
	onHead = true
	local faceColor = gen > 0 and Zoo.AnimalById[look.head].color or color
	add("Head", h, headPos,faceColor)
	local front = headPos.Z + h[3] / 2
	for _, sx in { -1, 1 } do
		add("Eye", { 0.3, 0.3, 0.3 }, Vector3.new(sx * h[1] * 0.25, headPos.Y + h[2] * 0.15, front), BLACK, Enum.PartType.Ball)
	end
	for _,sx in {-1,1} do
		add("Glint",{.11,.11,.11},Vector3.new(sx*h[1]*.25+.04,headPos.Y+h[2]*.15+.05,front+.13),WHITE,Enum.PartType.Ball)
	end
	local hs2, extra = headSpec.second, headSpec.headExtra
	if extra=="fox" or extra=="bear" then
 for _,sx in {-1,1} do
 add("Ear",{.82,extra=="fox" and 1.85 or .72,.45},CFrame.new(headPos+Vector3.new(sx*h[1]*.4,h[2]*.57,0))*CFrame.Angles(0,0,-sx*.35),faceColor)
 end
 add("Snout",{1,.65,.8},Vector3.new(0,headPos.Y-.32,front+.19),WHITE)
 add("Nose",{.43,.27,.24},Vector3.new(0,headPos.Y-.2,front+.62),BLACK)
 elseif extra=="rex" then
 for i=-1,1 do add("Tooth",{.25,.4,.2},Vector3.new(i*.55,headPos.Y-.86,front),WHITE) end
 elseif extra == "mane" then
		for i=1,10 do
			local t = i*math.pi/5
			add("Mane",{1.05,1.08,1.18},CFrame.new(headPos+Vector3.new(math.sin(t)*1.18,math.cos(t)*1.18,-.4))*CFrame.Angles(0,0,-t),i%2==0 and hs2 or {181,96,37})
		end
		for _,sx in {-1,1} do
			add("Muzzle",{.81,.64,.5},Vector3.new(.31*sx,headPos.Y-.32,front+.1),{255,224,162},Enum.PartType.Ball)
			add("Ear",{.64,.64,.36},headPos+Vector3.new(sx*.9,.92,.2),faceColor,Enum.PartType.Ball)
		end
		add("Nose",{.45,.3,.26},Vector3.new(0,headPos.Y-.12,front+.36),BLACK,Enum.PartType.Ball)
	elseif extra == "trunk" then
		local length = math.min(h[2]*1.3,headPos.Y-.18)
		add("Trunk", { .8,length,.8 }, Vector3.new(0,headPos.Y-length/2+.1,front+.3),faceColor)
		for _, sx in { -1, 1 } do
			add("Ear", { 0.2, h[2] * 1.1, h[3] * 1.1 }, Vector3.new(sx * (h[1] / 2 + 0.15), headPos.Y, headPos.Z - 0.3))
			add("Tusk", { 0.25, 0.25, 1.1 }, Vector3.new(sx * 0.7, headPos.Y - h[2] * 0.35, front + 0.4), hs2)
		end
	elseif extra == "beak" then
		add("Beak", { 0.5, 0.3, 0.7 }, Vector3.new(0, headPos.Y - h[2] * 0.1, front + 0.3), { 255, 160, 40 })
	elseif extra == "ossicones" then
		for _, sx in { -1, 1 } do
			add("Horn", { 0.25, 0.7, 0.25 }, Vector3.new(sx * h[1] * 0.25, headPos.Y + h[2] / 2 + 0.35, headPos.Z - h[3] * 0.2), hs2)
		end
	elseif extra == "monkey" then
		add("Face", { h[1] * 0.7, h[2] * 0.6, 0.1 }, Vector3.new(0, headPos.Y - h[2] * 0.1, front + 0.02), hs2)
		for _, sx in { -1, 1 } do
			add("Ear", { 0.7, 0.7, 0.7 }, Vector3.new(sx * (h[1] / 2 + 0.2), headPos.Y + h[2] * 0.1, headPos.Z), hs2, Enum.PartType.Ball)
		end
	elseif extra == "unicorn" then
		add("Horn", { 0.3, 1.6, 0.3 }, CFrame.new(0, headPos.Y + h[2] / 2 + 0.6, front - 0.5) * CFrame.Angles(math.rad(30), 0, 0), { 255, 215, 80 }, nil, Enum.Material.Neon)
		add("Mane", { 0.4, 0.7, h[3] * 0.9 }, Vector3.new(0, headPos.Y + h[2] / 2 + 0.2, headPos.Z - 0.2), hs2)
	elseif extra == "dragon" then
		for _, sx in { -1, 1 } do
			add("Horn", { 0.3, 1.3, 0.3 }, CFrame.new(sx * h[1] * 0.3, headPos.Y + h[2] / 2 + 0.4, headPos.Z - h[3] * 0.3) * CFrame.Angles(math.rad(-40), 0, 0), hs2)
		end
	elseif extra == "phoenix" then
		add("Beak", { 0.5, 0.3, 0.7 }, Vector3.new(0, headPos.Y - h[2] * 0.1, front + 0.3), hs2)
		add("Crest", { 0.2, 1, 1 }, Vector3.new(0, headPos.Y + h[2] / 2 + 0.4, headPos.Z - 0.2), hs2, nil, Enum.Material.Neon)
	elseif extra == "rhino" then
		add("Horn", { 0.6, 1.8, 0.6 }, CFrame.new(0, headPos.Y + h[2] * 0.3, front - 0.4) * CFrame.Angles(math.rad(25), 0, 0), hs2)
		add("Horn", { 0.4, 0.9, 0.4 }, CFrame.new(0, headPos.Y + h[2] * 0.45, front - 1.3) * CFrame.Angles(math.rad(20), 0, 0), hs2)
	elseif extra == "ears" then
		for _, sx in { -1, 1 } do
			add("Ear", { 0.3, 0.7, 0.3 }, Vector3.new(sx * h[1] * 0.3, headPos.Y + h[2] / 2 + 0.3, headPos.Z - h[3] * 0.3))
		end
	end

	if aura or mutation == "Glow" or mutation == "Lava" or mutation == "Ice" then
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = rgb(mutation and crest or hs2)
		sparkles.Parent = root
		local light = Instance.new("PointLight")
		light.Color = rgb(mutation and crest or hs2)
		light.Range = 14
		light.Parent = root
	end

	-- The PrimaryPart pivot remains on the floor when scaling.
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	return model
end

-- Cache only the unscaled head pieces. A baby owns its own copies for animation.
local heads = {}
local function headTemplate(id)
	if heads[id] then return heads[id] end
	local donor = buildBase({body=id,head=id}, Zoo.AnimalById[id].color, 1)
	local head = donor.Head
	local origin = head.Position
	local parts = {}
	local depth = 0
	for _, p in donor:GetChildren() do
		if p:GetAttribute("OnHead") then
			p.Parent = nil
			p.CFrame = p.CFrame - origin
			table.insert(parts,p)
			depth = math.max(depth, p.Size.Y/2 - p.Position.Y)
		end
	end
	donor:Destroy()
	heads[id] = {parts=parts, size=head.Size, depth=depth}
	return heads[id]
end

local function assemble(look, color, scale, mutant, aura, gen, mutation)
	if look.body == look.head then
		return buildBase(look, color, scale, mutant, aura, gen, mutation)
	end

	local body = {body=look.body, head=look.body, wings=look.wings}
	local model = buildBase(body, color, 1, mutant, aura, gen, mutation)
	local donor = headTemplate(look.head)
	local socket = model.Head
	local center = socket.Position
	local size = socket.Size
	-- Match the width at the neck. Keep long trunks and large manes off the ground.
	local ratio = math.min(size.X / donor.size.X, size.Y * 1.2 / donor.size.Y,
		(center.Y - .12) / donor.depth)
	local rise = (donor.size.Y * ratio - size.Y) * .18
	local forward = (donor.size.Z * ratio - size.Z) * .32
	if look.body == "Lion" then forward -= .54 end
	if look.head == "Lion" and look.body ~= "Penguin" then forward += .48 * ratio end
	local target = Vector3.new(0, math.max(center.Y + rise, donor.depth*ratio + .12), center.Z + forward)
	for _, p in model:GetChildren() do
		if p:GetAttribute("OnHead") then p:Destroy() end
	end
	for _, template in donor.parts do
		local part = template:Clone()
		part.Size = template.Size * ratio
		part.CFrame = CFrame.new(target + template.Position * ratio) * template.CFrame.Rotation
		part.Parent = model
	end
	model:SetAttribute("Species", look.head)
	if scale ~= 1 then model:ScaleTo(scale) end
	return model
end

local eyes={Color3.fromRGB(38,26,40),Color3.fromRGB(20,100,139),Color3.fromRGB(27,125,92),Color3.fromRGB(166,82,211)}
function AnimalModel.build(look,color,scale,mutant,aura,gen,mutation)
	local m=assemble(look,color,scale,mutant,aura,gen,mutation)
	local t=look.traits
	if not t then return m end
	local head,body=m:FindFirstChild("Head"),m.PrimaryPart
	for _,p in m:GetChildren() do
		if p.Name=="Eye" then p.Color=eyes[t.eye+1] end
	end
	local function extra(name,base,size,cf,tint)
		local p=Instance.new("Part")
		p.Name,p.Size,p.CFrame,p.Color=name,size,base.CFrame*cf,tint
		p.Anchored,p.CanCollide,p.CanTouch=true,false,false
		p.Parent=m
		return p
	end
	if head and t.horn>0 and not m:FindFirstChild("Horn") then
		local h=head.Size
		for _,side in {-1,1} do
			local horn=extra("Horn",head,Vector3.new(.14,.55,.15)*h.X,CFrame.new(side*h.X*.28,h.Y*.6,0)*CFrame.Angles(-.3,0,-side*.2),Color3.fromRGB(255,219,130))
			horn:SetAttribute("OnHead",true)
		end
	end
	if body and t.tail>0 and not m:FindFirstChild("Tail") then
		local d=body.Size.Z
		extra("Tail",body,Vector3.new(.09,.09,.48)*d,CFrame.new(0,0,-.69*d)*CFrame.Angles(.5,0,0),body.Color)
	end
	return m
end

-- Size multiplier from the animal's (blended) size relative to its body species
function AnimalModel.scaleFor(animal)
	local base = Zoo.AnimalById[animal.look.body] or Zoo.AnimalById.Lion
	local function avg(s)
		return (s[1] + s[2] + s[3]) / 3
	end
	local factor = animal.mutation == "Tiny" and .62 or animal.mutation == "Giant" and 1.5 or 1
	local tier = Genes.tier(animal.gen or 0, animal.dna and animal.dna.secret)
	local size = math.clamp(avg(animal.size) / avg(base.size)*factor*(animal.dna and animal.dna.height/100 or 1),.55,1.8)
	if tier==1 then return size end
	if animal.mutation~="Tiny" then size=math.max(1,size) end
	return math.min(2.35,size * (tier==3 and 1.45 or 1.2))
end

return AnimalModel
