local F = require(script.Parent.Field)
local Expansion = require(script.Parent.Expansion)
local Construction = require(script.Parent.Construction)
local Shared = game.ReplicatedStorage.Shared
local Zoo = require(Shared.Zoo)
local Animal = require(Shared.AnimalModel)
local L = require(Shared.Layout)
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local Safari = {}
local regions = {
	{ "Tiger", "Parrot", 0, "Mưa rừng" },
	{ "Fennec", "Fennec", 75, "Gió cát" },
	{ "PolarBear", "PolarBear", 150, "Tuyết rơi" },
	{ "Turtle", "Turtle", 225, "Mưa biển" },
	{ "LavaDragon", "LavaDragon", 450, "Tàn tro" },
	{ "Raptor", "Raptor", 700, "Sương mù" },
}
local function forecast(i)
	local region = regions[i]
	local wet = math.floor(os.time() / 120) % 2 == 1
	return Zoo.AnimalById[region[wet and 2 or 1]], wet and region[4] or "Trời quang", wet
end
local function ability(a)
	if not a or a.gen < 1 then
		return
	end
	if a.look.wings then
		return "Bay"
	end
	for _, id in { a.look.body, a.look.head } do
		if id == "Penguin" or id == "Hippo" or id == "Turtle" then
			return "Bơi"
		end
	end
end
function Safari.finish(z)
	local trip = z.trip
	if not trip then
		return
	end
	z.trip = nil
	z.model:SetAttribute("TripHost",nil)
	if trip.partner and trip.partner.trip and trip.partner.trip.folder == trip.folder then
		Safari.finish(trip.partner)
	end
	trip.folder:Destroy()
	local root, hum = F.root(z.player)
	if root then
		hum.WalkSpeed = Zoo.PLAYER_SPEED
		root.Parent:PivotTo(z.cf * C(44, 4, 68))
	end
end
local function scenery(folder, cf, i, wet)
	local tint = Construction.ground[i + 1]
	F.block(folder, "Island", V(150, 8, 222), cf * C(0, -4, 0), tint, Enum.Material.SmoothPlastic, true)
	local rng = Random.new(901 + i)
	for j = 1, 38 do
		local x = (j % 2 == 0 and 1 or -1) * rng:NextNumber(43, 72)
		local base = cf * C(x, 0, rng:NextNumber(-108, 108))
		local h = rng:NextNumber(5, 18)
		if i == 1 or i == 6 or i == 4 then
			F.block(folder, "Trunk", V(2, h, 2), base * C(0, h / 2, 0), rgb(128, 80, 55), Enum.Material.Wood)
			for k = -1, 1 do
				F.block(
					folder,
					"Leaves",
					V(10, 5, 9),
					base * C(k * 3, h + 2 - math.abs(k) * 2, 0) * CFrame.Angles(0, j, 0.3 * k),
					Color3.fromHSV(0.29 + j % 5 * 0.012, 0.64, 0.52 + j % 3 * 0.1),
					Enum.Material.Grass
				)
			end
		else
			F.block(
				folder,
				"Spire",
				V(8, h, 9),
				base * C(0, h * 0.38, 0) * CFrame.Angles(0.18, j, 0.23),
				tint:Lerp(F.cream, rng:NextNumber(0.08, 0.38))
			)
		end
	end
	if wet then
		local cloud = F.block(folder, "Cloud", V(130, 1, 195), cf * C(0, 33, 0), tint)
		cloud.Transparency = 1
		local rain = Instance.new("ParticleEmitter")
		rain.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		rain.Color = ColorSequence.new(i == 5 and F.gold or tint:Lerp(Color3.new(1, 1, 1), 0.75))
		rain.EmissionDirection = Enum.NormalId.Bottom
		rain.Speed = NumberRange.new(12, 18)
		rain.Lifetime = NumberRange.new(2, 3)
		rain.Size = NumberSequence.new(0.55)
		rain.Rate = 180
		rain.Parent = cloud
	end
end
local function start(z, root, i, give, partner)
	if z.trip or z.player:GetAttribute("Carrying") or z.signed then
		F.tell(z, "Trả đồ hoặc hủy đăng ký cúp trước")
		return
	end
	local kind, weather, wet = forecast(i)
	if not F.pay(z, regions[i][3]) then
		return
	end
	Expansion.stopCart(z)
	local folder = F.folder(z.model, "Expedition")
	local cf = C(800 + z.index * 260, 90, 0)
	local trip = { folder = folder, partner = partner }
	if partner then
		Expansion.stopCart(partner)
		partner.model:SetAttribute("TripHost",z.model.Name)
		partner.trip = { folder = folder, partner = z }
		F.root(partner.player).Parent:PivotTo(cf * C(5, 4, 94))
	end
	z.trip = trip
	scenery(folder, cf, i, wet)
	local function tell(msg)
		F.tell(z, msg)
		if partner then
			F.tell(partner, msg)
		end
	end
	local camp = F.board(
		folder,
		"Camp",
		cf * C(-8, 5, 86),
		14,
		7,
		L.habitats[i + 1] .. " • " .. weather .. "\nTheo 3 dấu chân sáng\nVề nhà để rời đảo"
	)
	F.prompt(z, camp, "Trại", "Quay về", function()
		Safari.finish(z)
	end)
	F.block(
		folder,
		"River",
		V(150, 0.3, 26),
		cf * C(0, 0.04, 10),
		i == 5 and rgb(245, 91, 44) or rgb(54, 143, 203),
		Enum.Material.Glass
	)
	local side = i % 2 == 0 and 1 or -1
	local bridgeX = side * 34
	for j = -5, 5 do
		F.block(
			folder,
			"Timber",
			V(12, 0.7, 2.55),
			cf * C(bridgeX, 0.4, 10 + j * 2.55),
			rgb(168, 112, 67),
			Enum.Material.Wood,
			true
		)
	end
	local points = { V(side * 14, 0, 60), V(-side * 21, 0, 31), V(side * 22, 0, -29) }
	local step = 1
	local markers = {}
	local function advance()
		if markers[step] then
			markers[step]:Destroy()
			z.materials=math.min(9999,z.materials+1)
			z.model:SetAttribute("Materials",z.materials)
		end
		step += 1
		if markers[step] then
			markers[step].Color = F.gold
		end
		tell(
			step == 4 and "Đủ dấu • đặt mồi ở giỏ vàng"
				or "Dấu chân " .. (step - 1) .. "/3 • +1 vật liệu"
		)
	end
	for j, pos in points do
		local at = cf * C(pos)
		local mark = F.block(folder, "Print" .. j, V(4, 0.4, 4), at, j == 1 and F.gold or F.cream, Enum.Material.Neon)
		mark.Shape = Enum.PartType.Ball
		markers[j] = mark
		for n = -1, 1 do
			F.block(mark, "Toe", V(1, 0.5, 1), at * C(1.5 * n, 0, -2.6 + math.abs(n) * 0.5), F.ink).Shape =
				Enum.PartType.Ball
		end
		local prev = points[j - 1] or V(0, 0, 92)
		for k = 1, 6 do
			local spot = prev:Lerp(pos, k / 7)
			if math.abs(spot.Z - 10) > 14 then
				F.block(folder, "Trail", V(0.8, 0.22, 1.4), cf * C(spot) * C(k % 2, 0, 0), F.cream)
			end
		end
	end
	local pet
	for _, a in z.animals do
		if ability(a) then
			pet = a
			break
		end
	end
	if pet then
		local shortcut =
			F.block(folder, "Shortcut", V(6, 0.6, 6), cf * C(-side * 21, 0.32, 24), F.mint, Enum.Material.Neon)
		local companion = Animal.build(pet.look, pet.color, 0.8, pet.mutant, false, pet.gen, pet.mutation)
		companion:PivotTo(shortcut.CFrame * C(4, 1, 0))
		companion.Parent = folder
		F.prompt(z, shortcut, pet.name, ability(pet) .. " qua sông", function(_, r)
			if step == 3 then
				r.Parent:PivotTo(cf * C(side * 16, 4, -21))
			end
		end)
	end
	local bait = F.block(folder, "Bait", V(4, 1.4, 3), cf * C(0, 0.7, -55), F.gold, Enum.Material.Wood)
	local a = Zoo.newAnimal(kind)
	local wild = Animal.build(a.look, a.color, 1, false, false)
	local den = cf * C(0, 0, -82)
	wild:PivotTo(den)
	wild.Name="WildAnimal"
	wild.Parent = folder
	F.board(
		folder,
		"Guide",
		cf * C(11, 5, -57),
		14,
		7,
		kind.label .. "\nĐặt mồi • đi chậm\nDừng cạnh thú 2 giây"
	)
	local lure = F.prompt(z, bait, "Mồi • " .. kind.label, "Đặt mồi", function(p)
		if step ~= 4 then
			tell("Cần đủ 3 dấu chân")
			return
		end
		step = 5
		folder:SetAttribute("BaitSet",true)
		p.Enabled = false
		root.Parent:FindFirstChildOfClass("Humanoid").WalkSpeed = 7
		if partner then
			local _, h = F.root(partner.player)
			if h then
				h.WalkSpeed = 7
			end
		end
		tell(
			partner and "Cả hai đến cạnh thú • đứng yên 2 giây"
				or "Đi chậm đến cạnh thú rồi đứng yên 2 giây"
		)
	end)
	local hold = 0
	root.Parent:PivotTo(cf * C(0, 4, 94))
	tell(kind.label .. " • theo dấu vàng, qua cầu gỗ")
	task.spawn(function()
		while z.trip == trip and folder.Parent do
			local r, hum = F.root(z.player)
			if r ~= root or F.zoos[z.player] ~= z then
				Safari.finish(z)
				break
			end
			local other = partner and F.root(partner.player)
			if partner and (not other or F.zoos[partner.player] ~= partner) then
				Safari.finish(z)
				break
			end
			local pos = cf:PointToObjectSpace(r.Position)
			local guest = other and cf:PointToObjectSpace(other.Position)
			if guest and (guest.Y < -3 or math.abs(guest.X) > 74 or math.abs(guest.Z) > 110) then
				other.Parent:PivotTo(cf * C(5, 4, 94))
			elseif guest and math.abs(guest.Z - 10) < 12 and math.abs(guest.X - bridgeX) > 6 then
				other.Parent:PivotTo(cf * C(bridgeX, 4, guest.Z > 10 and 26 or -6))
			end
			if pos.Y < -3 or math.abs(pos.X) > 74 or math.abs(pos.Z) > 110 then
				r.Parent:PivotTo(cf * C(0, 4, 94))
			elseif math.abs(pos.Z - 10) < 12 and math.abs(pos.X - bridgeX) > 6 then
				r.Parent:PivotTo(cf * C(bridgeX, 4, pos.Z > 10 and 26 or -6))
				tell("Đi trên cầu gỗ hoặc nhờ thú lai")
			elseif
				step <= 3 and ((points[step] - pos).Magnitude < 6 or guest and (points[step] - guest).Magnitude < 6)
			then
				advance()
			elseif step == 5 then
				local distance = (pos - V(0, 0, -82)).Magnitude
				local speed = (r.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude
				if distance < 18 and speed > 10 then
					hold = 0
					step = 4
					folder:SetAttribute("BaitSet",false)
					lure.Enabled = true
					hum.WalkSpeed = Zoo.PLAYER_SPEED
					r.Parent:PivotTo(cf * C(0, 4, -50))
					tell("Thú giật mình • đặt lại mồi")
				elseif distance < 8 and speed < 1 and (not guest or (guest - V(0, 0, -82)).Magnitude < 10) then
					hold += 1
					if hold == 1 then
						tell("Đứng yên để thú làm quen…")
					end
					if hold >= 20 then
						local added, _, inPen = give(z, a)
						if added then
							F.fxTo(z.player,"GuideDone","Safari")
							if partner then
								give(partner, Zoo.newAnimal(kind))
								F.fxTo(z.player,"GuideDone","Trip")
								F.fxTo(partner.player,"GuideDone","Trip")
								F.fxTo(partner.player,"GuideDone","Safari")
							end
							Safari.finish(z)
							tell("Đã thuần " .. kind.label .. (inPen and " • vào chuồng" or " • vào kho"))
							break
						end
						tell("Chuồng và kho đầy")
						hold = 0
					end
				else
					hold = 0
				end
			end
			task.wait(0.1)
		end
	end)
end
function Safari.pair(host, guest, give)
	start(host, F.root(host.player), 1, give, guest)
end
function Safari.attach(z, give)
	local board, label = F.board(z.model, "Safari", z.cf * C(44, 5, 63), 18, 8, "")
	local i = 1
	local function paint()
		local a, weather = forecast(i)
		label.Text = "THÁM HIỂM • "
			.. L.habitats[i + 1]
			.. "\n"
			.. a.label
			.. " • "
			.. weather
			.. "\nR đổi vùng • E đi $"
			.. regions[i][3]
			.. "\nVật liệu "
			.. z.materials
	end
	paint()
	F.prompt(z, board, "Thám hiểm", "Đổi vùng", function()
		i = i % #regions + 1
		paint()
	end, Enum.KeyCode.R)
	local pad = F.block(z.model, "Depart", V(6, 0.4, 5), z.cf * C(44, 0.24, 68), F.mint)
	F.prompt(z, pad, "Thám hiểm", "Khởi hành", function(_, root)
		if #z.storage >= Zoo.MAX_STORAGE and not L.free(z.animals, z.pens) then
			F.tell(z, "Chuồng và kho đầy")
			return
		end
		start(z, root, i, give)
	end)
	task.spawn(function()
		while board.Parent do
			paint()
			task.wait(2)
		end
	end)
end
return Safari
