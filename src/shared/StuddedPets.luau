-- Local +Z faces visitors. Head parts and legs use the existing client animation hooks.
local pets = {}
local ink, white, peach = {26,24,42}, {255,252,244}, {255,198,154}
local gold, cocoa, ice = {255,202,28}, {102,51,30}, {111,232,255}
local coats = {
	Monkey={151,76,39}, Penguin={38,44,94}, Zebra=white, Giraffe={255,182,44},
	Elephant={132,155,201}, Mammoth={128,64,39}, Rhino={130,141,173}, Hippo={171,122,185},
}

local function build(id, add, tint, glow)
	local coat = tint or coats[id]
	local head = false
	local function part(n,c,x,y,z,w,h,d,roll,pitch,ball)
		local cf = CFrame.new(x,y,z)*CFrame.Angles(pitch or 0,0,roll or 0)
		local p = add(n,{w,h,d},cf,c,ball and Enum.PartType.Ball or nil,
			glow and n=="Body" and Enum.Material.Neon or nil)
		if head then p:SetAttribute("OnHead",true) end
		return p
	end
	local function oval(n,c,x,y,z,w,h,d,roll,pitch)
		return part(n,c,x,y,z,w,h,d,roll,pitch,true)
	end
	local function eyes(y,z,x,r)
		for _,s in {-1,1} do
			oval("Eye",ink,s*x,y,z,r,r*1.16,r*.56)
			oval("Glint",white,s*x-r*.11,y+r*.23,z+r*.24,r*.32,r*.32,r*.15)
		end
	end
	-- Fit square studs to the front of a curved surface.
	local function studs(c,y,z,radius,depth)
		for i=-1,1 do
			local a=i*.49
			part("Stud",c,radius*math.sin(a),y,z+depth*math.cos(a),.17,.17,.095).CFrame *= CFrame.Angles(0,a,0)
		end
	end
	local penguin, monkey = id=="Penguin", id=="Monkey"
	local tall, zebra = id=="Giraffe", id=="Zebra"
	local wool = id=="Mammoth"
	local trunk = wool or id=="Elephant"
	local hippo = id=="Hippo"
	local orange = {255,137,24}
	if penguin then
		local root = oval("Body",coat,0,1.49,0,2.48,2.68,2.12)
		oval("Belly",white,0,1.29,.65,1.89,2.05,1.09)
		studs(white,1.28,.65,.945,.545)
		for _,s in {-1,1} do
			oval("Leg",orange,s*.54,.22,.32,.86,.44,1.18):SetAttribute("Swing",s)
			oval("Flipper",coat,s*1.22,1.59,0,.48,1.51,.95,s*.54):SetAttribute("Swing",-s)
		end
		head=true
		oval("Head",coat,0,2.51,0,2.31,1.99,2.09)
		eyes(2.53,.91,.55,.38)
		oval("Beak",orange,0,2.29,1.05,.66,.39,.61)
		for i=-1,1 do
			part("Crystal",i==0 and ice or {79,200,250},i*.37,3.5-math.abs(i)*.13,-.09,.32,.83,.38,-i*.57,-.28)
			part("Stud",ice,i*.37,3.53-math.abs(i)*.13,.11,.16,.16,.09,-i*.57)
		end
		studs(coat,2.97,0,1.03,.93)
		return root
	end

	-- Width, height, length, shoulder height and leg width.
	local w,h,d,leg,foot = 3.6,3.25,5.05,1.95,1.14
	if monkey then w,h,d,leg,foot=1.99,1.88,2.55,1.18,.62
	elseif tall or zebra then w,h,d,leg,foot=2.45,2.37,4.08,tall and 3.05 or 2.04,.68
	elseif wool then w,h,d,leg,foot=4.2,3.8,5.8,2.38,1.35 end
	local y=leg+h*.27
	local root=oval("Body",coat,0,y,0,w,h,d)
	for _,s in {-1,1} do
		for _,q in {-1,1} do
			part("Leg",coat,s*w*.28,leg/2,q*d*.295,foot,leg,foot):SetAttribute("Swing",s*q)
		end
		if zebra then continue end
		for i=-2,2 do
			local z=i*d*.155
			local k=math.sqrt(1-(z*2/d)^2)
			for j=0,1 do
				local angle=j*.61
				local spot=tall and (i+j)%2==0
				local size=spot and .52 or .19
				part("Stud",spot and cocoa or coat,s*w*.5*k*math.cos(angle),y+h*.5*k*math.sin(angle),z,
					.12,size,size,s*angle)
			end
		end
	end
	if zebra then
		for i=-2,2 do
			local k=math.sqrt(1-(i*.31)^2)
			oval("Stripe",ink,0,y,i*d*.155,w*k+.075,h*k+.075,.3)
		end
	end
	if monkey then
		local last=Vector3.new(0,y,-1)
		for i=0,9 do
			local a=i*.47
			local pos=Vector3.new(0,y+.63-.63*math.cos(a),-1.62-.63*math.sin(a))
			local link=part("Curl",coat,0,0,0,.23,.23,(pos-last).Magnitude+.08)
			link.CFrame=CFrame.lookAt((pos+last)/2,pos)
			last=pos
		end
		for i=-1,1 do
			part("Bolt",gold,0,y+1.57+i*.3,-1.65-i*.12,.23,i==0 and .22 or .65,i==0 and .61 or .23,0,-.57)
		end
	else
		part("Tail",zebra and ink or coat,0,y,-d*.5-.27,.24,.24,1.13,0,-.76)
	end

	local z=d*.39
	local cy=y+h*.34
	if tall or zebra then
		local length=tall and 4.05 or 1.43
		part("Neck",coat,0,cy+length*.42,z-.16,1.21,length+.8,1.25,0,.14)
		for j=1,(tall and 6 or 3) do
			local offset=length*j/(tall and 6 or 3)
			part("Mane",tall and cocoa or ink,0,cy+offset,z-.85+offset*.14,.56,.77,.48,0,.15)
			if tall then
				for _,side in {-1,1} do
					part("Patch",cocoa,side*.59,cy+offset-.23,z-.14+offset*.14+.21*(-1)^j,.1,.46,.49,0,.28)
				end
			end
		end
		cy+=length
		z+=length*.14
	end
	head=true
	if monkey then
		oval("Head",coat,0,cy,z,2.42,2.22,2.07)
		for _,s in {-1,1} do
			oval("Ear",coat,s*1.12,cy,z,.88,.96,.57)
			oval("Inner",peach,s*1.16,cy,z+.21,.56,.63,.26)
			oval("Mask",peach,s*.37,cy,z+.7,1.24,1.49,.77)
			part("Tuft",gold,s*.18,cy+1.06,z,.32,.55,.48,s*.66)
		end
		eyes(cy+.06,z+1.055,.48,.37)
		oval("Muzzle",peach,0,cy-.35,z+1.02,1.04,.63,.56)
		oval("Nose",cocoa,0,cy-.22,z+1.29,.29,.16,.13)
		studs(coat,cy+.8,z,.84,.73)
	elseif tall or zebra then
		oval("Head",coat,0,cy,z,2.24,2.22,2.34)
		eyes(cy+.08,z+.95,.61,.43)
		local muzzle=tall and {255,216,132} or {67,64,88}
		oval("Muzzle",muzzle,0,cy-.46,z+1,1.84,1.1,1.28)
		studs(coat,cy+.55,z,.97,1.02)
		for _,s in {-1,1} do
			oval("Nostril",ink,s*.35,cy-.38,z+1.58,.17,.22,.11)
			oval("Ear",coat,s*.97,cy+.83,z,.53,1.02,.54,-s*.85)
			oval("Inner",peach,s*.99,cy+.87,z+.19,.28,.64,.21,-s*.85)
			if tall then
				part("Horn",coat,s*.48,cy+1.22,z,.24,.69,.26)
				oval("Knob",cocoa,s*.48,cy+1.6,z,.48,.48,.48)
			else
				part("Fringe",ink,s*.24,cy+.98,z+.44,.45,.46,.78,s*.33,.3)
			end
		end
	elseif trunk then
		oval("Head",coat,0,cy,z,3.55,3.34,3.07)
		eyes(cy+.1,z+1.31,.88,.53)
		for _,s in {-1,1} do
			oval("Ear",coat,s*1.77,cy,z-.22,2.12,2.85,.83,-s*.27)
			oval("Inner",wool and cocoa or {233,156,181},s*1.92,cy,z+.04,1.49,2.09,.45,-s*.27)
			oval("Tusk",white,s*.82,cy-.98,z+1.73,.42,.47,wool and 2.48 or 1.29,0,.28)
			if wool then
				oval("Ivory",white,s*.82,cy-.86,z+2.78,.36,1.3,.36,0,.48)
			end
		end
		if wool then
			for i=-2,2 do
				part("Fringe",i%2==0 and cocoa or coat,i*.54,cy+1.11,z+.81,.62,1.03,.86,i*.14,-.28)
			end
		else
			studs(coat,cy+.76,z,1.58,1.37)
		end
		part("Trunk",coat,0,cy-1.51,z+1.58,.85,3.15,.88)
	else
		oval("Head",coat,0,cy,z,3.27,2.9,2.86)
		eyes(cy+.39,z+1.12,.85,.48)
		local snout=hippo and {215,145,188} or coat
		oval("Snout",snout,0,cy-.52,z+1.14,hippo and 3.38 or 2.64,1.71,1.79)
		for _,s in {-1,1} do
			oval("Ear",coat,s*1.13,cy+1.13,z,.67,.88,.6,-s*.46)
			oval("Inner",peach,s*1.13,cy+1.13,z+.23,.38,.55,.22,-s*.46)
			oval("Nostril",ink,s*.6,cy-.43,z+(hippo and 1.97 or 1.92),.29,.21,.15)
			if hippo then part("Tooth",white,s*.83,cy-1.14,z+1.64,.39,.54,.32) end
		end
		if not hippo then
			oval("Horn",white,0,cy+.4,z+1.68,.69,1.51,.72,0,.32)
			oval("Horn",white,0,cy+1,z+1.03,.45,.79,.43,0,.35)
		end
		studs(snout,cy-.74,z+1.14,hippo and 1.62 or 1.28,.866)
	end
	return root
end

for id in coats do
	pets[id] = function(add, tint, glow)
		return build(id, add, tint, glow)
	end
end
return pets
