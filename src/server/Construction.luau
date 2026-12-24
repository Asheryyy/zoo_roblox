local F = require(script.Parent.Field)
local L = require(game.ReplicatedStorage.Shared.Layout)
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local Expansion = require(script.Parent.Expansion)
local Http = game:GetService("HttpService")
local B = {}
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local palette = { rgb(120, 85, 50), F.mint, rgb(223, 109, 57), F.cream }
B.ground = {
	rgb(127, 185, 97),
	rgb(55, 149, 98),
	rgb(231, 188, 112),
	rgb(211, 242, 255),
	rgb(66, 181, 207),
	rgb(88, 68, 81),
	rgb(143, 161, 83),
}
local M = Enum.Material
function B.fence(index)
	return ({ M.Wood, M.WoodPlanks, M.Sandstone, M.Ice, M.Glass, M.Basalt, M.Slate })[index]
end
local function scenery(folder, id, cf)
	local function piece(n, s, x, y, z, color, material)
		return F.block(folder, n, s, cf * C(x, y, z), color, material)
	end
	if id == "Meadow" then
		for i=-1,1 do
			piece("Hedge",V(2.6,2.5,2.6),i*1.65,1.1,i*.4,rgb(71,162,76)).Shape=Enum.PartType.Ball
			piece("Flower",V(.9,.9,.9),i*1.65,2.2,i*.4+.4,i==0 and F.gold or F.cream).Shape=Enum.PartType.Ball
		end
	elseif id=="Cactus" then
		local green=rgb(49,156,111)
		piece("Cactus",V(1.5,5.6,1.5),0,2.9,0,green)
		for _,side in {-1,1} do
			piece("Arm",V(2,.85,1),side,2.5+side*.6,0,green)
			piece("Bud",V(1,1.8,1),side*1.5,3+side*.6,0,green)
		end
		piece("Bloom",V(1,1,1),0,6,0,rgb(255,91,121)).Shape=Enum.PartType.Ball
	elseif id=="Ice" or id=="Volcano" then
		for i=-1,1 do
			local h=i==0 and 6 or 3.5
			local lava=id=="Volcano"
			piece("Crag",V(2,h,2),i*1.8,h/2,0,lava and F.ink or rgb(115,200,239),lava and M.Basalt or M.Ice)
			piece("Crest",V(2.1,.6,2.1),i*1.8,h,0,lava and rgb(255,91,27) or F.cream,lava and M.Neon or M.Snow)
		end
	elseif id == "Peak" or id == "Waterfall" then
		for i = -1, 1 do
			local h = i == 0 and 8 or 5
			piece("Rock", V(2, h, 3), i * 1.85, h / 2, -1.2, rgb(95, 114, 125), M.Slate)
		end
		if id == "Waterfall" then
			local flow = piece("Falls", V(2.3, 7.8, 0.5), 0, 4, 0.6, rgb(109, 218, 253), M.Glass)
			piece("Pool", V(5, 0.45, 2.4), 0, 0.3, 1.6, flow.Color, M.Glass)
			for i = -2, 2 do
				piece("Foam", V(0.6, 0.55, 0.7), i * 0.56, 0.65, 0.9, F.cream).Shape = Enum.PartType.Ball
			end
		end
	elseif id == "Fish" then
		piece("Pond", V(5.8, 0.65, 5.8), 0, 0.38, 0, rgb(35, 173, 207), M.Glass)
		for i = -1, 1 do
			local fish = piece("Koi", V(0.65, 0.48, 1.55), i * 1.38, 0.73, i * 0.5, F.gold)
			fish.Shape = Enum.PartType.Ball
			piece("Fin", V(0.8, 0.2, 0.65), i * 1.38, 0.76, i * 0.5 - 0.8, F.cream)
		end
	elseif id == "Palm" then
		piece("Trunk", V(0.7, 6, 0.7), 0, 3, 0, palette[1], M.Wood)
		for i = 1, 5 do
			F.block(
				folder,
				"Leaf",
				V(1.45, 0.42, 3),
				cf * C(0, 6, 0) * CFrame.Angles(0.24, i * 1.257, 0) * C(0, 0, 1.4),
				F.mint,
				M.Grass
			)
		end
	elseif id == "Lantern" then
		piece("Post", V(0.34, 5, 0.34), 0, 2.5, 0, F.ink)
		local lamp = piece("Light", V(1.5, 2, 1.5), 0, 5, 0, palette[3], M.Neon)
		piece("Roof", V(2, 0.4, 2), 0, 6.2, 0, F.ink)
		local light = Instance.new("PointLight", lamp)
		light.Range = 9
		light.Color = F.gold
	elseif id == "Arcade" then
		piece("Paving", V(6, 0.3, 6), 0, 0.2, 0, rgb(54, 73, 94), M.Marble)
		for _, s in { -1, 1 } do
			piece("Strip", V(0.25, 0.12, 6), s * 2.45, 0.4, 0, F.gold, M.Neon)
		end
	end
end
function B.paint(z, slot, folder, cf)
	local p = z.layout[slot]
	cf *= CFrame.Angles(0, (p.rot or 0) * math.pi / 2, 0)
	F.block(folder, "Habitat", V(28, 0.12, 28), cf * C(0, 0.14, 0), B.ground[p.habitat])
	local feature=({"Meadow","Palm","Cactus","Ice","Fish","Volcano","Waterfall"})[p.habitat]
	scenery(folder,feature,cf*C(10,0,-10))
	if p.habitat > 1 then
		for i = -1, 1 do
			local rock = F.block(
				folder,
				"Rock",
				V(2, 2 + i * 0.6, 2.5),
				cf * C(-11 + i * 1.25, 1, -10 + i),
				B.ground[p.habitat]:Lerp(F.ink, 0.3)
			)
			rock.CFrame *= CFrame.Angles(0.2, i, 0.35 * i)
		end
	end
	F.block(folder,"Border",V(28,.13,.45),cf*C(0,.18,-14),palette[p.color])
end

-- One fence surrounds the habitat plots. Leave gates on all four sides.
function B.yard(z)
	local yard = F.folder(z.model.Pens,"Yard")
	local center = z.cf*C(0,0,-33)
	for i=1,4 do
		local along = i%2==0
		local edge = center*CFrame.Angles(0,i*math.pi/2,0)*C(0,0,along and 41 or 74)
		local n = along and 8 or 4
		local span = ((along and 74 or 41)-8)/n
		for _,side in {-1,1} do
			for j=0,n do
				local post=edge*C(side*(8+j*span),0,0)
				F.block(yard,"Post",V(1.3,3.6,1.3),post*C(0,1.8,0),palette[1],Enum.Material.Wood)
				F.block(yard,"Cap",V(1.55,.4,1.55),post*C(0,3.7,0),j==0 and F.gold or F.cream)
				if j<n then
					for _,y in {1,2.4} do
						F.block(yard,"Rail",V(span,.62,.65),post*C(side*span/2,y,0),palette[1],Enum.Material.Wood)
					end
				end
			end
		end
	end
end
local function publish(z)
	z.model:SetAttribute("Layout", Http:JSONEncode(z.layout))
end
local function tile(z, id, x, y, rot, loading)
	local key = L.cell(x, y, z.progress.owned.Annex)
	if not key or not L.tiles[id] or not L.integer(rot, 0, 3) then
		return false, "Ô không hợp lệ"
	end
	local old = z.tiles[key]
	local cost = L.tiles[id]
	if id ~= "Erase" then
		if
			not L.garden(x, y)
			and not Zoo.canBuildHere(x, y, z.layout, id)
			and not (loading and Zoo.canPlaceDecor(x, y, z.layout))
		then
			return false, "Vướng chuồng hoặc quầy"
		end
		if old and old.id == id and old.rot == rot then
			return false, "Đã đặt"
		end
		if not old and z.numTiles >= 180 then
			return false, "Tối đa 180 ô"
		end
		if not loading then
			if z.cash.Value < cost then
				return false, "Thiếu tiền"
			end
			z.cash.Value -= cost
		end
	end
	if old then
		z.tiles[key] = nil
		z.numTiles -= 1
		z.model.Tiles[key]:Destroy()
	end
	if id == "Erase" then
		return true, "Đã dọn"
	end
	z.numTiles += 1
	z.tiles[key] = { id = id, x = x, z = y, rot = rot }
	local folder = F.folder(z.model.Tiles, key)
	local cf = z.cf * C(x, 0, y) * CFrame.Angles(0, math.pi * rot / 2, 0)
	if table.find({ "Arcade", "Waterfall", "Peak", "Fish", "Palm", "Lantern" }, id) then
		scenery(folder, id, cf)
	elseif id == "Fence" then
		for _, s in { -1, 1 } do
			F.block(folder, "Post", V(0.42, 3, 0.42), cf * C(s * 2.76, 1.5, 0), palette[1], Enum.Material.Wood, true)
			F.block(
				folder,
				"Beam",
				V(6, 0.35, 0.34),
				cf * C(0, 1.75 + s * 0.65, 0),
				palette[1],
				Enum.Material.Wood,
				true
			)
		end
	elseif id == "Path" then
		F.block(folder, "Stone", V(5.95, 0.22, 5.95), cf * C(0, 0.16, 0), rgb(220, 197, 155), Enum.Material.Cobblestone)
	else
		F.block(folder, "Water", V(6, 0.23, 6), cf * C(0, 0.16, 0), rgb(63, 171, 211), Enum.Material.Glass)
		if id == "Bridge" then
			for i = -2, 2 do
				F.block(
					folder,
					"Plank",
					V(5, 0.4, 1.14),
					cf * C(0, 0.54 - 0.05 * i * i, 1.2 * i),
					rgb(167, 112, 67),
					Enum.Material.Wood,
					true
				)
			end
		end
	end
	return true, L.names[id] .. " • -$" .. cost
end
function B.start(z, data)
	publish(z)
	z.model:SetAttribute("Materials", z.materials)
	F.folder(z.model, "Tiles")
	z.tiles = {}
	z.numTiles = 0
	if type(data) == "table" then
		for _, v in data do
			if type(v) == "table" then
				tile(z, v.id, v.x, v.z, v.rot, true)
			end
		end
	end
end
local function relocate(z, a, slot, side)
	local p = z.layout[slot]
	local offset = math.min(5.5, a.fullReach) * side
	local cf = z.cf * C(p.x + offset, 0.1, p.z)
	a.reach = a.fullReach - math.abs(offset)
	local delta = cf.Position - a.penCenter
	a.penCenter = cf.Position
	a.home = cf
	a.slot = slot
	a.part:PivotTo(cf)
	a.part:SetAttribute("Slot", slot)
	a.part:SetAttribute("Origin", cf)
	a.part:SetAttribute("From", cf)
	a.part:SetAttribute("To", cf)
	a.part:SetAttribute("Dur", 0)
	if a.perch then
		a.perch:PivotTo(a.perch:GetPivot() + delta)
	end
end
function B.arrange(z, slot)
	local ids = {}
	for uid, a in z.animals do
		if a.slot == slot then
			table.insert(ids, uid)
		end
	end
	table.sort(ids)
	for i, uid in ids do
		relocate(z, z.animals[uid], slot, #ids == 1 and 0 or (i == 1 and -1 or 1))
	end
end
function B.bind(actions, build)
	local function redraw(z, i)
		for _, prefix in { "Fence", "Service" } do
			local old = z.model.Pens:FindFirstChild(prefix .. i)
			if old then
				old:Destroy()
			end
		end
		if i > z.pens then
			return
		end
		build(z, i)
		Expansion.pen(z, i)
		B.arrange(z, i)
	end
	function actions.Plan(z, index, mode)
		if not L.integer(index, 1, 3) or (z.planAt or 0) > os.clock() then
			return false, "Chờ 2 giây"
		end
		local key = tostring(index)
		if mode == "Save" then
			z.plans[key] = { layout = L.copy(Zoo.PEN_SLOTS, z.layout), tiles = table.clone(z.tiles) }
			z.model:SetAttribute("Plan" .. key, true)
			return true, "Đã lưu thiết kế " .. key
		end
		local plan = z.plans[key]
		if mode ~= "Load" or not plan then
			return false, "Chưa có thiết kế"
		end
		local layout = L.copy(Zoo.PEN_SLOTS, plan.layout)
		for _, d in z.decor do
			if not Zoo.canPlaceDecor(d.x, d.z, layout) then
				return false, "Hãy dời nội thất đang chắn chuồng"
			end
		end
		z.planAt = os.clock() + 2
		local old = z.layout
		z.layout = layout
		for _, pile in z.model.Poop:GetChildren() do
			local slot = pile:GetAttribute("Slot")
			if slot then
				local delta = V(layout[slot].x - old[slot].x, 0, layout[slot].z - old[slot].z)
				pile.Position += delta
				for _, part in pile:GetChildren() do
					if part:IsA("BasePart") then
						part.Position += delta
					end
				end
			end
		end
		for i in layout do
			redraw(z, i)
		end
		z.model.Tiles:Destroy()
		B.start(z, plan.tiles)
		return true, "Đã áp dụng thiết kế " .. key
	end
	function actions.Tile(z, ...)
		if os.clock() < (z.tileAt or 0) then
			return false, "Chậm lại"
		end
		z.tileAt = os.clock() + 0.055
		local id, x, y, r = ...
		return tile(z, id, x, y, r, false)
	end
	function actions.Design(z, i, mode, x, y)
		if not L.integer(i, 1, z.pens) or os.clock() < (z.editAt or 0) then
			return false, "Chọn chuồng đã mở"
		end
		z.editAt = os.clock() + 0.3
		local p = z.layout[i]
		if mode == "Move" then
			local layout, j = L.move(z.layout, i, x, y, z.decor, z.tiles)
			if not layout then
				return false, "Vướng đồ hoặc ngoài khu chuồng"
			end
			local prev = z.layout
			z.layout = layout
			for _, pile in z.model.Poop:GetChildren() do
				local n = pile:GetAttribute("Slot")
				if n and (n == i or n == j) then
					local shift = V(layout[n].x - prev[n].x, 0, layout[n].z - prev[n].z)
					pile.Position += shift
					for _, piece in pile:GetChildren() do
						if piece:IsA("BasePart") then
							piece.Position += shift
						end
					end
				end
			end
			if j then
				redraw(z, j)
			end
		elseif mode == "Rotate" then
			p.rot = ((p.rot or 0) + 1) % 4
		elseif mode == "Color" then
			p.color = p.color % #palette + 1
		elseif mode == "Habitat" then
			if not L.integer(x, 1, #L.habitats) or p.habitat == x then
				return false, "Chọn sinh cảnh khác"
			end
			if x ~= 1 then
				if z.materials < 2 or z.cash.Value < 80 then
					return false, "Cần 2 vật liệu và $80"
				end
				z.materials -= 2
				z.cash.Value -= 80
				z.model:SetAttribute("Materials", z.materials)
			end
			p.habitat = x
		elseif mode == "Resident" then
			local a = z.animals[x]
			if not a or a.slot == i or L.free(z.animals, z.pens, i) ~= i then
				return false, "Chọn thú khác hoặc chuồng còn chỗ"
			end
			local previous = a.slot
			a.slot = i
			B.arrange(z, previous)
			B.arrange(z, i)
			return true, a.name .. " → chuồng " .. i
		else
			return false, "Thao tác không hợp lệ"
		end
		redraw(z, i)
		publish(z)
		return true, "Chuồng " .. i .. " • " .. L.habitats[p.habitat] .. " • " .. L.colors[p.color]
	end
end
return B
