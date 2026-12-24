local Aura = {}
local rgb = Color3.fromRGB
Aura.colors = {
	{rgb(91,247,195)},
	{rgb(91,228,255), rgb(67,113,255), rgb(188,76,255)},
	{rgb(255,211,39), rgb(255,88,22), rgb(255,51,132), rgb(175,74,255), rgb(43,228,255)},
}

-- Attachments keep the halo out of the animal's bounds, hit tests and walking radius.
function Aura.attach(body, tier)
	local colors = Aura.colors[tier]
	local n = tier == 3 and 12 or 8
	local nodes, tips, flames = {}, {}, {}
	local function beam(a,b,from,to)
		local line = Instance.new("Beam")
		line.Attachment0, line.Attachment1 = a,b
		line.LightEmission, line.LightInfluence = .75,0
		line.FaceCamera = true
		line.Color = ColorSequence.new(from,to)
		line.Transparency = NumberSequence.new(.12)
		line.Segments = 3
		line.Parent = a
		return line
	end
	for i=1,n do
		nodes[i] = Instance.new("Attachment",body)
		nodes[i].Name = "Halo"
		tips[i] = Instance.new("Attachment",body)
		tips[i].Name = "RayTip"
	end
	local arcs, rays = {}, {}
	for i,node in nodes do
		local tint = colors[(i-1)%#colors+1]
		arcs[i] = beam(node,nodes[i%n+1],tint,colors[i%#colors+1])
		rays[i] = beam(node,tips[i],Color3.new(1,1,1),tint)
		rays[i].Width1 = 0
	end
	for _,side in {-1,1} do
		local anchor = Instance.new("Attachment",body)
		anchor.Name = "Flame"
		local fire = Instance.new("Fire")
		fire.Color = colors[1]
		fire.SecondaryColor = tier==3 and colors[2] or colors[3]
		fire.Heat = tier==3 and 6 or 4
		fire.Parent = anchor
		flames[side] = fire
	end
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Embers"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(colors[1],colors[#colors])
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(.36,0)
	sparks.Lifetime = NumberRange.new(.55,1.1)
	sparks.Speed = NumberRange.new(3,7)
	sparks.SpreadAngle = Vector2.new(40,40)
	sparks.Rate = tier==3 and 16 or 8
	sparks.Parent = body
	local light = Instance.new("PointLight",body)
	light.Name = "AuraLight"
	light.Color = colors[1]
	local last, visible = -math.huge,true
	local start
	return function(now,near,sleep)
		if near~=visible then
			visible = near
			for i,arc in arcs do
				arc.Enabled, rays[i].Enabled = near,near
			end
			for _,fire in flames do fire.Enabled = near end
			light.Enabled = near
			sparks.Enabled = near
		end
		if not near or now-last<1/30 then return end
		last = now
		start = start or now
		local burst = math.exp(-4*(now-start))
		local pulse = math.sin(now*3) + 4*burst
		local r = math.max(body.Size.X,body.Size.Y)*(.84+.035*pulse)*(1-.22*sleep)
		local center = Vector3.new(0, r*.5, -body.Size.Z*.49)
		for i,node in nodes do
			local angle = now*.48 + i*math.pi*2/n - burst*1.8
			local dir = Vector3.new(math.cos(angle),math.sin(angle),0)
			local length = (i%2==0 and .49 or .22)+.08*math.sin(now*5+i)
			node.Position = center+dir*r
			tips[i].Position = center+dir*r*(1+length)
			arcs[i].Width0,arcs[i].Width1 = r*.055,r*.055
			rays[i].Width0 = r*.17
		end
		for side,fire in flames do
			fire.Parent.Position = center+Vector3.new(side*r*.71,-r*.28,0)
			fire.Size = math.clamp(r*(tier==3 and 1.45 or 1.05),2,8)
		end
		light.Range = math.min(14,r*3)
		light.Brightness = (.7+.2*pulse)*(1-.6*sleep)
	end
end

return Aura
