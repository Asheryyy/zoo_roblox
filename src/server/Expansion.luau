local P = require(game.ReplicatedStorage.Shared.Progress)
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local F = require(script.Parent.Field)
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local block = F.block
local Expansion = {}
local colors = {
	F.mint,
	rgb(232, 111, 92),
	rgb(78, 133, 196),
	rgb(231, 111, 72),
	rgb(166, 114, 186),
	rgb(64, 161, 188),
	F.mint,
	F.gold,
}

local function create(z, index, cf, parent)
	local item = P.catalog[index]
	local id = item[1]
	local tint = colors[index]
	if index <= 3 then
		F.person(parent, cf * C(0, 0, 3), tint)
	elseif index <= 6 then
		local stories = index == 6 and 3 or 1
		for i = 1, stories do
			local origin = cf * C(0, (i - 1) * 5, 0)
			block(parent, "Wall", V(10, 5, 6), origin * C(0, 2.5, 0), F.cream)
			for s = -1, 1 do
				block(parent, "Window", V(2.2, 3, 0.2), origin * C(3 * s, 2.2, 3), i == 1 and F.ink or tint)
			end
			block(parent, "Floor", V(11, 0.5, 7), origin * C(0, 5, 0), tint)
		end
		for j = -3, 3 do
			block(
				parent,
				"Awning",
				V(1.5, 0.28, 2.6),
				cf * C(j * 1.5, 4.65, 3.8) * CFrame.Angles(0.22, 0, 0),
				j % 2 == 0 and tint or F.cream
			)
		end
		block(parent, "Counter", V(8, 1.6, 1.2), cf * C(0, 0.8, 3.4), tint)
	elseif id == "Annex" then
		local base = z.cf * C(0, 0, -89)
		block(parent, "Garden", V(110, 0.3, 26), base, F.mint, Enum.Material.Grass, true)
		for _, side in {-1,1} do
			F.board(parent,"GardenSign",base*C(side*39,4,-12),17,4,"VƯỜN MỞ RỘNG\nXây đường • ao • cầu • rào")
		end
		for _, side in { -1, 1 } do
			local post = base * C(side * 21, 0, 0)
			block(parent, "Slide", V(6, 0.45, 15), post * C(0, 3, 0) * CFrame.Angles(0.39, 0, 0), F.gold, nil, true)
			for i = 1, 5 do
				block(parent, "Step", V(6, i, 1), post * C(0, i / 2, -12 + i), colors[i], nil, true)
			end
		end
		for i = -2, 2 do
			local pad = block(parent, "Bounce", V(6, 0.5, 6), base * C(i * 7, 0, 7), F.gold, Enum.Material.Neon, true)
			pad.CanTouch = true
			pad.Touched:Connect(function(hit)
				local root = F.root(z.player)
				if
					root
					and hit.Parent == z.player.Character
					and not z.racing
					and not z.player:GetAttribute("Carrying")
					and root.AssemblyLinearVelocity.Y <= 1
				then
					root.AssemblyLinearVelocity = V(0, 85, 0)
				end
			end)
		end
	end
end

function Expansion.stopCart(z)
	z.player:SetAttribute("ParkCart", nil)
	local _, hum = F.root(z.player)
	if hum and not z.player:GetAttribute("Carrying") then
		hum.WalkSpeed = Zoo.PLAYER_SPEED
	end
end

local function stand(z, index)
	local row = index <= 4 and -1 or 1
	local x = row * (20 + ((index - 1) % 4) * 14)
	local cf = z.cf * C(x, 0, 18)
	local item = P.catalog[index]
	local id, name, price, perk = table.unpack(item)
	local folder = F.folder(z.model, id)
	local board, label = F.board(folder, "Sign", cf * C(0, 6.8, 3.5), 11, 3.4, "")
	local function activate(p)
		create(z, index, cf, folder)
		label.Text = name .. "\n" .. perk
		p.Enabled = id == "Cart"
		if id == "Cart" then
			p.ActionText = "Lên xe • bấm lại để xuống"
		end
	end
	label.Text = name .. " • $" .. price .. "\n" .. perk
	local p = F.prompt(z, board, name, "Mua $" .. price, function(prompt, root)
		if z.progress.owned[id] then
			if id ~= "Cart" or z.player:GetAttribute("Carrying") then
				return
			end
			if z.player:GetAttribute("ParkCart") then
				Expansion.stopCart(z)
			else
				z.player:SetAttribute("ParkCart", true)
				root.Parent:FindFirstChildOfClass("Humanoid").WalkSpeed = 48
				F.tell(z, "Xe điện • nhảy để xuống")
			end
			return
		end
		if not next(z.animals) then
			F.tell(z, "Mua thú đầu tiên trước nhé")
			return
		end
		if not F.pay(z, price) then
			return
		end
		z.progress.owned[id] = true
		activate(prompt)
		F.fxTo(z.player,"GuideDone",id)
		F.tell(z, name .. " • " .. perk)
	end)
	if z.progress.owned[id] then
		activate(p)
	end
end

function Expansion.pen(z, slot)
	local t = z.progress
	local pos = z.layout[slot]
	local cf = z.cf*C(pos.x,0,pos.z)*CFrame.Angles(0,(pos.rot or 0)*math.pi/2,0)*C(0,0,Zoo.PEN_SIZE/2)
	local holder = F.folder(z.model.Pens, "Service" .. slot)
	local upgrade, label = F.board(holder, "Upgrade", cf * C(-9, 4, 1), 6, 2.2, "")
	local toy = block(holder, "Toys", V(2, 1, 2), cf * C(9, 1, 2), F.gold)
	local camera = block(holder, "Photo", V(2, 1.2, 1), cf * C(5, 3.6, 0), F.ink)
	block(holder, "Lens", V(0.85, 0.85, 0.28), camera.CFrame * C(0, 0, 0.6), F.mint, Enum.Material.Neon)
	local function paint(p)
		local level = t.levels[slot]
		local price = P.penCost(level)
		label.Text = "Chuồng " .. slot .. " • Cấp " .. level .. "\n+" .. (level - 1) * 12 .. "% tiền vé"
		p.Enabled = price ~= nil
		if price then
			p.ActionText = "Nâng cấp $" .. price
		end
		upgrade.Color = colors[math.ceil(level / 2)]:Lerp(F.ink, 0.65)
		for i = 1, level do
			if not holder:FindFirstChild("Gem" .. i) then
				block(
					holder,
					"Gem" .. i,
					V(0.35, 0.35, 0.28),
					upgrade.CFrame * C((i - 5.5) * 0.52, -0.93, 0.28),
					F.gold,
					Enum.Material.Neon
				)
			end
		end
	end
	local p = F.prompt(z, upgrade, "Chuồng " .. slot, "Nâng cấp", function(prompt)
		local price = P.penCost(t.levels[slot])
		if not price or not F.pay(z, price) then
			return
		end
		t.levels[slot] += 1
		paint(prompt)
		F.fxTo(z.player,"GuideDone","Upgrade")
		F.tell(z, label.Text)
	end)
	paint(p)
	z.repaint[slot] = function()
		paint(p)
	end
	local station=cf*C(0,0,-10)
	local function install(kind)
		local old=holder:FindFirstChild("Playset")
		if old then old:Destroy() end
		local kit=F.folder(holder,"Playset")
		kit:SetAttribute("Base",station)
		kit:SetAttribute("Kind",kind)
		z.model:SetAttribute("Toy"..slot,kind)
		local function piece(name,x,y,d,w,h,l,col)
			return block(kit,name,V(w,h,l),station*C(x,y,d),col)
		end
		if kind=="Ball" then
			piece("Ball",0,1.45,0,2.5,2.5,2.5,F.gold).Shape=Enum.PartType.Ball
		elseif kind=="Swing" then
			for _,side in {-1,1} do
				piece("Post",side*5,4,0,.5,8,.5,F.ink)
				piece("Rope",side*4,4.5,0,.16,7,.16,F.cream)
			end
			piece("Beam",0,8,0,11,.6,.6,F.mint)
			piece("Seat",0,1,0,9,.45,3,F.gold)
		elseif kind=="Scratch" then
			piece("Base",0,.5,0,3,.6,3,F.ink)
			piece("Post",0,3,0,1.7,5,1.7,rgb(206,136,75))
			for i=1,5 do piece("Wrap",0,i,0,1.85,.28,1.85,F.cream) end
			piece("Top",0,5.6,0,2,1,2,F.gold)
		else
			local pool=kind=="Pool"
			piece("Rim",0,.5,0,12,.7,7,pool and F.cream or F.gold)
			piece("Surface",0,.9,0,11,.2,6,pool and rgb(62,196,255) or F.ink)
		end
		z.nextPlay[slot]=0
	end
	if t.toys[slot] then install(t.toyKinds[slot]) end
	local prompt
	z.playsets[slot]=function(kind)
		if not t.toys[slot] then
			if not F.pay(z,150) then return false,"Cần 150 vàng" end
			t.toys[slot]=true
		end
		t.toyKinds[slot]=kind
		install(kind)
		prompt.ActionText="Thức ăn đặc biệt $35"
		F.fxTo(z.player,"GuideDone","Toys")
		return true,Zoo.Toys[kind].." • Chuồng "..slot.." +8% vé"
	end
	prompt=F.prompt(z,toy,"Đồ chơi và thức ăn",t.toys[slot] and "Thức ăn đặc biệt $35" or "Mua bóng $150 • +8% vé",function()
		if not F.at(z,slot) then F.tell(z,"Chuồng đang trống") return end
		if not t.toys[slot] then z.playsets[slot]("Ball") return end
		if (z.fed[slot] or 0)>os.clock() then F.tell(z,"Thú vẫn còn no") return end
		if not F.pay(z,35) then return end
		z.fed[slot]=os.clock()+120
		F.tell(z,"Chuồng "..slot.." • +50% vé trong 120 giây")
	end)
	local lastPhoto
	local photoPrompt = F.prompt(z, camera, "Máy ảnh", "Chụp thú", function()
		local a = F.at(z, slot)
		for _,candidate in z.animals do
			if candidate.slot==slot and candidate~=lastPhoto then a=candidate break end
		end
		lastPhoto=a
		if not a then
			F.tell(z, "Chuồng đang trống")
			return
		end
		F.fxTo(z.player, "Puff", camera.Position)
		F.credit(z, "photos", a.name)
		F.fxTo(z.player,"GuideDone","Photo")
		F.tell(z, "Ảnh " .. a.name .. " • " .. t.counts.photos .. "/5 loài hôm nay")
	end)
	photoPrompt.MaxActivationDistance = 5
end

function Expansion.play(z)
	local now=os.clock()
	for slot,due in z.nextPlay do
		if now<due or slot>z.pens then continue end
		local pets={}
		for _,a in z.animals do
			if a.slot==slot and not a.part:GetAttribute("Following") and not a.part:GetAttribute("Rider") then
				if now<(a.busyUntil or 0) then table.clear(pets) break end
				table.insert(pets,a)
			end
		end
		if #pets==0 then continue end
		table.sort(pets,function(a,b) return a.home.X<b.home.X end)
		local start=workspace:GetServerTimeNow()
		for i,a in pets do
			a.part:SetAttribute("PlaySide",i==1 and -1 or 1)
			a.part:SetAttribute("PlayAt",start)
			a.busyUntil=now+7
		end
		z.nextPlay[slot]=now+19
	end
end

function Expansion.start(z)
	z.playsets={}
	z.nextPlay={}
	z.fed = {}
	z.repaint = {}
	for i in P.catalog do
		stand(z, i)
	end
	for slot = 1, z.pens do
		Expansion.pen(z, slot)
	end
	local carrying = z.player:GetAttributeChangedSignal("Carrying"):Connect(function()
		if z.player:GetAttribute("Carrying") and z.player:GetAttribute("ParkCart") then
			Expansion.stopCart(z)
		end
	end)
	z.model.Destroying:Connect(function()
		carrying:Disconnect()
	end)
	task.spawn(function()
		while z.model.Parent do
			if z.player:GetAttribute("ParkCart") then
				local _, hum = F.root(z.player)
				if
					not hum
					or hum:GetState() == Enum.HumanoidStateType.Jumping
					or hum:GetState() == Enum.HumanoidStateType.Freefall
				then
					Expansion.stopCart(z)
				end
			end
			task.wait(0.15)
		end
	end)
end
return Expansion
