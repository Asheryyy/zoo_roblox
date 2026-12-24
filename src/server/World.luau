local F = require(script.Parent.Field)
local Expansion = require(script.Parent.Expansion)
local Rally = require(script.Parent.Rally)
local World = {}
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local block = F.block
local weather = { "Nắng", "Mưa", "Cầu vồng", "Tuyết", "Mưa sao", "Nhật thực" }
function World.ticket(z, a, price)
	local w = workspace:GetAttribute("ZooWeather")
	local bonus = math.floor((a.bond or 0) / 10) * 0.02
	if w == "Cầu vồng" then
		bonus += 0.2
	elseif w == "Mưa" and (a.look.body == "Hippo" or a.look.body == "Turtle") then
		bonus += 0.4
	elseif w == "Tuyết" and (a.look.body == "Penguin" or a.look.body == "PolarBear" or a.look.body == "Mammoth") then
		bonus += 0.4
	end
	return math.floor(price * (1 + bonus) + 0.5)
end
function World.start(zoos)
	Rally.start(zoos)
	task.spawn(function()
		local i = 1
		while true do
			workspace:SetAttribute("ZooWeather", weather[i])
			i = i % #weather + 1
			task.wait(135)
		end
	end)
end
function World.home(z)
	local ride = z.riding
	z.riding = nil
	z.onIsland = nil
	z.model:SetAttribute("Travel",nil)
	if ride then
		ride.cart:PivotTo(ride.station)
		if ride.root.Parent then
			ride.root.Anchored = false
		end
	end
	local root = F.root(z.player)
	if root then
		root.Parent:PivotTo(z.cf * C(0, 4, 67))
	end
end
local function tram(z)
	local track = F.folder(z.model, "Railway")
	local station = z.cf * C(-61, 0, 70)
	local car = Instance.new("Model")
	car.Name = "SafariExpress"
	car.Parent = track
	for _, s in { -1, 1 } do
		for _, offset in { -1.6, 1.6 } do
			block(track, "Rail", V(140, 0.16, 0.25), z.cf * C(0, 0.22, s * 70 + offset), F.ink, Enum.Material.Metal)
			block(track, "Rail", V(0.25, 0.16, 140), z.cf * C(s * 70 + offset, 0.22, 0), F.ink, Enum.Material.Metal)
		end
		for n = -9, 9 do
			block(track, "Sleeper", V(0.6, 0.14, 4.4), z.cf * C(n * 7.5, 0.16, s * 70), F.cream)
			block(track, "Sleeper", V(4.4, 0.14, 0.6), z.cf * C(s * 70, 0.16, n * 7.5), F.cream)
		end
	end
	local base = block(car, "Coach", V(5, 1, 9), station * C(0, 1, 0), F.mint)
	car.PrimaryPart = base
	block(car, "Roof", V(6, 0.6, 10), station * C(0, 7, 0), F.gold)
	block(car, "Bench", V(4, 1, 2), station * C(0, 2, 2), F.ink)
	for _, s in { -1, 1 } do
		for _, d in { -1, 1 } do
			block(car, "Pole", V(0.25, 6, 0.25), station * C(s * 2.25, 4, d * 4), F.cream)
			block(car, "Wheel", V(0.65, 1.8, 1.8), station * C(s * 2.3, 1, d * 3), F.ink).Shape = Enum.PartType.Cylinder
		end
	end
	local start = base.CFrame
	local sign =
		F.board(track, "Stop", z.cf * C(-61, 5, 62), 13, 4, "TÀU ĐIỆN • 1 vòng\nVề nhà để xuống")
	F.prompt(z, sign, "Tàu tham quan", "Lên tàu miễn phí", function(_, root)
		if z.signed or z.player:GetAttribute("Carrying") or z.riding or root.Anchored then
			return
		end
		Expansion.stopCart(z)
		local ride = { root = root, cart = car, station = start }
		z.riding = ride
		z.model:SetAttribute("Travel","Train")
		F.fxTo(z.player,"GuideDone","TrainRide")
		root.Anchored = true
		local route = { { -61, 70 }, { -70, 70 }, { -70, -70 }, { 70, -70 }, { 70, 70 }, { -61, 70 } }
		local began = os.clock()
		local ok, err = pcall(function()
			for i = 2, #route do
				local a, b = route[i - 1], route[i]
				local from, to = z.cf * V(a[1], 1, a[2]), z.cf * V(b[1], 1, b[2])
				local len = (to - from).Magnitude / 24
				repeat
					if z.riding ~= ride or not root.Parent or F.root(z.player) ~= root or not car.Parent then
						return
					end
					local t = math.min(1, (os.clock() - began) / len)
					local pt = from:Lerp(to, t)
					local pose = CFrame.lookAt(pt, pt + (to - from))
					car:PivotTo(pose)
					root.CFrame = pose * C(0, 3.6, 0)
					task.wait(0.04)
				until os.clock() - began >= len
				began += len
			end
		end)
		if z.riding == ride then
			if root.Parent then
				root.Anchored = false
			end
			if car.Parent then
				World.home(z)
			else
				z.model:SetAttribute("Travel",nil)
				z.riding = nil
			end
		end
		if not ok then
			warn("[Tram]", err)
		end
	end)
end
local function island(z)
	local folder = F.folder(z.model, "PrivateIsland")
	local cf = C(-900 - z.index * 240, 64, 0)
	block(folder, "Lagoon", V(158, 6, 158), cf * C(0, -3.5, 0), rgb(48, 180, 214), Enum.Material.Glass, true)
	block(folder, "Sand", V(102, 5, 102), cf * C(0, -2.5, 0), rgb(247, 220, 149), Enum.Material.Sand, true)
	block(folder, "Oasis", V(84, 1, 84), cf * C(0, 0, 0), rgb(117, 194, 103), Enum.Material.Grass, true)
	for i = 1, 9 do
		local base = cf * CFrame.Angles(0, math.pi * 2 * i / 9, 0) * C(0, 0, -36)
		block(folder, "Palm", V(2, 12, 2), base * C(0, 6, 0), rgb(152, 97, 58), Enum.Material.Wood)
		for j = 1, 5 do
			block(
				folder,
				"Frond",
				V(3, 1, 10),
				base * C(0, 12, 0) * CFrame.Angles(0.24, j * 1.257, 0) * C(0, 0, 3),
				F.mint,
				Enum.Material.Grass
			)
		end
		local fruit = block(folder, "Fruit", V(2, 2, 2), base * C(0, 3, 3), F.gold)
		fruit.Shape = Enum.PartType.Ball
	end
	local exit =
		F.board(folder, "Exit", cf * C(0, 5, 14), 18, 6, "ĐẢO DỪA\nVật liệu tự gửi về vườn")
	F.prompt(z, exit, "Bến tàu", "Về nhà", function()
		World.home(z)
	end)
	z.islandCF = cf
end
function World.attach(z, data)
	z.lounge = data.lounge == true
	z.island = data.island == true
	tram(z)
	local port, label = F.board(z.model, "Port", z.cf * C(64, 5, 54), 13, 5, "")
	local function open()
		island(z)
		label.Text = "ĐẢO DỪA\n+9 vật liệu mỗi 3 phút"
		task.spawn(function()
			while z.model.Parent do
				task.wait(180)
				if not z.model.Parent then break end
				z.materials=math.min(9999,z.materials+9)
				z.model:SetAttribute("Materials",z.materials)
				F.tell(z,"Đảo Dừa • +9 vật liệu")
			end
		end)
	end
	if z.island then
		open()
	else
		label.Text = "ĐẢO RIÊNG\nMở $2.500"
	end
	F.prompt(z, port, "Đảo Dừa", z.island and "Ra đảo" or "Mở đảo $2500", function(p, r)
		if z.signed or z.player:GetAttribute("Carrying") then
			F.tell(z, "Trả đồ và hủy đăng ký cúp trước")
			return
		end
		if not z.island then
			if not F.pay(z, 2500) then
				return
			end
			z.island = true
			open()
			p.ActionText = "Ra đảo"
		end
		Expansion.stopCart(z)
		z.onIsland = true
		F.fxTo(z.player,"GuideDone","Island")
		z.model:SetAttribute("Travel","Island")
		r.Parent:PivotTo(z.islandCF * C(0, 5, 20))
	end)
	local base = z.cf * C(-59, 0, 34)
	local sign, title =
		F.board(z.model, "VIPClub", base * C(0, 5, 6), 14, 4, "KHU VIP • $1.800\nGấp đôi lượt VIP")
	local function build()
		title.Text = "KHU VIP • ×2 khách VIP"
		block(z.model, "Canopy", V(16, 1, 12), base * C(0, 9, 0), F.gold)
		block(z.model, "Carpet", V(15, 0.2, 14), base * C(0, 0.25, 0), rgb(177, 55, 83))
		for _, s in { -1, 1 } do
			block(z.model, "Column", V(0.8, 9, 0.8), base * C(s * 7, 4.5, 4), F.cream)
			F.person(z.model, base * C(s * 3, 0.3, 0), F.ink)
		end
	end
	if z.lounge then
		build()
	else
		F.prompt(z, sign, "Khu VIP", "Xây $1800", function(p)
			if z.lounge or not F.pay(z, 1800) then
				return
			end
			p.Enabled = false
			z.lounge = true
			F.fxTo(z.player,"GuideDone","VIPClub")
			build()
		end)
	end
end
return World
