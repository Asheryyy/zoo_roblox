-- Private 3D presentation. The server has already granted the animal.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zoo = require(Shared:WaitForChild("Zoo"))
local Genes=require(Shared.Genes)
local Aura=require(script.Parent:WaitForChild("Aura"))
local Animal = require(Shared:WaitForChild("AnimalModel"))
local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local rgb, px, uv = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale
local V = Vector3.new
local white = rgb(255, 251, 231)
local gold = rgb(255, 211, 39)
local mint = rgb(91, 247, 195)
local dark = rgb(14, 44, 45)
local mutations = { Giant = "KHỔNG LỒ", Tiny = "TÍ HON", Glow = "PHÁT SÁNG", Ice = "BĂNG", Lava = "DUNG NHAM", Water="NƯỚC", Rainbow="CẦU VỒNG", Shadow="BÓNG TỐI" }
local function make(class, parent, name, x, y, w, h, color, layer)
	local obj = Instance.new(class)
	obj.Name = name
	obj.AnchorPoint = Vector2.new(0.5, 0.5)
	obj.Position = px(x, y)
	obj.Size = px(w, h)
	obj.BackgroundTransparency = color and 0 or 1
	obj.BackgroundColor3 = color or white
	obj.BorderSizePixel = 0
	obj.ZIndex = layer
	obj.Parent = parent
	return obj
end
local function round(obj)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = obj
	return obj
end
local function label(parent, name, value, y, w, h, color)
	local obj = make("TextLabel", parent, name, 350, y, w, h, nil, 8)
	obj.Font = Enum.Font.GothamBold
	obj.TextColor3 = color
	obj.Text = value
	obj.TextScaled = true
	obj.TextStrokeColor3 = dark
	obj.TextStrokeTransparency = 0.45
	return obj
end
local function pet(parent, data, name)
	local frame = make("ViewportFrame", parent, name, 350, 265, 380, 380, nil, 5)
	frame.Ambient = rgb(203, 205, 222)
	frame.LightColor = rgb(255, 244, 213)
	frame.LightDirection = V(-0.4, -0.7, -1)
	local model = Animal.build(
		data.look,
		data.color,
		data.size and Animal.scaleFor(data) or 1,
		data.mutant,
		data.rarity ~= nil,
		data.gen,
		data.mutation
	)
	model.Parent = frame
	local cf, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 34
	camera.Parent = frame
	frame.CurrentCamera = camera
	local focus = cf.Position
	local distance = math.max(size.Y, size.X, size.Z) * 2.15
	return frame,
		function(angle, zoom)
			local dir = V(math.sin(angle), 0.26, math.cos(angle)).Unit
			camera.CFrame = CFrame.lookAt(focus + dir * distance / zoom, focus)
		end
end
local function fadeEdges(item, rotation)
	local g = Instance.new("UIGradient")
	g.Rotation = rotation
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = item
end

local function spectacle(back, stage, accent, mutant)
	local blue = mutant and rgb(150, 68, 255) or rgb(40, 192, 155)
	back.BackgroundColor3 = Color3.new(1, 1, 1)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(0, 105, 93)),
		ColorSequenceKeypoint.new(0.46, blue:Lerp(dark, 0.45)),
		ColorSequenceKeypoint.new(1, rgb(9, 48, 48)),
	})
	g.Rotation = 90
	g.Parent = back
	local halos = {}
	for i = 1, 8 do
		local d = 220 + 60 * i
		local disc = round(make("Frame", stage, "Aura", 350, 260, d, d, i < 4 and accent or blue, 1))
		disc.BackgroundTransparency = 0.92
		halos[i] = disc
	end
	local stars = {}
	local rng = Random.new(22)
	for i = 1, 58 do
		local x, y = rng:NextNumber(), rng:NextNumber()
		local r = rng:NextInteger(3, 10)
		local star = make("Frame", back, "Star", 0, 0, r, r, i % 2 == 0 and white or accent, 1)
		star.Rotation = 45
		star.Position = uv(x, y)
		stars[i] = star
	end
	local trails = {}
	for i = 1, 26 do
		local line = make("Frame", stage, "Comet", 350, 260, 5, 110, i % 2 == 0 and mint or accent, 3)
		fadeEdges(line, 90)
		trails[i] = line
	end
	local rings = {}
	for i = 1, 3 do
		local hoop = round(make("Frame", stage, "Orbit", 350, 260, 300, 300, nil, 3))
		local stroke = Instance.new("UIStroke", hoop)
		stroke.Color = i == 2 and white or accent
		stroke.Thickness = i == 1 and 4 or 2
		rings[i] = { hoop, stroke }
	end
	local pedestal = make("Frame", stage, "Podium", 350, 396, 0, 0, nil, 4)
	for i = 1, 4 do
		local pad = round(
			make("Frame", pedestal, "Tier", 0, 12 - i * 4, 346 - i * 18, 48 - i * 4, i % 2 == 0 and dark or accent, 1)
		)
		pad.BackgroundTransparency = 0.13
	end
	local burst = make("Frame", stage, "Flare", 350, 260, 1, 1, white, 6)
	fadeEdges(burst, 0)
	local glow = make("Frame", stage, "FlareGlow", 350, 260, 1, 1, accent, 6)
	fadeEdges(glow, 0)
	local function update(t, u, age, collapse)
		local impact = math.exp(-math.max(0, age) * 5)
		local before = age < 0
		local punch = before and collapse or impact
		stage.Position = UDim2.new(0.5, math.sin(t * 84) * punch * 11, 0.5, math.cos(t * 65) * punch * 8)
		pedestal.Visible = not before
		pedestal.Position = px(350, 396 + impact * 48)
		for i, star in stars do
			star.BackgroundTransparency = 0.57 + 0.36 * math.sin(t * 3 + i)
		end
		for i, halo in halos do
			local d = (220 + 60 * i) * (1 + 0.06 * math.sin(t * 3 + i * 0.4) + punch * 0.55)
			halo.Size = px(d, d)
			halo.BackgroundTransparency = 0.935 - punch * 0.09
		end
		for i, line in trails do
			local angle = i * 2.4 + t * (before and 0.5 or 0.08)
			local f = (i * 0.618 + t * 0.7) % 1
			local radius = before and (80 + 590 * (1 - f)) or (220 + 490 * f)
			local len = before and 90 + u * 110 or 80 + impact * 520
			line.Size = px(3 + i % 4 + punch * 6, len)
			line.Position = px(350 + math.sin(angle) * radius, 260 - math.cos(angle) * radius)
			line.Rotation = math.deg(angle)
			line.BackgroundTransparency = math.clamp(0.85 - 0.56 * punch + 0.12 * math.sin(i + t), 0, 1)
		end
		for i, pair in rings do
			local hoop, stroke = pair[1], pair[2]
			if before then
				local radius = (490 + i * 62) * (1 - 0.77 * collapse)
				hoop.Size = px(radius, radius * (0.28 + 0.06 * i))
				hoop.Rotation = math.sin(2 * t + i * 2) * 24
				stroke.Transparency = 0.55 - 0.35 * collapse
			else
				local wave = math.clamp((age - (i - 1) * 0.12) / 0.78, 0, 1)
				local diameter = 110 + 1020 * (1 - (1 - wave) ^ 3)
				hoop.Size = px(diameter, diameter)
				hoop.Rotation = 0
				stroke.Transparency = wave
				stroke.Thickness = 2 + 10 * (1 - wave)
			end
		end
		burst.Size = px(1280 * punch, 4 + 16 * punch)
		glow.Size = px(1450 * punch, 15 + 90 * punch)
		burst.BackgroundTransparency = 1 - punch
		glow.BackgroundTransparency = 1 - punch * 0.46
	end
	return update
end

local function makeStage(screen)
	local back = make("Frame", screen, "Backdrop", 0, 0, 0, 0, dark, 1)
	back.Position = uv(0.5, 0.5)
	back.Size = uv(1, 1)
	back.Active = true
	back.BackgroundTransparency = 1
	Tween:Create(back, TweenInfo.new(0.22), { BackgroundTransparency = 0 }):Play()
	local stage = make("Frame", back, "Stage", 0, 0, 700, 640, nil, 2)
	stage.Position = uv(0.5, 0.5)
	local fit = Instance.new("UIScale", stage)
	local function resize()
		fit.Scale = math.min(back.AbsoluteSize.X / 724, back.AbsoluteSize.Y / 670, 1.7)
	end
	resize()
	back:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	return back, stage
end

local function hatch(screen, animal, rarity)
	local info = Zoo.RarityById[rarity]
	local accent = rgb(table.unpack(info.color))
	local big = rarity == "legendary" or rarity == "mythic"
	local back, stage = makeStage(screen)
	local update = spectacle(back, stage, accent, big)
	local egg = label(stage, "Shell", "🥚", 260, 240, 240, white)
	local child, pose = pet(stage, animal, "Hatchling")
	local title = label(stage, "Rarity", "", 65, 550, 46, accent)
	local name = label(stage, "Species", "", 490, 640, 54, white)
	local reduced = game:GetService("GuiService").ReducedMotionEnabled
	local split = reduced and .25 or big and 3.2 or rarity == "epic" and 2.2 or 1.4
	local start = os.clock()
	repeat
		local t = os.clock() - start
		local age = t - split
		local u = math.min(t / split, 1)
		update(t, u, age, u ^ 5)
		if reduced then stage.Position = uv(.5,.5) end
		child.Visible = age >= 0
		if age < 0 then
			egg.Rotation = reduced and 0 or math.sin(t * (20 + 14*u)) * 25 * u
			egg.Size = px(240 + 60*u, 240 + 60*u)
		else
			if egg.Visible then
				egg.Visible = false
				title.Text = info.icon .. "  " .. info.label
				name.Text = animal.name
			end
			local spring = reduced and 0 or math.exp(-age * 6)
			pose(.6 + (reduced and 0 or .4 * math.sin(age * 2)) + 6 * spring, 1 - .8 * spring * math.cos(age * 13))
			if rarity == "mythic" then title.TextColor3 = Color3.fromHSV(t * .35 % 1, .65, 1) end
		end
		Run.RenderStepped:Wait()
	until os.clock() - start > split + (big and 5 or 2.5)
end

local function show(screen, a, b, baby, isNew, inPen)
	local tier,rank=Genes.tier(baby.gen,baby.dna and baby.dna.secret)
	local reduced = game:GetService("GuiService").ReducedMotionEnabled
	local colors=tier==1 and {mint,rgb(97,194,255),gold} or Aura.colors[tier]
	local accent=colors[1]
	local back, stage = makeStage(screen)
	local update = spectacle(back, stage, accent, baby.mutant or tier==3)
	back.UIGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(10, 12, 46)),
		ColorSequenceKeypoint.new(.53, accent:Lerp(rgb(41, 21, 91), .64)),
		ColorSequenceKeypoint.new(1, rgb(9, 11, 38)),
	})
	local ribbons = {}
	for i, parent in {a,b} do
		local tint = rgb(table.unpack(parent.color)):Lerp(i==1 and mint or gold,.6)
		local trail = {}
		for j=1,16 do
			local spark = round(make("Frame",stage,"Stardust",350,260,1,1,tint,3))
			spark.BackgroundTransparency = .12 + j*.05
			trail[j] = spark
		end
		ribbons[i] = trail
	end
	local function orbit(t, side)
		local u = math.clamp((t-.62)/1.35,0,1)
		local radius = 185*(1-u^4)
		local angle = u*u*math.pi*2
		local depth = math.sin(angle)*side
		return px(350+side*math.cos(angle)*radius,251+depth*radius*.46),depth
	end
	local helix = {}
	for i = 1, 24 do
		local dot = round(make("Frame", stage, "DNA", 350, 260, 14, 14, i % 2 == 0 and mint or gold, 7))
		helix[i] = dot
	end
	local left, poseA = pet(stage, a, "ParentA")
	local right, poseB = pet(stage, b, "ParentB")
	local child, poseChild = pet(stage, baby, "Baby")
	child.Visible = false
	local title = label(stage, "Title", "ĐANG LAI TẠO", 65, 550, 38, mint)
	local name = label(stage, "Name", a.name .. "   +   " .. b.name, 450, 620, 45, white)
	local detail = label(stage, "Details", "", 508, 650, 29, white)
	local action = round(make("TextButton", stage, "Continue", 350, 583, 270, 77, white, 10))
	action.Text = "Xem ngay  »"
	action.Font = Enum.Font.GothamBlack
	local outline = Instance.new("UIStroke",action)
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Color = dark
	outline.Thickness = 3
	action.TextColor3 = dark
	action.TextSize = 28
	local ring = round(make("Frame", stage, "Shockwave", 350, 260, 60, 60, nil, 4))
	local edge = Instance.new("UIStroke", ring)
	edge.Color = accent
	local core = round(make("Frame", stage, "Core", 350, 260, 1, 1, white, 6))
	local rays = {}
	local sparks = {}
	local rng = Random.new()
	for i = 1, 18 do
		local ray = make("Frame", stage, "Ray", 350, 260, 10, 120, colors[(i-1)%#colors+1], 2)
		ray.BackgroundTransparency = 0.77
		fadeEdges(ray, 90)
		rays[i] = ray
	end
	for i = 1, 22 + tier*14 do
		local piece = make("Frame", stage, "Spark", 350, 260, 8, 17, ({ mint, white, accent })[i % 3 + 1], 7)
		sparks[i] =
			{ part = piece, angle = i * 2.4, radius = rng:NextNumber(230, 530), speed = rng:NextNumber(0.65, 1.3) }
	end
	local crown
	if tier>1 or isNew or baby.mutant then
		crown=make("Frame",stage,"Corona",350,260,300,300,nil,4)
		crown.Visible=false
		local count=tier==3 and 12 or 8
		for i=1,count do
			local angle=i*2*math.pi/count
			local tint=colors[(i-1)%#colors+1]
			local spike=make("Frame",crown,"Flare",150+math.sin(angle)*153,150-math.cos(angle)*153,18,i%2==0 and 72 or 42,tint,4)
			spike.Rotation=math.deg(angle)
			fadeEdges(spike,90)
			local gem=make("Frame",crown,"Gem",150+math.sin(angle)*143,150-math.cos(angle)*143,14,14,tint,4)
			gem.Rotation=45+math.deg(angle)
		end
		local rim=Instance.new("UIStroke",round(make("Frame",crown,"Ring",150,150,286,286,nil,4)))
		rim.Color,rim.Thickness=accent,4
		Instance.new("UIScale",crown)
	end
	local split = reduced and .25 or 2.95
	local black=Color3.new()
	local halo=round(make("Frame", stage,"Moon",350,260,0,0,accent,4))
	halo.BackgroundColor3 = white
	local shine = Instance.new("UIGradient",halo)
	shine.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, colors[#colors]),
		ColorSequenceKeypoint.new(.42, white),
		ColorSequenceKeypoint.new(1, accent),
	})
	local rim=Instance.new("UIStroke",halo)
	rim.Color,rim.Thickness=white,4
	halo.Visible=false
	local start = os.clock()
	local revealed = false
	local done = false
	action.Activated:Connect(function()
		if revealed then
			done = true
		else
			start = os.clock() - split
		end
	end)
	while screen.Parent and not done do
		local t = os.clock() - start
		local age = t - split
		if age > 3.7 then
			break
		end
		local u = math.clamp(t / split, 0, 1)
		local shake = math.sin(14 * t + 13 * t * t) * u
		local collapse = math.clamp((u - 0.48) / 0.18, 0, 1) ^ 2
		if reduced then
			update(0, 0, 2, 0)
			stage.Position = uv(.5,.5)
		else
			update(t, u, age, collapse)
		end
		for i, trail in ribbons do
			for j, spark in trail do
				spark.Visible = not reduced and t>.65 and age< -1
				if spark.Visible then
					local pos, depth = orbit(t-j*.013,i==1 and -1 or 1)
					local size = (18-j)*(1.6+depth*.5)
					spark.Position,spark.Size = pos,px(size,size)
				end
			end
		end
		for i, dot in helix do
			local step = math.ceil(i / 2) - 6.5
			local phase = step * .52 + t * 6 + (i % 2) * math.pi
			dot.Visible = not reduced and t<.85
			dot.Position = px(350 + math.sin(phase) * (55 + collapse * 95), 260 + step * 24)
			dot.BackgroundTransparency = .3 - .3 * math.cos(phase)
			dot.ZIndex = math.cos(phase) > 0 and 9 or 3
		end
		if age<0 and age>=-1 and not reduced then
			left.Visible=false
			right.Visible=false
			core.Visible=false
			halo.Visible=true
			child.Visible=true
			child.ImageColor3=black
			child.ZIndex=8
			local k=1+age
			shine.Rotation=k*260
			local size=328+math.sin(k*math.pi*5)*14+38*k
			halo.Size=px(size,size)
			ring.Size=px(size+24,size+24)
			child.Position=px(350+shake*8,260-8*math.sin(k*8))
			child.Rotation=shake*6
			poseChild(.95-.45*k,.86+.12*k)
			title.Text="✦   ✦   ✦"
			name.Text="?  ?  ?"
		elseif age < 0 then
			local size = reduced and 300 or 324 * (1 - .87 * collapse) * math.min(1, .45 + t * 2.5)
			local pos, depth = orbit(t,-1)
			left.Position, right.Position = pos, orbit(t,1)
			local near, far = size*(1+.32*depth), size*(1-.32*depth)
			left.Size, right.Size = px(near,near), px(far,far)
			left.ZIndex, right.ZIndex = depth>0 and 6 or 4, depth>0 and 4 or 6
			poseA(-.72+depth,1)
			poseB(.72+depth,1)
			local diameter = 20 + u * 35 + collapse * 150
			core.Size = px(diameter, diameter)
			ring.Size = px(diameter + 22, diameter + 22)
			edge.Thickness = 3
		else
			if not revealed then
				revealed = true
				halo.Visible=false
				core.Visible=true
				child.ImageColor3=Color3.new(1,1,1)
				child.ZIndex=5
				if crown and not reduced then
					for i=1,math.max(1,tier-1) do
						local ripple=round(make("Frame",stage,"Echo",350,260,60,60,nil,4))
						local rim=Instance.new("UIStroke",ripple)
						rim.Color=i==1 and accent or white
						rim.Thickness=5
						local timing=TweenInfo.new(.85,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,0,false,.14*i)
						Tween:Create(ripple,timing,{Size=px(620,620)}):Play()
						Tween:Create(rim,timing,{Transparency=1}):Play()
					end
				end
				left.Visible = false
				right.Visible = false
				child.Visible = true
				action.Text = "Tiếp tục"
				action.BackgroundColor3 = accent
				local gloss=Instance.new("UIGradient",action)
				gloss.Rotation=90
				gloss.Color=ColorSequence.new(white,rgb(197,214,255))
				title.TextColor3 = accent
				title.Text = baby.mutant and ("ĐỘT BIẾN • " .. (mutations[baby.mutation] or "ĐẶC BIỆT"))
					or (isNew and "KHÁM PHÁ LOÀI MỚI!" or "CHÀO MỪNG THÚ CON!")
				local recipe=baby.dna and Genes.recipes[baby.dna.secret]
				if tier>1 then title.Text=rank.."  •  "..title.Text end
				name.Text=recipe and recipe[3] or baby.name
				name.Font = Enum.Font.GothamBlack
				name.TextColor3 = accent
				name.Size = px(620, 64)
				name.TextStrokeTransparency = 0.05
				title.Font = Enum.Font.GothamBlack
				local ribbon = round(make("Frame", stage, "Ribbon", 350, 65, 568, 57, dark, 7))
				ribbon.BackgroundTransparency = 0.14
				fadeEdges(ribbon, 0)
				local zoom = Instance.new("UIScale", name)
				zoom.Scale = 0.38
				Tween:Create(zoom, TweenInfo.new(0.48, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
					:Play()
				detail.Text = string.format(
					"F%d     ⭐ %d     %s",
					baby.gen,
					Zoo.appealOf(baby),
					inPen and ("Chuồng " .. baby.slot) or "Đã vào kho"
				)
				if isNew and baby.gen > 0 then
					detail.Text ..= "   •   +$" .. Zoo.DISCOVERY_BONUS * baby.gen
				end
			end
			if crown then
				crown.Visible=true
				crown.Rotation=reduced and 0 or age*26
				crown.UIScale.Scale=(1-math.exp(-age*9))*(1+.04*math.sin(age*4))
				local span=tier==3 and 436 or 406
				child.Size=px(span,span)
			end
			local pulse = reduced and 1 or math.min(1, age / 0.48)
			local diameter = 100 + 510 * (1 - (1 - pulse) ^ 3)
			ring.Size = px(diameter, diameter)
			edge.Thickness = 2 + 14 * (1 - pulse)
			edge.Transparency = pulse
			core.Size = px(diameter * 0.85, diameter * 0.85)
			core.BackgroundTransparency = reduced and 1 or math.min(1, age / 0.26)
			local bounce = math.exp(-age * 6)
			child.Position = px(
				350 + 12 * math.sin(age * 62) * bounce,
				260 - 28 * math.sin(age * 12) * bounce + 5 * math.sin(age * 3)
			)
			child.Rotation = 9 * math.sin(age * 32) * bounce
			if reduced then
				child.Position, child.Rotation = px(350,260), 0
				poseChild(.62,1)
			else
				local turn = math.max(0,1-age/.97)^3
				poseChild(.62 + .32*math.sin(age*1.7) + math.pi*2*turn,
					1 - .72*bounce*math.cos(age*13) + .08*math.sin(math.min(1,age/1.6)*math.pi))
			end
		end
		for i, ray in rays do
			ray.Visible = not reduced
			local angle = i * math.pi / 9 + t * 0.25
			local length = age < 0 and 120 + u * 110 or 340 + 400 * math.exp(-age * 5)
			ray.Position = px(350 + math.sin(angle) * length * 0.7, 260 - math.cos(angle) * length * 0.7)
			ray.Size = px(length * 0.15, length)
			ray.Rotation = math.deg(angle)
		end
		for _, s in sparks do
			local f = age < 0 and (t * s.speed) % 1 or math.min(1, age * s.speed)
			local angle = s.angle + (age < 0 and t or split)
			local radius = s.radius * (age < 0 and 1 - f or 1 - (1 - f) ^ 4)
			s.part.Position =
				px(350 + math.cos(angle) * radius, 260 + math.sin(angle) * radius + (age > 0 and 240 * f * f or 0))
			s.part.Rotation = math.deg(angle) + t * 230
			s.part.BackgroundTransparency = age < 0 and 0.65 or f * f
			s.part.Visible = not reduced and f < 1 and (age < 0 or age > 0.04)
		end
		Run.RenderStepped:Wait()
	end
end
local function showOnHud(scene, hud, ...)
	local screen = Instance.new("ScreenGui")
	screen.Name = scene == hatch and "EggReveal" or "BreedReveal"
	screen.DisplayOrder = 200
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = hud.Parent
	local enabled = hud.Enabled
	hud.Enabled = false
	local ok, err = pcall(scene, screen, ...)
	screen:Destroy()
	hud.Enabled = enabled
	if not ok then
		error(err)
	end
end
local function card(parent,data,shadow)
	local frame,pose=pet(parent,data,shadow and "Silhouette" or "Exhibit")
	frame.Size=uv(1,1)
	frame.Position=uv(.5,.5)
	if shadow then frame.ImageColor3=Color3.new() end
	local angle=.68
	pose(angle,1)
	local turn=make("TextButton",parent,"Turn",0,0,0,0,nil,6)
	turn.Size=uv(1,1)
	turn.Position=uv(.5,.5)
	turn.Text=""
	turn.Activated:Connect(function()
		angle+=math.pi/3
		pose(angle,1)
	end)
end
return {
	show = function(...) showOnHud(show, ...) end,
	egg = function(...) showOnHud(hatch, ...) end,
	card = card,
}
