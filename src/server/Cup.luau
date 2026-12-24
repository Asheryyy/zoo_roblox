local P = require(game.ReplicatedStorage.Shared.Progress)
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local Animal = require(game.ReplicatedStorage.Shared.AnimalModel)
local Expansion = require(script.Parent.Expansion)
local F = require(script.Parent.Field)
local Cup = {}
local V, C = Vector3.new, CFrame.new
local startZ, height = 172, 360
local length = 344
local laneWidth = 20
local tracks = {
	{ { 44, 100, 160, 220, 280, 344 }, { -5, 4, 0, -4, 5, 0 }, { [2] = true, [5] = true } },
	{ { 52, 110, 172, 228, 290, 344 }, { 5, -5, 0, 5, -4, 0 }, { [1] = true, [4] = true } },
	{ { 48, 92, 150, 209, 274, 344 }, { -4, 5, 0, 5, -5, 0 }, { [1] = true, [2] = true, [5] = true } },
}
local previous = 0
local function xOf(lane)
	return (lane - 3.5) * laneWidth
end
local function at(lane, d, y, dx)
	return C(xOf(lane) + (dx or 0), height + y, startZ - d)
end
local function podium(z)
	if z.progress.wins == 0 or z.model:FindFirstChild("Cup") then
		return
	end
	local f = F.folder(z.model, "Cup")
	local cf = z.cf * C(29, 0, 58)
	F.block(f, "Base", V(4, 2, 4), cf * C(0, 1, 0), F.ink)
	F.block(f, "Stem", V(1, 2, 1), cf * C(0, 3, 0), F.gold)
	F.block(f, "Trophy", V(4, 3, 4), cf * C(0, 5, 0), F.gold, Enum.Material.Metal)
	for _, s in { -1, 1 } do
		F.block(f, "Handle", V(1, 2, 1), cf * C(s * 2, 5, 0), F.gold)
	end
end
local function selected(z)
	local a = z.animals[z.entry or ""]
	if not a then
		for slot = 1, z.pens do
			local found, uid = F.at(z, slot)
			if found then
				z.entry = uid
				return found
			end
		end
	end
	return a
end
function Cup.attach(z)
	podium(z)
	local sign, label = F.board(z.model, "CupBoard", z.cf * C(11, 5, 55), 14, 7, "")
	z.cupLabel = label
	local pad = F.block(z.model, "Register", V(5, 0.5, 5), z.cf * C(11, 0.3, 60), F.gold)
	F.prompt(z, pad, "Cúp thú • miễn phí", "Đăng ký / Hủy", function()
		if not selected(z) then
			F.tell(z, "Cần một thú trong chuồng")
			return
		end
		z.signed = not z.signed
		z.player:SetAttribute("CupSigned",z.signed)
		F.tell(z, z.signed and "Đã đăng ký • " .. selected(z).name or "Đã hủy đăng ký")
	end)
	F.prompt(z, sign, "Chọn thú", "Đổi thí sinh", function()
		local a = selected(z)
		if not a then
			F.tell(z, "Mua thú trước nhé")
			return
		end
		local ids = {}
		for uid in z.animals do
			table.insert(ids, uid)
		end
		table.sort(ids)
		z.entry = ids[(table.find(ids, z.entry) or 0) % #ids + 1]
		F.tell(z, "Chọn " .. z.animals[z.entry].name)
	end, Enum.KeyCode.R)
end

local function build(checkpoints, offsets, jumps)
	local arena = F.folder(workspace, "SafariCup")
	for lane = 1, 6 do
		local floor = F.block(
			arena,
			"Lane",
			V(20, 1, length + 40),
			at(lane, length / 2, -0.5),
			lane % 2 == 0 and Color3.fromRGB(47, 137, 123) or Color3.fromRGB(43, 118, 120),
			Enum.Material.SmoothPlastic,
			true
		)
		for _, s in { -1, 1 } do
			F.block(floor, "Rail", V(0.4, 3, length + 40), at(lane, length / 2, 1.5, s * 9.9), F.cream, nil, true)
		end
		for i, d in checkpoints do
			local x = offsets[i]
			local tint = i == 6 and F.gold or F.mint
			local width = i == 6 and 18 or 8
			for _, side in { -1, 1 } do
				F.block(
					floor,
					"Flag",
					V(0.6, 13, 0.6),
					at(lane, d, 6.5, x + side * width / 2),
					tint,
					Enum.Material.Neon
				)
			end
			F.block(floor, "Stripe", V(width, 0.15, 3), at(lane, d, 0.1, x), tint)
			if jumps[i] then
				F.block(floor, "Jump", V(8, 0.1, 2), at(lane, d - 9, 0.12, x), F.gold, Enum.Material.Neon)
				F.block(floor, "Hurdle", V(19, 4, 1), at(lane, d, 2), Color3.fromRGB(243, 119, 70), nil, true)
			end
			if i == 3 then
				F.board(floor, "Show", at(lane, d + 7, 10), 16, 4, "ĐỨNG TRÊN VẠCH\nGiữ E để trình diễn")
			elseif i == 6 then
				F.board(floor, "Finish", at(lane, d + 3, 11), 16, 4, "ĐÍCH")
			end
		end
	end
	return arena
end
local function restore(z, r)
	if not z.racing then
		return
	end
	z.racing = nil
	z.player:SetAttribute("CupTarget",nil)
	z.player:SetAttribute("CupStep",nil)
	z.player:SetAttribute("CupMove", nil)
	z.player:SetAttribute("CupPet", nil)
	if r.visual then
		r.visual:Destroy()
	end
	if r.root.Parent and z.player.Character == r.root.Parent then
		r.hum.WalkSpeed = Zoo.PLAYER_SPEED
		r.root.Parent:PivotTo(z.cf * C(0, 4, 64))
	end
end
function Cup.play(zoos)
	local racers = {}
	for _, z in zoos do
		local root, hum = F.root(z.player)
		if z.signed and not z.pending and not z.riding and not z.onIsland and not z.trip and root and selected(z) and not z.player:GetAttribute("Carrying") then
			table.insert(
				racers,
				{ z = z, root = root, hum = hum, pet = selected(z), lane = z.index, gate = 1, best = 0 }
			)
		elseif z.signed then
			F.tell(z, "Không thể thi khi cầm đồ hoặc thiếu thú")
		end
		z.signed = false
		z.player:SetAttribute("CupSigned",nil)
	end
	if #racers == 0 then
		return
	end
	previous = (previous + math.random(1, #tracks - 1) - 1) % #tracks + 1
	local checkpoints, offsets, jumps = table.unpack(tracks[previous])
	local arena = build(checkpoints, offsets, jumps)
	local ok, err = pcall(function()
		local bots = {}
		for lane = 5, 6 do
			local a = Zoo.newAnimal(lane == 5 and Zoo.AnimalById.Zebra or Zoo.AnimalById.Lion)
			local m = Animal.build(a.look, a.color, 1, false, false)
			m.Parent = arena
			table.insert(bots, { model = m, lane = lane, speed = lane == 5 and 19 or 16 })
		end
		local start = workspace:GetServerTimeNow() + 4
		for _, r in racers do
			local z, a = r.z, r.pet
			z.racing = true
			Expansion.stopCart(z)
			r.hum.WalkSpeed = 0
			r.root.Parent:PivotTo(at(r.lane, 0, 4))
			local pet = Animal.build(
				a.look,
				a.color,
				math.min(1, Animal.scaleFor(a)),
				a.mutant,
				a.rarity ~= nil,
				a.gen,
				a.mutation
			)
			pet.Name = "Racer_" .. z.userId
			pet:PivotTo(at(r.lane, 0, 0) * CFrame.Angles(0, math.pi, 0))
			pet.Parent = arena
			r.visual = pet
			z.player:SetAttribute("CupPet", pet.Name)
			F.fxTo(z.player, "CupStart", start)
			F.tell(z, "4 giây • Lách cổng, nhảy ở sọc vàng, giữ E trên sân khấu")
			local stage =
				F.block(arena, "Stage", V(9, 0.1, 9), at(r.lane, checkpoints[3], 0.21), F.gold, Enum.Material.Neon)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ObjectText = a.name
			prompt.ActionText = "Biểu diễn"
			prompt.HoldDuration = 0.6
			prompt.RequiresLineOfSight = false
			prompt:SetAttribute("Owner", z.userId)
			prompt.Parent = stage
			prompt.Triggered:Connect(function(p)
				if p ~= z.player or r.gate ~= 3 or r.out or (stage.Position - r.root.Position).Magnitude > 9 then
					return
				end
				r.gate = 4
				r.best = checkpoints[3] + 6
				prompt.Enabled = false
				p:SetAttribute("CupMove", workspace:GetServerTimeNow())
				F.fxTo(p, "Puff", stage.Position)
			end)
		end
		while true do
			local elapsed = workspace:GetServerTimeNow() - start
			local running = false
			for _, bot in bots do
				local d = math.clamp(elapsed * bot.speed, 0, length)
				local y = math.abs(math.sin(elapsed * 10)) * 0.38
				local dx = 0
				for j, nextD in checkpoints do
					local prev = checkpoints[j - 1] or 0
					if d >= prev and d <= nextD then
						local startX = offsets[j - 1] or 0
						dx = startX + (offsets[j] - startX) * (d - prev) / (nextD - prev)
					end
				end
				for index in jumps do
					local jump = checkpoints[index]
					y += math.max(0, 1 - ((d - jump) / 11) ^ 2) * 5
				end
				local angle = math.pi + math.clamp((d - checkpoints[3] + 10) / 20, 0, 1) * math.pi * 2
				bot.model:PivotTo(at(bot.lane, d, y, dx) * CFrame.Angles(0, angle, 0))
			end
			for _, r in racers do
				if r.out or r.time then
					continue
				end
				local z = r.z
				if zoos[z.player] ~= z or F.root(z.player) ~= r.root or elapsed > 55 then
					r.out = true
					restore(z, r)
					if z.player.Parent then
						F.tell(z, "Hết lượt • thử lại giải sau")
					end
					continue
				end
				running = true
				if elapsed < 0 then
					continue
				end
				if not r.started then
					r.started = true
					r.hum.WalkSpeed = 24
					F.fxTo(z.player, "Text", r.root.Position + V(0, 5, 0), "XUẤT PHÁT!")
				end
				local pos = r.root.Position
				local d = startZ - pos.Z
				local i = r.gate
				local nextD = checkpoints[i]
				if r.guided ~= i then
					r.guided = i
					z.player:SetAttribute("CupTarget",at(r.lane,nextD,1,offsets[i]).Position)
					z.player:SetAttribute("CupStep",i==3 and "Giữ E trên sân khấu" or jumps[i] and "Nhảy ở sọc vàng" or "Chạy giữa hai cột")
				end
				if
					d <= nextD - 17
					and d <= elapsed * 27
					and math.abs(pos.X - xOf(r.lane)) < 10
					and math.abs(pos.Y - height) < 18
				then
					r.best = math.max(r.best, d)
				end
				local x = pos.X - xOf(r.lane)
				if
					math.abs(x) > 10
					or pos.Y < height - 3
					or pos.Y > height + 22
					or d > nextD + 10
					or d > elapsed * 29 + 10
				then
					r.root.Parent:PivotTo(at(r.lane, math.clamp(r.best, 0, nextD - 17), 4, offsets[i]))
					F.tell(z, i == 3 and "Giữ E trên vạch vàng" or "Đi qua hai cột sáng")
				elseif
					i ~= 3
					and math.abs(d - nextD) <= 4
					and math.abs(x - offsets[i]) <= (i == 6 and 10 or 4)
					and (not jumps[i] or pos.Y > height + 5)
				then
					r.gate += 1
					r.best = nextD + 3
					if i == 6 then
						r.time = elapsed
						z.player:SetAttribute("CupTarget",nil)
						F.fxTo(z.player,"GuideDone","Cup")
						r.hum.WalkSpeed = 0
						F.tell(z, string.format("Về đích %.1f giây", elapsed))
					end
				end
			end
			if not running then
				break
			end
			task.wait(0.05)
		end
		for _, r in racers do
			local z = r.z
			if not r.time or zoos[z.player] ~= z then
				continue
			end
			local rank = 1
			for _, b in bots do
				if length / b.speed < r.time then
					rank += 1
				end
			end
			for _, other in racers do
				if other.time and other.time < r.time then
					rank += 1
				end
			end
			local reward = rank == 1 and 550 or rank <= 3 and 320 or 180
			z.cash.Value += reward
			if rank <= 3 then
				z.progress.medals += 1
			end
			if rank == 1 then
				z.progress.wins += 1
				podium(z)
			end
			F.credit(z, "race")
			restore(z, r)
			F.tell(z, string.format("Hạng %d • %.1fs • +$%d", rank, r.time, reward))
		end
	end)
	for _, r in racers do
		restore(r.z, r)
	end
	arena:Destroy()
	if not ok then
		warn("[Cup]", err)
	end
end
function Cup.start(zoos)
	task.spawn(function()
		local nextAt = os.clock() + 90
		while true do
			local remaining = math.ceil(nextAt - os.clock())
			if remaining <= 0 then
				nextAt = os.clock() + P.period
				task.spawn(Cup.play, zoos)
			else
				for _, z in zoos do
					local a = selected(z)
					z.cupLabel.Text = string.format(
						"CÚP THÚ • %d:%02d\n%s • %s\nR đổi thú • E đăng ký\nChạy qua cổng, nhảy rào, diễn trò",
						math.floor(remaining / 60),
						remaining % 60,
						a and a.name or "Chưa có thú",
						z.signed and "Đã đăng ký" or "Miễn phí"
					)
					if remaining == 10 and z.signed and z.warned ~= nextAt then
						z.warned = nextAt
						F.tell(z, "10 giây nữa thi • trả đồ đang cầm")
					end
				end
			end
			task.wait(0.5)
		end
	end)
end
return Cup
