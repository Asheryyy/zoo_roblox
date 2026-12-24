-- Client-side visuals: animal walking/tricks/sleep, visitors, puffs and floating text.
-- The server only sets attributes and fires ZooFx; animating here keeps motion smooth
-- and costs no network traffic.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local Zoo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Zoo"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local GOLD = Color3.fromRGB(255, 215, 80)
local DRAW_DISTANCE = 300

local Effects = {}
local Aura = require(script.Parent:WaitForChild("Aura"))

local coin = Instance.new("Sound")
coin.SoundId = "rbxasset://sounds/electronicpingshort.wav"
coin.Volume = 0.25
coin.Parent = SoundService

local function anchor(pos)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.one * 0.1
	p.Position = pos
	p.Parent = workspace
	return p
end

-- after the server accepted a VIP click
function Effects.vipClaimed(body)
	Effects.reward(body.Position)
	body:SetAttribute("VipId", nil)
	body.CanQuery = false
	local star = body:FindFirstChild("Vip")
	if star then
		star:Destroy()
	end
	Effects.text(body.Position + Vector3.new(0, 4, 0), "⭐ VIP 💰")
end

function Effects.text(pos, text, color)
	local a = anchor(pos)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 44)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 200
	bb.Parent = a
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color or GOLD
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = bb
	local info = TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bb, info, { StudsOffset = Vector3.new(0, 4, 0) }):Play()
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(a, 1.7)
end

local function burst(pos, count, color, speed, size)
	local a = anchor(pos)
	local e = Instance.new("ParticleEmitter") -- default texture is a sparkle
	e.Enabled = false
	e.Color = ColorSequence.new(color)
	e.LightEmission = 0.6
	e.Size = NumberSequence.new(size, 0)
	e.Transparency = NumberSequence.new(0.1, 1)
	e.Lifetime = NumberRange.new(0.5, 1)
	e.Speed = NumberRange.new(speed * 0.5, speed)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 3
	e.Parent = a
	e:Emit(count)
	Debris:AddItem(a, 1.5)
end

function Effects.reward(pos)
	burst(pos, 24, GOLD, 14, .7)
	burst(pos, 12, Color3.fromRGB(95,255,203), 9, .5)
end

local function wave(pos, color)
	if (camera.CFrame.Position - pos).Magnitude > DRAW_DISTANCE then return end
	local p = anchor(pos)
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.Neon
	p.Color = color
	p.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	p.Transparency = .52
	TweenService:Create(p, TweenInfo.new(.55, Enum.EasingStyle.Quint), {
		Size = Vector3.new(.08, 10, 10), Transparency = 1,
	}):Play()
	Debris:AddItem(p, .6)
end

-- Visitors ----------------------------------------------------------------------

local VISITOR_SPEED = 14
local WATCH_SECONDS = 3
local REACTIONS = { "😍", "🤩", "📸", "😮", "👏", "❤️" }
local visitors = {}
-- clickable VIPs live here so the UI can raycast just this folder
local visitorFolder = Instance.new("Folder")
visitorFolder.Name = "LocalVisitors"
visitorFolder.Parent = workspace
Effects.visitorFolder = visitorFolder

-- Plots share the same orientation. Follow the centre aisle, then the pen rail.
local function visitorPose(v,elapsed)
	for i=2,#v.path do
		local start, finish = v.path[i-1],v.path[i]
		local step = finish-start
		local duration = step.Magnitude/VISITOR_SPEED
		if duration>0 and elapsed <= duration then
			return start:Lerp(finish,elapsed/duration),step
		end
		elapsed -= duration
	end
	return v.target,v.target-v.path[#v.path-1]
end

local function prop(parent,name,size,tint)
	local p=Instance.new("Part")
	p.Name=name
	p.Size=size
	p.Color=tint
	p.Anchored=true
	p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
	p.CastShadow=false
	p.Parent=parent
	return p
end
local function spawnVisitor(gate, target, ticket, ownerId, vipId, lookAt, photo, subject, aisleX,lounge,shop)
	local mine = ownerId == player.UserId
	local body = Instance.new("Part")
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = vipId ~= nil and mine -- only your own VIPs can be clicked
	body.Size = Vector3.new(1.6, 2.5, 1)
	body.Color = Color3.fromHSV(math.random(), 0.6, 0.9)
	if vipId then
		body.Color = Color3.fromRGB(255, 200, 40)
		body.Material = Enum.Material.Neon
		if mine then
			body:SetAttribute("VipId", vipId)
		end
		local star = Instance.new("BillboardGui")
		star.Name = "Vip"
		star.Size = UDim2.fromOffset(90, 34)
		star.StudsOffset = Vector3.new(0, 3.4, 0)
		star.AlwaysOnTop = true
		star.Parent = body
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = GOLD
		label.TextStrokeTransparency = 0
		label.Text = mine and "⭐ VIP 👆" or "⭐ VIP"
		label.Parent = star
	end
	body.TopSurface = Enum.SurfaceType.Smooth
	local head = Instance.new("Part")
	head.Anchored = true
	head.CanCollide = false
	head.CanQuery = false
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.3, 1.3, 1.3)
	head.Color = Color3.fromRGB(255, 205, 160)
	head.Parent = body
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(40, 40)
	bb.StudsOffset = Vector3.new(0, 1.6, 0)
	bb.Enabled = false
	bb.Parent = head
	local emoji = Instance.new("TextLabel")
	emoji.Size = UDim2.fromScale(1, 1)
	emoji.BackgroundTransparency = 1
	emoji.TextScaled = true
	emoji.Text = REACTIONS[math.random(#REACTIONS)]
	emoji.Parent = bb
	body.Parent = visitorFolder

	Effects.text(gate + Vector3.new(0, 4, 0), "+$" .. ticket)
	if mine then
		SoundService:PlayLocalSound(coin)
	end
	-- The gate's random lateral offset is at most six studs.
	local center = aisleX or gate.X
	local path = { gate, Vector3.new(center,gate.Y,gate.Z-12), Vector3.new(center,gate.Y,target.Z),target }
	if lounge then
		table.insert(path,3,Vector3.new(center,gate.Y,lounge.Z))
		table.insert(path,4,lounge)
		table.insert(path,5,Vector3.new(center,gate.Y,lounge.Z-4))
	end
	local purchase
	if shop then
		local at=lounge and 6 or 3
		table.insert(path,at,Vector3.new(center,gate.Y,shop.Z))
		table.insert(path,at+1,shop)
		table.insert(path,at+2,Vector3.new(center,gate.Y,shop.Z))
	end
	local distance = 0
	for i=2,#path do
		distance += (path[i]-path[i-1]).Magnitude
		if path[i]==shop then purchase=distance/VISITOR_SPEED end
	end
	table.insert(visitors, {
		path = path,
		body = body,
		photo = photo,
		purchase=purchase,
		arms={prop(body,"LeftArm",Vector3.new(.44,1.6,.48),head.Color),prop(body,"RightArm",Vector3.new(.44,1.6,.48),head.Color)},
		subject = subject,
		head = head,
		bubble = bb,
		gate = gate,
		target = target,
		lookAt = lookAt or target - Vector3.zAxis,
		t0 = os.clock(),
		walk = distance / VISITOR_SPEED,
	})
end

local function updateVisitor(v, now)
	local e = now - v.t0
	if v.purchase and e>=v.purchase then
		if not v.bag then
			v.bag=prop(v.body,"Souvenir",Vector3.new(1,.92,.6),GOLD)
			Effects.text(v.body.Position+Vector3.yAxis*4,"🛍️")
		end
		e-=math.min(.68,e-v.purchase)
	end
	local pos, facing, moving
	if e < v.walk then
		pos, facing = visitorPose(v,e)
		moving = true
	elseif e < v.walk + WATCH_SECONDS then
		pos, facing = v.target, v.lookAt - v.target -- look into the pen
	elseif e < v.walk * 2 + WATCH_SECONDS then
		pos, facing = visitorPose(v,2*v.walk+WATCH_SECONDS-e)
		facing, moving = -facing,true
	else
		v.body:Destroy()
		return false
	end
	v.bubble.Enabled = not moving
	local bob = moving and math.abs(math.sin(e * 9)) * 0.3 or 0
	local base = pos + Vector3.new(0, 1.25 + bob, 0)
	local cf = CFrame.lookAt(base, base + Vector3.new(facing.X, 0, facing.Z))
	if not moving and not v.reacted then
		v.reacted = true
		if typeof(v.subject) == "Instance" and v.subject.Parent then
			v.subject:SetAttribute("WatchPoint", pos)
			v.subject:SetAttribute("WatchUntil", workspace:GetServerTimeNow()+WATCH_SECONDS)
		end
		if v.photo then
			local cameraPart = Instance.new("Part")
			v.camera=cameraPart
			cameraPart.Size = Vector3.new(1,.62,.48)
			cameraPart.Anchored, cameraPart.CanCollide, cameraPart.CanQuery = true,false,false
			cameraPart.Color = Color3.fromRGB(41,51,68)
			cameraPart.CFrame = cf * CFrame.new(0,1.18,-.76)
			cameraPart.Parent = v.body
			burst(cameraPart.Position, 8, Color3.new(1,1,1), 5, .42)
			Debris:AddItem(cameraPart, WATCH_SECONDS)
		end
	end
	local watching=not moving and math.clamp((e-v.walk)*4,0,1) or 0
	local lift=watching*(v.photo and 1.95 or 2.45+.36*math.sin(e*9))
	for i,arm in v.arms do
		local sign=i==1 and -1 or 1
		local angle=moving and sign*.6*math.sin(e*9) or lift
		arm.CFrame=cf*CFrame.new(sign*.94,1,0)*CFrame.Angles(angle,0,-sign*.19)*CFrame.new(0,-.65,0)
	end
	if v.bag then v.bag.CFrame=v.arms[2].CFrame*CFrame.new(0,-1.18,0) end
	if v.camera and v.camera.Parent then v.camera.CFrame=cf*CFrame.new(0,.55+.8*watching,-.96) end
	v.body.CFrame = cf
	v.head.CFrame = cf + Vector3.new(0, 1.9, 0)
	return true
end

-- Animals -------------------------------------------------------------------------

local animals = {} -- [Model] = record

local function track(model)
	if animals[model] then
		return
	end
	local body=model:WaitForChild("Body",10)
	if not body or not model.Parent or animals[model] then
		return
	end
	-- the server never moves the parts after spawning, so what replicated is the rest pose
	local home = model:GetPivot()
	local rec = { model = model, adultScale=model:GetScale(), growth=1, home = home, limbs = {}, face = {}, seed = math.random() * 10 }
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			local rest = home:ToObjectSpace(p.CFrame)
			if p:GetAttribute("OnHead") then
				table.insert(rec.face,{part=p,rest=rest})
				if p.Name == "Head" then rec.neck = rest.Position - Vector3.zAxis*p.Size.Z*.35 end
			elseif p:GetAttribute("Swing") then
				table.insert(rec.limbs, { part = p, rest = rest, dir = p:GetAttribute("Swing") })
			elseif p:GetAttribute("Flap") then
				rec.wings = rec.wings or {}
				table.insert(rec.wings, { part = p, rest = rest, dir = p:GetAttribute("Flap") })
			elseif p.Name == "Tail" then
				rec.tail = { part = p, rest = rest }
			end
		end
	end
	local zzz = Instance.new("BillboardGui")
	zzz.Size = UDim2.fromOffset(40, 40)
	zzz.StudsOffset = Vector3.new(1.5, 3, 0)
	zzz.Enabled = false
	zzz.Parent = body
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Text = "💤"
	label.Parent = zzz
	zzz.Name="Mood"
	zzz.MaxDistance=62
	zzz.StudsOffset=Vector3.new(2.6,model:GetExtentsSize().Y*.6+1,0)
	rec.emoji=label
	rec.zzz = zzz
	rec.tier = model:GetAttribute("HybridTier") or 1
	local mutation=model:GetAttribute("Mutation")
	if mutation=="Rainbow" or mutation=="Shadow" or mutation=="Water" then
		rec.shine=Instance.new("Sparkles",body)
		rec.shine.SparkleColor=mutation=="Shadow" and Color3.fromRGB(163,72,255) or Color3.fromRGB(50,201,255)
		rec.prism=mutation=="Rainbow"
	end
	animals[model] = rec
	-- you can't steal from yourself: hide the prompt on your own animals
	if model.Parent and model.Parent.Parent and model.Parent.Parent.Name == "Zoo_" .. player.UserId then
		local prompt = body:WaitForChild("StealPrompt", 5)
		if prompt then
			prompt.Enabled = false
			-- the server flips Enabled when protection changes; keep it off for the owner
			prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
				if prompt.Enabled then
					prompt.Enabled = false
				end
			end)
		end
	end
end

local function hinge(rest, half, rotation)
	-- rotate a part around one end: move to the end, rotate, move back
	return rest * CFrame.new(0, half, 0) * rotation * CFrame.new(0, -half, 0)
end

local function grow(rec,now)
	local m=rec.model
	local growth=Zoo.growth(m:GetAttribute("Born"),now)
	if rec.tier>1 then growth=1-(1-growth)*(rec.tier==3 and .25 or .35) end
	if growth==rec.growth or growth<1 and math.abs(rec.growth-growth)<.006 then return end
	local factor=growth/rec.growth
	rec.growth=growth
	m:ScaleTo(rec.adultScale*growth)
	local function adjust(item)
		item.rest=item.rest.Rotation+item.rest.Position*factor
	end
	for _,items in {rec.limbs,rec.face,rec.wings or {}} do
		for _,item in items do adjust(item) end
	end
	if rec.neck then rec.neck*=factor end
	if rec.tail then adjust(rec.tail) end
end
local function playPose(m,cf,t)
	local zoo=m.Parent and m.Parent.Parent
	local pens=zoo and zoo:FindFirstChild("Pens")
	local station=pens and pens:FindFirstChild("Service"..tostring(m:GetAttribute("Slot")))
	local kit=station and station:FindFirstChild("Playset")
	if not kit then return cf,0,0 end
	local base,kind=kit:GetAttribute("Base"),kit:GetAttribute("Kind")
	local side=m:GetAttribute("PlaySide") or -1
	local mix=math.clamp(math.min(t,7-t)/1.5,0,1)
	local phase=math.clamp(t-1.5,0,4)*math.pi
	local beat=math.sin(phase)
	local x,y,z,tilt=side*3,.2,0,0
	local turn=-side*math.pi/2
	if kind=="Ball" then
		local ball=kit:FindFirstChild("Ball")
		local travel=math.sin(phase)*2.1
		if ball then ball.CFrame=base*CFrame.new(travel,1.45+.6*math.sin(phase*2)^2,0)*CFrame.Angles(0,0,-travel/1.25) end
		x=side*5.4+travel*.32
		tilt=.24*math.max(0,beat*side)
	elseif kind=="Bounce" then
		local u=(phase/math.pi)%1
		y=1+4*u*(1-u)*4
		turn=0
	elseif kind=="Pool" then
		z=beat*1.7
		y=.46+.32*math.sin(phase*2)
		tilt=.14*beat
	elseif kind=="Swing" then
		local pivot=base*CFrame.new(0,8,0)*CFrame.Angles(.44*beat,0,0)
		local seat=kit:FindFirstChild("Seat")
		if seat then seat.CFrame=pivot*CFrame.new(0,-7,0) end
		for _,rope in kit:GetChildren() do
			if rope.Name=="Rope" then
				local sign=math.sign(base:PointToObjectSpace(rope.Position).X)
				rope.CFrame=pivot*CFrame.new(sign*4,-3.5,0)
			end
		end
		base=pivot
		x,y,turn=side*2.35,-6.76,0
	else
		x=side*3.6
		y=.28+.55*math.abs(beat)
		tilt=-.25-.15*beat
	end
	local target=base*CFrame.new(x,y,z)*CFrame.Angles(0,turn,0)*CFrame.Angles(tilt,0,0)
	return cf:Lerp(target,mix),mix==1 and beat*.58 or math.sin(t*12)*.55,tilt
end

local function updateAnimal(rec, now, night, viewer)
	grow(rec,now)
	if rec.prism then rec.shine.SparkleColor=Color3.fromHSV(now*.35%1,.85,1) end
	local m = rec.model
	local to = m:GetAttribute("To") or rec.home
	local from = m:GetAttribute("From") or to
	local dur = m:GetAttribute("Dur") or 0
	local e = now - (m:GetAttribute("T0") or 0)

	local cf, swing, walking = to, 0, false
	local step=0
	local dt=math.clamp(now-(rec.lastFrame or now),0,.1)
	rec.lastFrame=now
	if dur > 0 and e >= 0 and e < dur then
		walking = true
		local t = e / dur
		local turn = math.min(1, t * 4) -- face the new direction during the first quarter
		cf = CFrame.new(from.Position:Lerp(to.Position, t)) * from.Rotation:Lerp(to.Rotation, turn)
		local leg=rec.limbs[1]
		local length=leg and math.clamp(leg.part.Size.Y, .75, 3) or 1.5
		local stride=t*(to.Position-from.Position).Magnitude/length*math.pi
		local weight=math.min(1,t*8,(1-t)*8)
		step=math.cos(stride)*weight
		swing=math.sin(stride)*.52*weight
		local waddle=m:GetAttribute("BodyId")=="Penguin" and .16 or .035
		cf*=CFrame.Angles(0,0,step*waddle)
		cf+=Vector3.yAxis*(math.abs(swing)*length*.21)
	elseif night then
		cf += Vector3.new(0, math.sin(now * 1.2 + rec.seed) * 0.08 - 0.1, 0) -- slow sleepy breathing
	else
		cf += Vector3.new(0, math.sin(now * 2 + rec.seed) * 0.05, 0) -- idle breathing
	end

	local tt = now - (m:GetAttribute("TrickT0") or -100)
	if tt >= 0 and tt < Zoo.TRICK_SECONDS then
		local k = tt / Zoo.TRICK_SECONDS
		local trick = m:GetAttribute("Trick")
		if trick == "Jump" then
			cf += Vector3.new(0, math.sin(k * math.pi) * 6, 0)
			swing = math.rad(25) -- legs tucked
		elseif trick == "Spin" then
			cf *= CFrame.Angles(0, k * math.pi * 2, 0)
		else
			cf *= CFrame.Angles(0, 0, math.sin(k * math.pi * 4) * math.rad(20))
			swing = math.sin(k * math.pi * 8) * math.rad(35)
		end
	end

	local cycle = now+rec.seed
	local climbing = now - (m:GetAttribute("ClimbT0") or -100)
	local rider=m:GetAttribute("Rider")
	local following=rider or m:GetAttribute("Following")
	local owner=following and Players:GetPlayerByUserId(following)
	local root=owner and owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
	local mood
	if rider and root then
		local hum=root.Parent:FindFirstChildOfClass("Humanoid")
		local ground=root.Position.Y-(hum and hum.HipHeight or 2)-root.Size.Y/2
		local leg=root.Parent:FindFirstChild("Left Leg")
		if leg then ground-=leg.Size.Y end
		local pos=Vector3.new(root.Position.X,ground,root.Position.Z)
		local forward=root.CFrame.LookVector
		local speed=(root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude
		local stride=math.clamp(speed/20,0,1)
		local gallop=math.sin(now*14)
		cf=CFrame.lookAt(pos,pos-Vector3.new(forward.X,0,forward.Z))*CFrame.Angles(.035*gallop*stride,0,0)
		cf+=Vector3.yAxis*(.12*stride*math.abs(gallop))
		swing=.85*gallop*stride
		night,walking,climbing=false,true,-1
	elseif root and (root.Position-rec.home.Position).Magnitude<520 and not owner:GetAttribute("CupPet") then
		local target=root.CFrame*Vector3.new(3,0,4)
		target=Vector3.new(target.X,rec.home.Y,target.Z)
		local prev=rec.trail or target
		rec.trail=prev:Lerp(target,1-math.exp(-9*math.clamp(now-(rec.prevTime or now),0,.1)))
		rec.prevTime=now
		cf=CFrame.lookAt(rec.trail,rec.trail+Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z))*CFrame.Angles(0,math.pi,0)
		walking=(target-prev).Magnitude>.15
		swing=walking and math.sin(now*14)*.7 or 0
		night=false
		climbing=-1
	else rec.trail=nil end
	local since=now-(m:GetAttribute("CareTime") or -10)
	local meal=now-(m:GetAttribute("MealAt") or -100)
	local feeding=m:GetAttribute("Care")=="Feed"
	local caring=since>=0 and since<(feeding and 3.6 or 2.4)
	if caring and feeding and rec.lastSnack ~= m:GetAttribute("CareTime") and since > .45 then
		rec.lastSnack = m:GetAttribute("CareTime")
		burst(cf.Position + Vector3.yAxis * 2, 16, Color3.fromRGB(151,255,115), 8, .52)
	end
	local eating=not rider and ((not following and meal>=0 and meal<3.6 and not night and not caring)
		or (caring and feeding))
	local resting=night and not walking and not caring and tt>=Zoo.TRICK_SECONDS and not (climbing>=0 and climbing<5)
	local sleep=rec.sleep or 0
	sleep+=((resting and 1 or 0)-sleep)*(1-math.exp(-dt*(resting and 3 or 9)))
	rec.sleep=sleep
	local idle = not walking and not night and tt >= Zoo.TRICK_SECONDS
	local attention = m:GetAttribute("WatchPoint")
	local nearby=viewer and (viewer-cf.Position).Magnitude<15
	local yaw = math.sin(cycle*1.65)*.13
	local pitch = math.sin(cycle*2)*.05
	if climbing >= 0 and climbing < 5 then
		local lift = math.sin(math.pi*climbing/5)^2
		cf += Vector3.yAxis*(lift*5)
		swing = math.sin(climbing*10)*.75
		pitch = -.35*lift
	elseif idle and not following and nearby and not (attention and now<(m:GetAttribute("WatchUntil") or 0)) then
		local dir=cf:PointToObjectSpace(viewer)
		yaw=math.clamp(math.atan2(dir.X,dir.Z),-.85,.85)
		pitch=math.clamp((rec.neck and rec.neck.Y or 2)-dir.Y,-3,3)*.09
		rec.greet=rec.greet or now
		local t=now-rec.greet
		if t<1.4 then
			local hop=math.sin(t*math.pi/1.4)^2
			cf+=Vector3.yAxis*(hop*.58)
			pitch-=hop*.32
			mood="😊"
		end
	elseif idle and attention and now < (m:GetAttribute("WatchUntil") or 0) then
		local dir=cf:PointToObjectSpace(attention)
		yaw=math.clamp(math.atan2(dir.X,dir.Z),-.66,.66)
	elseif idle then
		local beat = math.max(0,math.sin(cycle*.85))^4
		-- Neighbours occasionally turn together to face one another.
		if now%16 < 3 then
			for other,peer in animals do
				local offset = peer.home.Position-rec.home.Position
				if other~=m and other.Parent==m.Parent and offset.Magnitude<36 then
					local dir = cf:VectorToObjectSpace(offset)
					yaw = math.clamp(math.atan2(dir.X,dir.Z),-.8,.8)
					break
				end
			end
		end
		if m:GetAttribute("Species") == "Lion" then
			pitch -= beat*.38
		elseif m:GetAttribute("Species") == "Monkey" then
			cf += Vector3.yAxis*(beat*1.45)
			swing = beat*.6
		else
			pitch += beat*.52
		end
	end
	if not nearby then rec.greet=nil end
	if sleep>.001 then
		pitch+=sleep*(.37-pitch)
		yaw+=sleep*(.33-yaw)
		if rec.limbs[1] then
			cf-=Vector3.yAxis*rec.limbs[1].part.Size.Y*.65*sleep
			swing+=sleep*(1.28-swing)
		end
	end
	local play=now-(m:GetAttribute("PlayAt") or -100)
	local food=Zoo.FoodById[caring and feeding and m:GetAttribute("SnackId") or "Apple"] or Zoo.FoodById.Apple
	if eating then
		local from=caring and m:GetAttribute("ThrowFrom")
		if from and not following and (climbing<0 or climbing>5) then
			local delta=(from-cf.Position)*Vector3.new(1,0,1)
			if delta.Magnitude>1 then
				local k=math.clamp(math.min(meal/.65,(3.6-meal)/.8),0,1)
				local run=delta.Unit*math.min(1.6,delta.Magnitude*.2)
				cf=cf:Lerp(CFrame.lookAt(cf.Position,cf.Position-delta)+run,k)
				swing=math.sin(meal*15)*.48*(1-k)
			end
		end
		mood=food.label
		yaw=math.sin(cycle*5)*.08
		pitch=.43+.21*math.sin(cycle*9)
		cf*=CFrame.Angles(.09+.035*math.sin(cycle*9),0,0)
		if not rec.apple then
			rec.apple=prop(m,"Snack",Vector3.one*.74,Color3.fromRGB(table.unpack(food.color)))
			rec.apple.Shape=Enum.PartType.Ball
		end
	elseif rec.apple then rec.apple:Destroy() rec.apple=nil end
	if rider then
		pitch=.1*math.sin(now*14)
	elseif caring then
		mood=eating and food.label or "💗"
		if feeding then
			pitch=.42+.28*math.sin(since*10)
		else
			cf+=Vector3.yAxis*(math.abs(math.sin(since*7))*(1-since/2.4)*2.1)
			yaw=.38*math.sin(since*9)
		end
	elseif idle and not following and play>=0 and play<7 then
		cf,swing,pitch=playPose(m,cf,play)
		yaw=0
		mood="🎵"
	elseif idle and not mood and not following and now%21<3 then
		for other in animals do
			if other~=m and other.Parent==m.Parent and other:GetAttribute("Slot")==m:GetAttribute("Slot") then
				local dir=other:GetPivot().Position-cf.Position
				local k=math.sin(now%21*math.pi/3)^2
				if dir.Magnitude>.1 then
					local flat=Vector3.new(dir.X,0,dir.Z)
					if flat.Magnitude>.1 then cf=cf:Lerp(CFrame.lookAt(cf.Position,cf.Position-flat),k) end
				end
				mood="🎵"
				cf+=Vector3.yAxis*math.abs(math.sin(now*6))*k*1.6
				cf*=CFrame.Angles(0,0,math.sin(now*6)*.15*k)
				swing=math.sin(now*7)*.6*k
				break
			end
		end
	end
	if idle and not mood and not following and cycle%13<2 then
		-- Crouch, spring up, then settle back onto the same spot.
		local t=cycle%13
		local crouch=math.sin(math.min(t/.55,1)*math.pi)^2
		local jump=math.clamp((t-.55)/.88,0,1)
		local lift=4*jump*(1-jump)
		local settle=math.sin(math.max(0,t-1.43)*math.pi/.57)^2
		cf+=Vector3.yAxis*((1.6*lift-.18*crouch-.1*settle)*rec.growth)
		cf*=CFrame.Angles(.1*crouch-.08*lift,0,.13*lift*math.sin(t*6))
		pitch+=.25*crouch-.34*lift+.2*settle
		swing=.55*lift
		mood=(m:GetAttribute("Bond") or 0)>0 and "😊" or "🥺"
	end
	m:PivotTo(cf)
	if rec.neck then
		local pivot = CFrame.new(rec.neck)
		local head = cf*pivot*CFrame.Angles(pitch,yaw,0)*pivot:Inverse()
		for _, item in rec.face do
			local part = item.part
			local rest = item.rest
			if part.Name == "Trunk" then
				rest = hinge(rest,part.Size.Y/2,CFrame.Angles(-.28+.25*math.sin(cycle*2),0,.15*math.cos(cycle)))
			elseif part.Name == "Glint" or part.Name == "Eye" then
				part.LocalTransparencyModifier = (resting or cycle%4 < .12) and 1 or 0
			end
			part.CFrame = head*rest
		end
	end
	for _, l in rec.limbs do
		local lift=l.part.Name=="Leg" and math.max(0,step*l.dir)*l.part.Size.Y*.17 or 0
		l.part.CFrame = cf * hinge(l.rest, l.part.Size.Y / 2, CFrame.Angles(swing * l.dir, 0, 0))+Vector3.yAxis*lift
	end
	if rec.tail then
		local wag = math.sin(now * (caring and 15 or walking and 10 or 4) + rec.seed) * (caring and .85 or resting and .1 or .5)
		-- the tail's +Z end is the one attached to the body
		local half = rec.tail.part.Size.Z / 2
		rec.tail.part.CFrame = cf * rec.tail.rest * CFrame.new(0, 0, half) * CFrame.Angles(0, wag, 0) * CFrame.new(0, 0, -half)
	end
	if rec.wings then
		local flap = math.sin(now * (walking and 8 or 3) + rec.seed) * (night and 0.05 or 0.35)
		for _, w in rec.wings do
			-- hinge at the bottom edge, where the wing meets the back
			local half = w.part.Size.Y / 2
			w.part.CFrame = cf * w.rest * CFrame.new(0, -half, 0) * CFrame.Angles(0, 0, flap * w.dir) * CFrame.new(0, half, 0)
		end
	end
	if rec.apple and m:FindFirstChild("Head") then
		local head=m.Head
		local bite=math.clamp(meal/3.6,0,1)
		local size=math.clamp(head.Size.X*.36,.48,1.2)*(1-.8*bite)
		local shape=food.id=="Banana" and Vector3.new(1.65,.55,.55) or food.id=="Meat" and Vector3.new(1.3,.55,1) or Vector3.one
		rec.apple.Size=shape*size
		rec.apple.Color=food.id=="Rainbow" and Color3.fromHSV(now%1,.8,1) or Color3.fromRGB(table.unpack(food.color))
		local mouth=head.CFrame*CFrame.new(0,-head.Size.Y*.32,head.Size.Z*.5+size*.32)
		local from=caring and m:GetAttribute("ThrowFrom")
		if from and meal<.65 then
			local u=math.clamp(meal/.65,0,1)
			rec.apple.CFrame=CFrame.new(from:Lerp(mouth.Position,u)+Vector3.yAxis*(18*u*(1-u)))*CFrame.Angles(0,0,u*6)
		else
			rec.apple.CFrame=mouth
		end
	end
	if resting then mood="💤"
	elseif not mood and not following and meal>=34 and meal<45 then mood="🍽️"
	elseif not mood and idle and attention and now<(m:GetAttribute("WatchUntil") or 0) then mood="😊" end
	rec.zzz.Enabled=mood~=nil
	if mood then rec.emoji.Text=mood end
end

-- Server-wide announcement for legendary / mythic eggs ----------------------------

local bannerGui = Instance.new("ScreenGui")
bannerGui.Name = "ZooAnnounce"
bannerGui.ResetOnSpawn = false
bannerGui.DisplayOrder = 10
local function styleBanner(label)
	local round=Instance.new("UICorner",label)
	round.CornerRadius=UDim.new(0,18)
	local edge=Instance.new("UIStroke",label)
	edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	edge.Thickness=3
	edge.Color=Color3.fromRGB(14,44,45)
	local fit=Instance.new("UIScale",label)
	local function resize()
		fit.Scale=math.clamp(bannerGui.AbsoluteSize.X/860,.35,1)
	end
	resize()
	local connection=bannerGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	label.Destroying:Once(function() connection:Disconnect() end)
end
bannerGui.Parent = player:WaitForChild("PlayerGui")

local function announce(who, rarityId, animalName)
	local info = Zoo.RarityById[rarityId] or { icon = "🔁", color = { 120, 255, 160 } } -- "rebirth"
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 0, -80)
	label.Size = UDim2.fromOffset(720, 64)
	label.BackgroundColor3 = Color3.fromRGB(14, 44, 45)
	label.BackgroundTransparency = 0.15
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextStrokeTransparency = 0
	label.TextColor3 = Color3.fromRGB(info.color[1], info.color[2], info.color[3])
	label.Text = rarityId == "rebirth" and string.format("🔁 %s vừa TÁI SINH lần %s! 🔁", who, animalName)
		or string.format("%s %s vừa nở ra %s: %s! %s", info.icon, who, info.label, animalName, info.icon)
	label.Parent = bannerGui
	styleBanner(label)
	TweenService:Create(label, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, 0, 0, 96) }):Play()
	local sound = coin:Clone()
	sound.PlaybackSpeed = 0.6
	sound.Volume = 0.6
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 3)
	local t0 = os.clock()
	local seconds = rarityId == "mythic" and 10 or 6
	while os.clock() - t0 < seconds do
		if rarityId == "mythic" then
			label.TextColor3 = Color3.fromHSV((os.clock() * 0.5) % 1, 0.8, 1) -- rainbow
		end
		task.wait()
	end
	TweenService:Create(label, TweenInfo.new(0.4), { Position = UDim2.new(0.5, 0, 0, -80) }):Play()
	Debris:AddItem(label, 0.5)
end

-- Personal alerts (stolen, tagged, deposited) -------------------------------------

local alertLabel = Instance.new("TextLabel")
alertLabel.AnchorPoint = Vector2.new(0.5, 0)
alertLabel.Position = UDim2.new(0.5, 0, 0, 170)
alertLabel.Size = UDim2.fromOffset(640, 48)
alertLabel.BackgroundColor3 = Color3.fromRGB(198, 54, 47)
alertLabel.BackgroundTransparency = 0.1
alertLabel.TextColor3 = Color3.new(1, 1, 1)
alertLabel.Font = Enum.Font.GothamBlack
alertLabel.TextScaled = true
alertLabel.Visible = false
alertLabel.Parent = bannerGui
styleBanner(alertLabel)
local alertId = 0

local function alert(text)
	alertId += 1
	local id = alertId
	alertLabel.Text = text
	alertLabel.Visible = true
	alertLabel.Size = UDim2.fromOffset(560, 40)
	TweenService:Create(alertLabel, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(640, 48) }):Play()
	task.delay(4, function()
		if alertId == id then
			alertLabel.Visible = false
		end
	end)
end

-- Egg rain countdown: a big banner for everyone -------------------------------------

local function knocked(dir)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return
	end
	SoundService:PlayLocalSound(coin)
	humanoid.PlatformStand = true
	root.AssemblyLinearVelocity = dir * 70 + Vector3.new(0, 35, 0)
	root.AssemblyAngularVelocity = Vector3.new(dir.Z, 0, -dir.X) * 8 -- tumble
	task.wait(Zoo.KNOCK_STUN_SECONDS)
	if humanoid.Parent then
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

-- Wiring -------------------------------------------------------------------------

local function watchZoo(zoo)
	local folder = zoo:WaitForChild("Animals", 10)
	if not folder then
		return
	end
	folder.ChildAdded:Connect(function(m)
		task.spawn(track, m)
	end)
	folder.ChildRemoved:Connect(function(m)
		animals[m] = nil
	end)
	for _, m in folder:GetChildren() do
		task.spawn(track, m)
	end
end

function Effects.start()
	local zoos = workspace:WaitForChild("Zoos")
	zoos.ChildAdded:Connect(function(z)
		task.spawn(watchZoo, z)
	end)
	for _, z in zoos:GetChildren() do
		task.spawn(watchZoo, z)
	end

	ReplicatedStorage:WaitForChild("ZooFx").OnClientEvent:Connect(function(kind, ...)
		if kind == "Visitor" then
			spawnVisitor(...)
		elseif kind == "Puff" then
			wave((...), GOLD)
			burst((...), 30, Color3.fromRGB(255, 250, 220), 14, 1.2)
		elseif kind == "Birth" then
			local pos, tint = ...
			wave(pos, tint)
			burst(pos, 40, tint, 17, 1.1)
			burst(pos, 22, GOLD, 11, .75)
		elseif kind == "Burst" then
			burst((...), 80, Color3.fromRGB(200, 120, 255), 25, 2)
		elseif kind == "Text" then
			local pos, value = ...
			if value == "♥" or value == "💕" or value == "❤️ +1" then
				burst(pos, 18, Color3.fromRGB(255,105,164), 10, .7)
			elseif value == "XUẤT PHÁT!" or value:find("🎓") or value:find("Nhiệm vụ") then
				burst(pos, 22, GOLD, 12, .8)
			end
			Effects.text(...)
		elseif kind == "Announce" then
			task.spawn(announce, ...)
		elseif kind == "Alert" then
			alert(...)
		elseif kind == "Knock" then
			task.spawn(knocked, ...)
		end
	end)

	local flies = Instance.new("ParticleEmitter")
	flies.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	flies.Color = ColorSequence.new(Color3.fromRGB(244,255,120))
	flies.LightEmission, flies.Rate = 1, 12
	flies.Speed, flies.Lifetime = NumberRange.new(.4,1.2), NumberRange.new(3,6)
	flies.Size = NumberSequence.new(.42)
	flies.Enabled = false
	local glow = Instance.new("Part")
	glow.Size, glow.Transparency = Vector3.new(76,6,76), 1
	glow.Anchored, glow.CanCollide, glow.CanTouch, glow.CanQuery = true,false,false,false
	glow.Parent, flies.Parent = workspace,glow
	local cloud=glow:Clone()
	cloud.Name="LocalWeather"
	cloud.Parent=workspace
	local drops=cloud:FindFirstChildOfClass("ParticleEmitter")
	drops.EmissionDirection=Enum.NormalId.Bottom
	drops.Lifetime=NumberRange.new(1.8,2.2)
	local function weather()
		local w=workspace:GetAttribute("ZooWeather")
		local climate=Zoo.Weather[w]
		if not climate then return end
		local tint=({Water=Color3.fromRGB(88,175,255),Ice=Color3.new(1,1,1),Lava=Color3.fromRGB(255,126,38),Shadow=Color3.fromRGB(142,76,244)})[climate[3]]
		drops.Enabled=w~="Nắng"
		drops.Rate=w=="Mưa" and 180 or 70
		drops.Speed=(w=="Mưa" or w=="Mưa sao") and NumberRange.new(35,42) or NumberRange.new(13,17)
		drops.Size=NumberSequence.new(w=="Mưa" and .3 or .57)
		drops.Color=tint and ColorSequence.new(tint) or ColorSequence.new(Color3.fromRGB(255,134,166),Color3.fromRGB(86,242,212))
	end
	workspace:GetAttributeChangedSignal("ZooWeather"):Connect(weather)
	weather()
	RunService.RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		local night = workspace:GetAttribute("Phase") == "Night"
		local eye = camera.CFrame.Position
		cloud.Position=eye+Vector3.new(0,21,0)
		flies.Enabled = night
		if night then glow.Position = Vector3.new(eye.X,4,eye.Z) end
		local viewer=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		for _, rec in animals do
			if rec.model:GetAttribute("Shown") == false then
				if not rec.hidden or rec.model:GetPivot().Y > -100 then
					rec.model:PivotTo(CFrame.new(0,-200,0))
					rec.hidden = true
				end
				continue
			end
			rec.hidden = false
			rec.home = rec.model:GetAttribute("Origin") or rec.home
			if rec.tier>1 and rec.model.PrimaryPart then
				local near=(rec.model.PrimaryPart.Position-eye).Magnitude<115
				if near and not rec.aura then rec.aura=Aura.attach(rec.model.PrimaryPart,rec.tier) end
				if rec.aura then rec.aura(now,near,rec.sleep or 0) end
			end
			if rec.model:GetAttribute("Rider") or rec.model:GetAttribute("Following") or (rec.home.Position - eye).Magnitude < DRAW_DISTANCE then
				updateAnimal(rec, now, night, viewer and viewer.Position)
			end
		end
		local clock = os.clock()
		for i = #visitors, 1, -1 do
			if not updateVisitor(visitors[i], clock) then
				table.remove(visitors, i)
			end
		end
	end)
end

return Effects
