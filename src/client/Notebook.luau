local Http = game:GetService("HttpService")
local Shared = game.ReplicatedStorage.Shared
local G = require(Shared.Genes)
local Zoo = require(Shared.Zoo)
local P = require(Shared.Progress)
local Skin = require(script.Parent.ZooSkin)
local Book = {}
local page, partner, mine, theirs
local function read(m, key)
	local value = m:GetAttribute(key)
	return value and Http:JSONDecode(value)
end
local function tag(player)
	local function attach(char)
		local head = char:WaitForChild("Head", 10)
		if not head or player.Character ~= char then
			return
		end
		local b = Instance.new("BillboardGui", head)
		b.Name = "ZooTitle"
		b.StudsOffset = Vector3.new(0, 3, 0)
		b.Size = UDim2.fromOffset(180, 24)
		b.MaxDistance = 50
		local label = Instance.new("TextLabel", b)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Size = UDim2.fromScale(1, 1)
		label.TextColor3 = Skin.gold
		label.Font = Enum.Font.GothamBold
		label.TextStrokeTransparency = 0.15
		local function paint()
			label.Text = player:GetAttribute("ZooTitle") or ""
		end
		paint()
		local c = player:GetAttributeChangedSignal("ZooTitle"):Connect(paint)
		b.Destroying:Once(function()
			c:Disconnect()
		end)
	end
	player.CharacterAdded:Connect(attach)
	if player.Character then
		task.spawn(attach, player.Character)
	end
end
game.Players.PlayerAdded:Connect(tag)
for _, p in game.Players:GetPlayers() do
	tag(p)
end
function Book.mount(z, header, button, call, displayPet, refresh)
	local function redraw()
		refresh(true)
	end
	local function career()
		return read(z, "Career") or {}
	end
	local function claim(text, key, arg, color)
		button(text, color or Skin.mint, function()
			call("Career", key, arg)
		end)
	end
	function Book.bred(name)
		return (career().bred or {})[name]
	end
	function Book.species(name)
		return (career().aliases or {})[name] or name
	end
	function Book.perk(id)
		return (career().perks or {})[id]
	end
	function Book.pet(m)
		local g = read(m, "DNA")
		if not g then
			return
		end
		header(
			"DNA #"
				.. g.id:sub(1, 6)
				.. " • "
				.. G.moods[g.mood]
				.. " • "
				.. g.weight
				.. " kg • "
				.. g.height
				.. "%"
		)
		local codes = {}
		for i, key in G.traits do
			local pair = g[key]
			table.insert(
				codes,
				({ "Lông", "Mắt", "Sừng", "Cánh", "Đuôi" })[i] .. " " .. pair[1] .. "/" .. pair[2]
			)
		end
		header(table.concat(codes, "  •  ") .. "\nAlen số lớn hơn là gen trội")
		if g.secret then
			header("✦ " .. G.recipes[g.secret][3])
		end
		claim("DNA cấp " .. g.rank .. " • Nâng +8 sức hút ($200)", "Boost", m.Name, Skin.gold)
		local levels = { {}, {}, {} }
		for _, ancestor in g.tree do
			table.insert(levels[ancestor[3]], ancestor[1] .. " #" .. ancestor[2]:sub(1, 4))
		end
		for i, row in levels do
			if #row > 0 then
				header(({ "Bố mẹ", "Ông bà", "Cụ" })[i] .. " • " .. table.concat(row, " · "))
			end
		end
	end
	function Book.open(panel, openIndex)
		local c = career()
		if not page then
			button("📘 Animal Index", Skin.gold, openIndex).Name = "OpenIndex"
		end
		if not c.records then
			return false
		end
		local function link(name, symbol)
			button(name, Skin.mint, function()
				page = name
				redraw()
			end, symbol)
		end
		local lab, jobs, rank =
			"Phòng DNA & cá thể hiếm", "Thành tựu & phần thưởng", "Xếp hạng sức hút"
		local museum = "Bảo tàng thú • 3D"
		local pins = "Chọn thú hiển thị"
		if not page then
			link(pins, "📌")
			link(museum, "Mine")
			link(jobs, "🎁")
			link(lab, "🧬")
			link(rank, "🏆")
			return false
		end
		button("← Sổ thú", Skin.cream, function()
			page = nil
			redraw()
		end)
		if page == pins then
			local pets = z.Animals:GetChildren()
			local pinned = 0
			for _,pet in pets do
				if pet:GetAttribute("Pinned") then pinned += 1 end
			end
			table.sort(pets,function(a,b)
				return (a:GetAttribute("DisplayRank") or 99) < (b:GetAttribute("DisplayRank") or 99)
			end)
			header("📌 "..pinned.."/"..Zoo.DISPLAY_LIMIT.."   •   Tự điền thú lớn nhất")
			Skin.grid(panel,pets,10,function(pet)
				local fixed = pet:GetAttribute("Pinned")
				local name = pet:GetAttribute("Nickname") or pet:GetAttribute("AnimalName") or "?"
				local art = Zoo.AnimalById[pet:GetAttribute("HeadId")] or {}
				local detail = "#" .. pet.Name .. "   ⭐ " .. (pet:GetAttribute("Appeal") or 0)
				local state = fixed and "📌 Bỏ ghim" or pet:GetAttribute("Shown") and "👁 Ghim" or "＋ Ghim"
				return art,name,detail,state,function() call("Pin",pet.Name) end,fixed,pet.Name
			end)
		elseif page == museum then
			require(script.Parent.Lessons).finish("Museum")
			header("6 cá thể nổi bật nhất • chạm mô hình để xoay")
			header("Hiếm từ F2 • Siêu hiếm từ F4 hoặc công thức bí mật")
			if #c.records == 0 then
				header("Nuôi thú đầu tiên để mở bộ sưu tập.")
			end
			for i, r in c.records do
				local recipe = G.recipes[r.secret]
				header(i .. ". " .. Book.species(r.name) .. " • F" .. r.gen .. " • " .. r.score .. " điểm")
				if recipe then
					header(recipe[3])
				end
				if r.exhibit then
					displayPet(r.exhibit, false)
				end
			end
		elseif page == lab then
			require(script.Parent.Lessons).finish("Records")
			header("Phòng DNA • Cấp " .. c.lab .. "/3 • +" .. (c.lab * 4) .. " sức hút mỗi con lai")
			if c.lab < 3 then
				claim("Nghiên cứu cấp " .. (c.lab + 1) .. " • $" .. 500 * (c.lab + 1), "Lab", nil, Skin.gold)
			end
			header("Chọn một con trong Thú để xem gen, gia phả và nâng DNA.")
			header("Công thức bí mật • +25 sức hút")
			for i, r in G.recipes do
				header(
					c.recipes[tostring(i)] and (r[1] .. " + " .. r[2] .. " → " .. r[3])
						or ("? • " .. r[1] .. " + ???")
				)
			end
			header("Cá thể hiếm nhất từng nuôi")
			for i, v in c.records do
				header(
					i
						.. ". "
						.. v.name
						.. " #"
						.. v.id:sub(1, 6)
						.. " • F"
						.. v.gen
						.. " • "
						.. v.score
						.. " điểm "
						.. (v.mutation or "")
				)
			end
		elseif page == rank then
			require(script.Parent.Lessons).finish("Rank")
			local board = read(workspace, "ZooLeaders")
			header(
				board and board.global and "Top 10 toàn cầu" or "Trong server • chưa có dữ liệu toàn cầu"
			)
			for i, v in board and board.rows or {} do
				header(i .. ". @" .. v.name .. "   ⭐ " .. v.score)
			end
		else
			local function group(key, title, hint, tint)
				return Skin.rewardCard(panel, key, title, hint, tint, function(id)
					call("Career", key, id)
				end)
			end
			local checked = c.last == P.day(os.time())
			local daily = group("Daily", nil, nil, Color3.fromRGB(255, 235, 161))
			daily(nil, checked and "Đã điểm danh • chuỗi " .. c.streak .. " ngày" or "Điểm danh • nhận vàng", true, checked)

			local weekly = group("Weekly", "Nhiệm vụ tuần", "+750 vàng / mốc", Color3.fromRGB(179, 241, 218))
			for _, v in {
				{ "breed", "Lai thú", 5 },
				{ "visits", "Đón khách", 300 },
				{ "events", "Hoàn thành sự kiện", 4 },
			} do
				local n = c.counts[v[1]] or 0
				weekly(v[1], v[2], n >= v[3], c.claimed[v[1]], n, v[3])
			end

			local lives = z:GetAttribute("Rebirths") or 0
			local medals = group("Milestone", "Danh hiệu", "+200 vàng / mốc", Color3.fromRGB(255, 222, 168))
			for _, v in {
				{ "keeper", "Người giữ thú • 1 loài", c.kinds >= 1 },
				{ "breeder", "Nhà lai tạo • Lai thành công", c.breeder },
				{ "collector", "Nhà sưu tầm • 10 loài", c.kinds >= 10 },
				{ "legend", "Huyền thoại • Tái sinh", lives > 0 },
			} do
				medals(v[1], v[2], v[3], c.medals[v[1]])
			end

			local awards = group("Collection", "Bộ sưu tập", c.base .. "/" .. #Zoo.Animals .. " loài gốc", Color3.fromRGB(193, 227, 255))
			for _, v in { { "first", 5 }, { "half", 12 }, { "all", #Zoo.Animals } } do
				awards(v[1], v[2] .. " loài • +" .. (v[2] * 100) .. " vàng", c.base >= v[2], c.awards[v[1]], c.base, v[2])
			end

			local used = 0
			for _ in c.perks do used += 1 end
			local perks = group("Perk", "Tái sinh và đặc quyền", "Đã chọn " .. used .. "/" .. math.min(lives, 3), Color3.fromRGB(226, 213, 255))
			for _, v in {
				{ "ticket", "Tăng 15% tiền vé" },
				{ "breed", "Lai riêng chỉ $100" },
				{ "feed", "Miễn phí cho ăn" },
			} do
				perks(v[1], v[2], used < lives, c.perks[v[1]])
			end
		end
		return true
	end
	function Book.social()
		local offer = read(z, "Offer")
		if offer then
			header(offer.title)
			if offer.mode == "Trip" then
				header("Rừng miễn phí • chủ nhóm đặt mồi, cả hai cùng đến bên thú")
			else
				header(offer.first)
				if offer.mode ~= "Gift" then
					header(offer.second)
				end
				if offer.mode == "Pair" then
					header("Cả ngày • $150 mỗi người • mỗi người 1 con lai")
				end
			end
			if offer.mine then
				button(
					offer.final and "Xác nhận cuối • Thực hiện" or "Đồng ý với đề nghị",
					Skin.gold,
					function()
						call("Reply", offer.id, true)
					end
				)
			else
				header("Đang chờ phản hồi • tối đa 60 giây")
			end
			button("Hủy đề nghị", Skin.coral, function()
				call("Reply", offer.id, false)
			end)
			return true
		end
		if not partner or not partner.Parent then
			return false
		end
		local user = tonumber(partner.Name:sub(5))
		button("← Thăm", Skin.cream, function()
			partner = nil
			redraw()
		end)
		header(partner:GetAttribute("Owner") or partner.Name)
		button(
			"Bình chọn vườn đẹp • " .. (partner:GetAttribute("Votes") or 0) .. " phiếu",
			Skin.gold,
			function()
				call("Vote", user)
			end
		)
		local function offerButton(text, mode)
			button(text, Skin.mint, function()
				call("Offer", user, mode, mine, theirs)
			end)
		end
		offerButton("Mời thám hiểm rừng cùng nhau", "Trip")
		local function choose(model, own)
			header(own and "1 • Thú của bạn" or "2 • Thú của người kia")
			for _, m in model.Animals:GetChildren() do
				local g = read(m, "DNA")
				if g then
					local selected = (own and mine == m.Name) or (not own and theirs == m.Name)
					button(
						(selected and "✓ " or "")
							.. (m:GetAttribute("AnimalName") or "?")
							.. " #"
							.. g.id:sub(1, 6)
							.. " ⭐"
							.. (m:GetAttribute("Appeal") or 0),
						selected and Skin.gold or Skin.cream,
						function()
							if own then
								mine = m.Name
							else
								theirs = m.Name
							end
							refresh()
						end
					)
				end
			end
		end
		choose(z, true)
		if mine and z.Animals:FindFirstChild(mine) then
			offerButton("Đề nghị tặng thú đã chọn", "Gift")
			choose(partner, false)
			if theirs and partner.Animals:FindFirstChild(theirs) then
				offerButton("Đề nghị đổi 1 lấy 1", "Trade")
				offerButton("Đề nghị lai chung • $150 mỗi người", "Pair")
			end
		end
		return true
	end
	function Book.friend(m)
		button("Trao đổi • Lai • Tặng • Đi nhóm • Bình chọn", Skin.gold, function()
			partner = m
			mine = nil
			theirs = nil
			redraw()
		end)
	end
end
return Book
