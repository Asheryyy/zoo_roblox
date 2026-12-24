local original = require(game.ReplicatedFirst:WaitForChild("Locale"))
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage.Shared
local P = require(shared.Progress)
local Zoo = require(shared.Zoo)
local Skin = require(script.Parent.ZooSkin)
local touch = game.UserInputService.TouchEnabled
local function hold(key)
	return touch and "Giữ nút" or "Giữ " .. (key or "E")
end
local groups = {
	{
		"Trứng & bảo vệ vườn",
		{
			"OpenEgg",
			"Ấp trứng",
			"Trứng → MỞ TRỨNG. Kiểm tra chỗ trong chuồng và kho trước khi ấp.",
			"Eggs",
		},
		{
			"Lock",
			"Bảo vệ vườn",
			"Khóa cổng khi có người lạ. Xem thời gian còn lại trên nút. Cất thú quý vào kho để tránh bị lấy.",
			"Lock",
		},
		{
			"Slap",
			"Chặn người mang đồ",
			"Chạy sát để chạm hoặc bấm Tát [F]. Bẫy [G] tốn vàng, đặt ở đường đối phương chạy qua.",
			"Slap",
		},
		{
			"Steal",
			"Lấy thú trong trò chơi",
			"Thăm → chọn vườn. Giữ nút ở thú rồi tự chạy về nhà. Vườn mới, khóa cổng hoặc có bảo vệ có thể chặn bạn.",
			"Visit",
		},
	},
	{
		"Chăm thú & kiếm vàng",
		{
			"Ride",
			"Cưỡi thú",
			"Tới chuồng thú trưởng thành, mở Thú → chọn một con → Cưỡi thú. Ngựa vằn, sư tử, hổ, voi, voi ma mút, hà mã và tê giác đều cưỡi được. Bấm Xuống thú để kết thúc.",
			"Mine",
		},
		{
			"Mood",
			"Đọc cảm xúc của thú",
			"Thú con lớn dần trong 10 phút. Đĩa ăn báo sắp tới bữa, táo là đang ăn. Nốt nhạc báo đang chơi. Hãy vuốt ve khi thú buồn. Ban đêm thú tự ngủ.",
			"Mine",
		},
		{
			"PlacePet",
			"Mua và đặt thú",
			"Mua → vào chuồng chung. Sổ → Chọn thú hiển thị để ghim thú yêu thích.",
			"Animals",
		},
		{
			"Care",
			"Vuốt ve và cho ăn",
			"Tới chuồng, mở Thú → chọn đúng một con ở đó → Vuốt ve hoặc Cho ăn.",
			"Mine",
		},
		{
			"Favorite",
			"Đặt tên và cho đi theo",
			"Thú → chọn một con → nhập tên rồi Lưu tên. Chọn Yêu thích để đi theo, Về chuồng để dừng.",
			"Mine",
		},
		{
			"Store",
			"Kho và bán thú",
			"Thú → chọn một con → Cất vào kho. Kéo xuống kho để đưa ra chuồng. Bán sẽ mất con đã chọn.",
			"Mine",
		},
		{
			"CleanPoop",
			"Dọn chuồng",
			"Ban ngày thú để lại phân. Bấm vào đống phân để dọn và khôi phục sức hút.",
		},
		{
			"ClaimVip",
			"Tiền vé và khách VIP",
			"Khách tự trả tiền khi xem thú. Bấm vào khách có sao vàng trong vườn mình để nhận thêm thưởng.",
		},
		{
			"Photo",
			"Chụp ảnh",
			"Đến máy ảnh trước chuồng có thú. Chụp các loài khác nhau để làm nhiệm vụ ngày.",
		},
		{
			"Toys",
			"Đồ chơi và thức ăn",
			"Tới chuồng, mở Thú → chọn một con → Đồ chơi. Mua gói một lần, đổi giữa 5 món miễn phí. Thú tự chơi ban ngày. Nút Cho ăn có 5 loại thức ăn.",
		},
		{
			"Upgrade",
			"Nâng cấp chuồng",
			"Xem cấp và giá trên bảng trước chuồng. Nâng cấp để tăng tiền vé.",
		},
	},
	{
		"Khám phá & thi đấu",
		{
			"ParkEvent",
			"Sự kiện trong vườn",
			"Đến bảng 🎉 và chọn Sự kiện trong vườn để bắt đầu.",
		},
		{
			"ServerRally",
			"Sự kiện toàn server",
			"Cùng vuốt ve hoặc cho ăn trong vườn. Đạt mục tiêu nhận trứng, sao, vàng và vật liệu.",
		},
		{
			"Safari",
			"Thám hiểm và thuần thú",
			"R đổi vùng, E khởi hành. Đi qua 3 dấu chân, qua cầu, đặt mồi rồi đi chậm tới thú. Mỗi dấu chân tự cộng 1 vật liệu cho chủ chuyến.",
		},
		{
			"Cup",
			"Cúp đua thú",
			"R chọn thú, E đăng ký. Đợi giải bắt đầu. Chạy qua các cổng, nhảy ở vạch vàng và trình diễn trên sân khấu.",
		},
		{
			"TrainRide",
			"Tàu tham quan",
			"Tới ga tàu để đi một vòng miễn phí. Bấm Về nhà để xuống sớm.",
		},
		{
			"Island",
			"Đảo Dừa",
			"Đến bến tàu, mở đảo bằng vàng. Đảo tự gửi 9 vật liệu về vườn sau mỗi 3 phút khi chơi.",
		},
	},
	{
		"Lai giống & nghiên cứu",
		{
			"Museum",
			"Bảo tàng 3D",
			"Mở Sổ → Bảo tàng thú. Chạm mô hình để xoay và xem sáu cá thể nổi bật nhất từng nuôi.",
			"Book",
		},
		{
			"Species",
			"Đặt tên loài lai",
			"Thú → chọn con lai bạn đã tạo → nhập tên rồi chọn Dùng tên trên cho cả loài. Tên chỉ áp dụng trong vườn bạn.",
			"Mine",
		},
		{
			"Breed",
			"Lai hai con",
			"Mở Thú, chọn thân rồi chọn đầu khác loài. Lần đầu miễn phí cả ban ngày. Hồi lai 75 giây mỗi con. Ban đêm tăng 10 điểm phần trăm đột biến. Xem thời tiết để chọn loại đột biến. Chọn con lai → Trưng bày để khách xem nó trả thêm 50% tiền vé. Dùng vàng mở chuồng, rồi thử đảo cặp lai.",
			"Mine",
		},
		{
			"Train",
			"Dạy trò",
			"Ban đêm, mở Thú → chọn đúng một con → kéo xuống Dạy trò. Trò đã học tăng sức hút.",
			"Mine",
		},
		{
			"Lab",
			"Nâng phòng DNA",
			"Sổ → Phòng DNA → Nghiên cứu. Cấp phòng tăng sức hút con lai mới và giới hạn nâng DNA.",
			"Book",
		},
		{
			"Boost",
			"Gen và gia phả",
			"Thú → chọn một con → xem tính cách, cân nặng, gen trội và gia phả. Nâng DNA sau khi đã nghiên cứu.",
			"Mine",
		},
		{
			"Records",
			"Sổ thú và công thức bí mật",
			"Sổ → Phòng DNA. Xem gợi ý cặp lai, thử ghép hai loài rồi quay lại xem công thức và cá thể hiếm.",
			"Book",
		},
	},
	{
		"Xây dựng & mở rộng",
		{ "BuyPen", "Mở rộng chuồng", "Mua → Mở rộng chuồng +2.", "Animals" },
		{
			"Design",
			"Dời, xoay và đổi chuồng",
			"Trang trí → Xây vườn → đổi số chuồng. Chọn Dời rồi bấm đất hoặc chuồng khác. Có thể xoay, đổi màu rào và chuyển thú.",
			"Decor",
		},
		{
			"Habitat",
			"Đổi sinh cảnh",
			"Trang trí → Xây vườn → chọn chuồng → kéo xuống sinh cảnh. Dùng vàng và vật liệu từ thám hiểm hoặc đảo.",
			"Decor",
		},
		{
			"BuyDecor",
			"Đặt và dọn nội thất",
			"Trang trí → chọn món → xoay → bấm đất khi không đỏ. Dọn đồ để bán lại một phần giá.",
			"Decor",
		},
		{
			"Tile",
			"Đường, thác và hồ cá",
			"Trang trí → Xây vườn → chọn ô → kéo trên đất. Đặt đường đèn ở điểm khách dừng. Dùng Xóa ô để dọn.",
			"Decor",
		},
		{
			"Plan",
			"Bản thiết kế",
			"Trang trí → Xây vườn → Lưu bản. Xác nhận khi ghi đè hoặc áp dụng. Bản lưu gồm chuồng, sinh cảnh và ô xây.",
			"Decor",
		},
		{ "VIPClub", "Khu VIP", "Tới bảng khu VIP và mua mái che để tăng lượt khách VIP." },
	},
	{
		"Bạn bè & trao đổi",
		{
			"Visit",
			"Thăm và thả tim",
			"Thăm → chọn tên vườn để đến. Thả tim ngay dưới tên chủ vườn. Bấm Về nhà để trở lại.",
			"Visit",
		},
		{
			"Vote",
			"Bình chọn",
			"Thăm → Trao đổi bên dưới vườn bạn → Bình chọn. Mỗi vòng chỉ được chọn một vườn khác.",
			"Visit",
		},
		{
			"Trade",
			"Tặng hoặc đổi thú",
			"Thăm → Trao đổi → chọn thú của mình để tặng hoặc chọn thêm thú bên kia để đổi. Kiểm tra mã thú trước khi xác nhận.",
			"Visit",
		},
		{
			"Pair",
			"Lai với bạn",
			"Thăm → Trao đổi → mỗi bên một thú → Lai chung bất cứ lúc nào. Mỗi người cần 150 vàng và chỗ cho con lai.",
			"Visit",
		},
		{
			"Trip",
			"Thám hiểm cùng bạn",
			"Thăm → Trao đổi → Mời thám hiểm. Hai người cùng tìm dấu, chủ nhóm đặt mồi. Cả hai tới gần thú và đứng yên.",
			"Visit",
		},
	},
	{
		"Nhiệm vụ & danh hiệu",
		{
			"DailyBoard",
			"Nhật ký và sao",
			"Xem chỉ tiêu ở bảng Nhật ký. Hoàn thành để tự nhận vàng. Đổi 5 sao từ sự kiện ở bảng thông báo để nâng chuồng.",
		},
		{
			"Daily",
			"Điểm danh",
			"Sổ → Thành tựu & phần thưởng → Điểm danh. Nhận mỗi ngày để tăng chuỗi.",
			"Book",
		},
		{
			"Weekly",
			"Nhiệm vụ tuần",
			"Sổ → Thành tựu & phần thưởng → xem số lượt lai, khách và sự kiện. Bấm nhận từng mốc đã đủ.",
			"Book",
		},
		{
			"Milestone",
			"Danh hiệu và bộ sưu tập",
			"Sổ → Thành tựu & phần thưởng → nhận mốc mở khóa. Danh hiệu trên đầu tự đổi khi đủ điều kiện.",
			"Book",
		},
		{
			"Rank",
			"Xếp hạng",
			"Sổ → Xếp hạng sức hút. Tăng điểm bằng thú và nội thất. Khi chưa có dữ liệu toàn cầu sẽ hiện bảng server.",
			"Book",
		},
		{
			"Perk",
			"Tái sinh và đặc quyền",
			"Mua → cuối danh sách. Tái sinh xóa thú cả trong kho và đặt lại tiền. Sau đó mở Sổ → Thành tựu để chọn đặc quyền.",
			"Book",
		},
	},
}
for _, v in P.catalog do
	table.insert(
		groups[5],
		{ v[1], v[2], "Có thú trước rồi tới bảng " .. v[2] .. ". " .. v[4] .. " • $" .. v[3] }
	)
end
local entries = {}
for _, group in groups do
	for i = 2, #group do
		entries[group[i][1]] = group[i]
	end
end
local A = {}
local equivalent = {
	Nickname = "Favorite",
	Unstore = "Store",
	SellStored = "Store",
	Sell = "Store",
	SellDecor = "BuyDecor",
	Banana = "Slap",
	Collection = "Milestone",
	Like = "Visit",
}
local selected, category, detail, muted
local done = {}
local function choose(id)
	selected = id
	category, detail = nil, nil
	muted = false
end
function A.finish(id, arg)
	if id == "Career" then
		id = arg
	elseif id == "Design" and arg == "Habitat" then
		id = "Habitat"
	end
	id = equivalent[id] or id
	if id == "Care" and selected == "Mood" then
		id = "Mood"
	end
	if not entries[id] then
		return
	end
	done[id] = true
	if selected == id then
		choose(nil)
	end
end
function A.menu(header, button, refresh, close)
	local function show(g, d)
		category, detail = g, d
		refresh()
	end
	if detail then
		header(detail[2])
		header(detail[3])
		button("Bắt đầu chỉ dẫn", Skin.gold, function()
			choose(detail[1])
			close()
		end)
		button("← Quay lại", Skin.cream, function()
			show(category)
		end)
	elseif category then
		button("← Tất cả hoạt động", Skin.cream, function()
			show(nil)
		end)
		for i = 2, #category do
			local v = category[i]
			button((done[v[1]] and "✓ " or "") .. v[2], Skin.mint, function()
				show(category, v)
			end)
		end
	else
		if selected then
			button("Dừng • " .. entries[selected][2], Skin.coral, function()
				choose(nil)
				muted = true
				close()
			end)
		end
		button(muted and "Bật chỉ dẫn tự động" or "Tắt chỉ dẫn tự động", Skin.cream, function()
			selected = nil
			muted = not muted
			close()
		end)
		local symbols={"Eggs","Mine","Visit","🧬","Decor","🤝","🏆"}
		for i, g in groups do
			button(g[1], Skin.mint, function()
				show(g)
			end, symbols[i])
		end
	end
end
local function nearest(folder, pos, filter)
	local best, dist = nil, math.huge
	if folder then
		for _, m in folder:GetChildren() do
			local p = filter(m)
			if p then
				local d = (p.Position - pos).Magnitude
				if d < dist then
					best, dist = p, d
				end
			end
		end
	end
	return best, dist
end
local function event(f, pos)
	if f:GetAttribute("Done") then
		A.finish("ParkEvent")
		return "✓ Đã xong sự kiện"
	end
	local t = nearest(f, pos, function(m)
		local part = m:FindFirstChild("Target")
		return part and part:GetAttribute("Ready") ~= false and part
	end)
	if not t then
		return "Đợi cột chuyển xanh"
	end
	local p = t:FindFirstChildOfClass("ProximityPrompt")
	return (f:GetAttribute("Progress") or "") .. " • " .. hold() .. " • " .. (p and p.ActionText or f:GetAttribute(
		"Title"
	) or "Tới cột sáng"),
		t
end
local function expedition(f, pos, guest)
	for i = 1, 3 do
		local m = f:FindFirstChild("Print" .. i)
		if m then
			if i == 3 and f:FindFirstChild("River") and f:FindFirstChild("Timber") then
				local delta = pos - f.River.Position
				local x = f.Timber.Position.X
				if delta.Z > 12 and math.abs(pos.X - x) > 5 then
					return "Rẽ tới đầu cầu gỗ", Vector3.new(x, f.River.Position.Y, f.River.Position.Z + 16)
				end
				if delta.Z >= -12 then
					return "Đi thẳng qua cầu gỗ", Vector3.new(x, f.River.Position.Y, f.River.Position.Z - 16)
				end
			end
			return "Dấu chân " .. i .. "/3 • bước lên dấu sáng", m
		end
	end
	local bait = f:FindFirstChild("Bait")
	if not f:GetAttribute("BaitSet") then
		return guest and "Đợi chủ nhóm đặt mồi" or hold() .. " đặt mồi tại giỏ vàng", bait
	end
	return "Đi chậm tới thú • đứng yên 2 giây", f:FindFirstChild("WildAnimal")
end
local function tabHint(ui, tab, hint, match)
	local target = ui.bar:FindFirstChild(tab)
	if not ui.panel.Visible or ui.current ~= tab then
		return hint, target
	end
	if match then
		for _, b in ui.list:GetChildren() do
			if b:IsA("TextButton") and (original[b] or b.Text):find(match, 1, true) then
				local y = b.AbsolutePosition.Y - ui.list.AbsolutePosition.Y
				if y < 0 then
					return "Cuộn lên • " .. hint
				end
				if y + b.AbsoluteSize.Y > ui.list.AbsoluteSize.Y then
					return "Cuộn xuống • " .. hint
				end
				return hint, b
			end
		end
	end
	return hint
end
local hints = {
	PlacePet = { "Mua → chọn thú còn đủ vàng" },
	BuyPen = { "Mua → Mở rộng chuồng", "Mở rộng chuồng" },
	OpenEgg = { "Trứng → MỞ TRỨNG", "MỞ TRỨNG" },
	Favorite = { "Chọn 1 thú → Yêu thích hoặc Lưu tên", "Yêu thích" },
	Store = { "Chọn 1 thú → Cất vào kho", "Cất vào kho" },
	Boost = { "Chọn 1 thú → Nâng DNA", "Nâng +8" },
	Lab = { "Sổ → Phòng DNA → Nghiên cứu", "Phòng DNA" },
	Records = { "Sổ → Phòng DNA → xem công thức", "Phòng DNA" },
	Rank = { "Sổ → Xếp hạng sức hút", "Xếp hạng sức hút" },
	Museum = { "Sổ → Bảo tàng thú → chạm để xoay", "Bảo tàng thú" },
	Species = { "Chọn một con lai → nhập tên cho cả loài", "Dùng tên trên" },
	Mood = { "Tới chuồng → Thú → Vuốt ve khi thú buồn", "Vuốt ve" },
	BuyDecor = { "Trang trí → chọn món rồi bấm đất trống" },
	Design = { "Xây vườn → chọn chuồng → Dời hoặc Xoay", "Xây vườn" },
	Habitat = { "Xây vườn → chọn chuồng → sinh cảnh", "Xây vườn" },
	Tile = { "Xây vườn → chọn ô rồi kéo trên đất", "Xây vườn" },
	Plan = { "Xây vườn → Lưu hoặc Áp dụng bản", "Xây vườn" },
	Visit = { "Thăm → chọn một vườn khác" },
	Vote = { "Thăm → Trao đổi → Bình chọn", "Trao đổi" },
	Trade = { "Thăm → Trao đổi → chọn thú để tặng hoặc đổi", "Trao đổi" },
	Pair = { "Thăm → Trao đổi → chọn 2 thú để lai", "Trao đổi" },
	Trip = { "Thăm → Trao đổi → Mời thám hiểm", "Trao đổi" },
}
function A.hint(z, ui, pos, picks)
	if muted then
		return
	end
	local carry = player:GetAttribute("Carrying")
	if player:GetAttribute("Mount") then
		return "Đang cưỡi • xuống thú trước khi tương tác"
	end
	if carry then
		return "Đang cầm " .. carry .. " • chạy về vườn, tránh bị chạm", z:FindFirstChild("Gate")
	end
	if player:GetAttribute("HoldingPet") then
		return
	end
	local dest = player:GetAttribute("CupTarget")
	if dest then
		return player:GetAttribute("CupStep") or "Qua cổng", dest
	end
	if player:GetAttribute("CupPet") then
		return "Cúp thú • chờ hiệu lệnh"
	end
	local host = z:GetAttribute("TripHost")
	local owner = host and z.Parent:FindFirstChild(host) or z
	local trip = owner:FindFirstChild("Expedition")
	if trip then
		return expedition(trip, pos, host ~= nil)
	end
	local travel = z:GetAttribute("Travel")
	if travel == "Train" then
		return "Đang đi tàu • bấm Về nhà để xuống sớm", ui.Home
	end
	if travel == "Island" then
		local island = z:FindFirstChild("PrivateIsland")
		if island then
			return hold() .. " tại bến để về vườn", island:FindFirstChild("Exit")
		end
	end
	local id = selected
	local f = z:FindFirstChild("ParkEvent")
	if not id and not ui.open and pos.Magnitude < 30 and z:GetAttribute("Tutorial")=="Done" then
		local target = nearest(workspace:FindFirstChild("Wildlife"),pos,function(m)
			return m:IsA("Model") and m.PrimaryPart
		end)
		if target then return "🐾  "..hold().."  Bắt thú", target end
	end
	if not id then return end
	if id=="ServerRally" then
		local rally=workspace:GetAttribute("Rally")
		if not rally then return "Chờ sự kiện chăm thú cùng nhau" end
		return rally.." • Vuốt ve hoặc cho ăn"
	elseif id == "ParkEvent" then
		if f then
			return event(f, pos)
		end
		return "🎉  Sự kiện trong vườn", z:FindFirstChild("Notice")
	elseif id == "Safari" then
		return touch and "Đổi vùng ở bảng • giữ nút tại bệ xanh"
			or "R đổi vùng ở bảng • giữ E tại bệ xanh",
			z:FindFirstChild("Depart")
	elseif id == "Cup" then
		if player:GetAttribute("CupSigned") then
			return "Đã đăng ký • đợi giải, đừng cầm đồ", z:FindFirstChild("CupBoard")
		end
		return touch and "Đổi thú ở bảng • đăng ký tại bệ vàng"
			or "R đổi thú ở bảng • giữ E trên bệ vàng",
			z:FindFirstChild("Register")
	elseif id == "DailyBoard" then
		return "Đọc chỉ tiêu trên bảng Nhật ký", z:FindFirstChild("Daily")
	elseif id == "TrainRide" then
		return hold() .. " ở ga để lên tàu", z:FindFirstChild("Stop", true)
	elseif id == "Island" then
		return hold() .. " tại bến tàu Đảo Dừa", z:FindFirstChild("Port")
	elseif id == "CleanPoop" then
		local pile = nearest(z.Poop, pos, function(m)
			return m
		end)
		return pile and "Bấm vào phân hoặc đi qua để dọn" or "Chuồng sạch • chờ thú ban ngày",
			pile
	elseif id == "ClaimVip" then
		local body = nearest(workspace:FindFirstChild("LocalVisitors"), pos, function(m)
			return m:IsA("BasePart") and m.CanQuery and m:GetAttribute("VipId") and m
		end)
		return body and "Bấm khách có sao vàng" or "Chờ khách VIP có sao vàng vào vườn", body
	elseif id == "Steal" then
		for _, other in z.Parent:GetChildren() do
			if other ~= z and other:GetAttribute("Protected") == false and other:FindFirstChild("Animals") then
				local a = other.Animals:FindFirstChildOfClass("Model")
				if a then
					return hold() .. " cạnh thú • chạy về vườn", a
				end
			end
		end
		return "Chưa có vườn khác đủ điều kiện"
	elseif id == "Ride" then
		local target, d = nearest(z.Animals, pos, function(m)
			if m:GetAttribute("Rideable") and Zoo.growth(m:GetAttribute("Born"), workspace:GetServerTimeNow()) >= 1 then
				local service = z.Pens:FindFirstChild("Service" .. tostring(m:GetAttribute("Slot")))
				return service and service:FindFirstChild("Photo")
			end
		end)
		if not target then
			return tabHint(ui, "Animals", "Cần thú trưởng thành • thử ngựa vằn")
		end
		if d > 9 then
			return "Đến gần chuồng thú có thể cưỡi", target
		end
		return tabHint(ui, "Mine", "Thú → chọn một con → Cưỡi thú", "Cưỡi thú")
	elseif id == "Photo" or id == "Toys" or id == "Upgrade" or id == "Care" then
		local target, d = nearest(z.Pens, pos, function(m)
			if not m.Name:match("^Service") then
				return
			end
			if id ~= "Upgrade" then
				local occupied = false
				for _, a in z.Animals:GetChildren() do
					if
						"Service" .. tostring(a:GetAttribute("Slot")) == m.Name
						and (id ~= "Care" or #picks ~= 1 or picks[1] == a.Name)
					then
						occupied = true
						break
					end
				end
				if not occupied then
					return
				end
			end
			return m:FindFirstChild(id == "Care" and "Photo" or id)
		end)
		if not target then
			return tabHint(ui, "Animals", "Mua và đặt thú vào chuồng trước")
		end
		if id == "Care" then
			if d > 10 then
				return "Đến gần chuồng của thú", target
			end
			return tabHint(ui, "Mine", "Thú → chọn 1 con ở đây → Vuốt ve", "Vuốt ve")
		end
		return hold() .. " • " .. entries[id][2], target
	elseif id == "Slap" and ui.Guard and not ui.Slap.Visible then
		return "Bấm Bảo vệ để mở Tát và Bẫy", ui.Guard
	elseif id == "Lock" or id == "Slap" then
		return entries[id][2] .. " • " .. (id == "Lock" and "Khóa cổng" or "Tát hoặc Bẫy"), ui[id]
	elseif id == "Breed" or id == "Train" then
		local breed = id == "Breed"
		local need = breed and 2 or 1
		if #z.Animals:GetChildren() < need then
			return tabHint(ui, "Animals", "Cần " .. need .. " thú trong chuồng • mở Mua")
		end
		if not breed and workspace:GetAttribute("Phase") ~= "Night" then
			return "Chờ ban đêm để dạy trò"
		end
		if #picks ~= need then
			return tabHint(ui, "Mine", "Thú → chọn đúng " .. need .. " con")
		end
		local label = breed and "Lai tạo 2 con" or "Dạy"
		return tabHint(ui, "Mine", "Bấm " .. label, label)
	end
	local v = entries[id]
	if v[4] then
		if v[4] == "Visit" then
			if z:GetAttribute("Offer") then
				return tabHint(ui, "Visit", "Thăm → kiểm tra đề nghị trước khi xác nhận")
			end
			if #z.Parent:GetChildren() < 2 then
				return "Cần thêm một người chơi trong server"
			end
		end
		local h = hints[id] or { "Sổ → Thành tựu → " .. v[2], "Thành tựu" }
		return tabHint(ui, v[4], h[1], h[2])
	end
	local building = z:FindFirstChild(id)
	local sign = building and (id == "VIPClub" and building or building:FindFirstChild("Sign"))
	local p = sign and sign:FindFirstChildOfClass("ProximityPrompt")
	if p and not p.Enabled or id == "VIPClub" and z:FindFirstChild("Canopy") then
		A.finish(id)
		return "✓ Đã mở " .. v[2], sign
	end
	if id ~= "VIPClub" and #z.Animals:GetChildren() == 0 then
		return tabHint(ui, "Animals", "Mua và đặt một thú trước khi mở dịch vụ")
	end
	return hold() .. " • " .. v[2], sign
end
return A
