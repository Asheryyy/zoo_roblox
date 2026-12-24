-- Persistent park progression. No Instances, clocks or player input in these rules.
local P = {}

P.jobs = {
	{ "visits", "Đón khách", 100, 350 },
	{ "photos", "Chụp loài khác nhau", 5, 300 },
	{ "breed", "Lai thú", 3, 450 },
	{ "events", "Xong sự kiện", 1, 220 },
	{ "race", "Về đích", 1, 300 },
}
P.catalog = {
	{ "Feeder", "Nhân viên cho ăn", 450, "+10% tiền vé" },
	{ "Vet", "Bác sĩ thú y", 700, "Thuốc miễn phí • +5% vé" },
	{ "Guard", "Bảo vệ", 950, "Chặn trộm mỗi 90 giây" },
	{ "Cafe", "Nhà hàng", 1100, "+$5 mỗi khách" },
	{ "Shop", "Quà lưu niệm", 1600, "+$8 mỗi khách" },
	{ "Hotel", "Khách sạn", 3200, "Đêm đông như ngày" },
	{ "Annex", "Mở đất phía sau", 2200, "Thêm sân chơi • +15% vé" },
	{ "Cart", "Xe điện", 1300, "Đi nhanh ngoài cuộc thi" },
}
P.events = {
	{ "Escape", "Thú sổng chuồng", "Bắt khỉ", 3, 210 },
	{ "Sick", "Thú bị ốm", "Chữa bệnh", 2, 240 },
	{ "Storm", "Bão lớn", "Sửa rào", 4, 260 },
	{ "Wild", "Thú hoang", "Cho ăn", 3, 230 },
}
P.period = 300
P.eventPeriod = 105
P.eventDuration = 70
function P.day(seconds)
	return math.floor((seconds + 7 * 3600) / 86400)
end
local function number(n, limit)
	return math.clamp(math.floor(tonumber(n) or 0), 0, limit)
end
function P.copy(data)
	local d = type(data) == "table" and data or {}
	local t = {
		owned = {},
		levels = {},
		toys = {},
		toyKinds = {},
		counts = {},
		photos = {},
		day = number(d.day, 1e7),
		medals = number(d.medals, 1e8),
		wins = number(d.wins, 1e8),
		dust = number(d.dust, 1e8),
	}
	for _, item in P.catalog do
		local id = item[1]
		if type(d.owned) == "table" and d.owned[id] == true then
			t.owned[id] = true
		end
	end
	for i = 1, 8 do
		t.levels[i] = math.max(1, number(type(d.levels) == "table" and d.levels[i], 10))
		t.toys[i] = type(d.toys) == "table" and d.toys[i] == true
		if t.toys[i] then
			local kind=type(d.toyKinds)=="table" and d.toyKinds[i]
			t.toyKinds[i]=table.find({"Ball","Pool","Swing","Scratch","Bounce"},kind) and kind or "Ball"
		end
	end
	for _, j in P.jobs do
		t.counts[j[1]] = number(type(d.counts) == "table" and d.counts[j[1]], j[3])
	end
	if type(d.photos) == "table" then
		for name, got in d.photos do
			if type(name) == "string" and got == true then
				t.photos[name] = true
			end
		end
	end
	return t
end
function P.reset(t, day)
	if t.day == day then
		return
	end
	t.day = day
	t.photos = {}
	for _, j in P.jobs do
		t.counts[j[1]] = 0
	end
end
function P.advance(t, day, key, species)
	P.reset(t, day)
	for _, j in P.jobs do
		if key ~= j[1] or t.counts[key] >= j[3] then
			continue
		end
		if key == "photos" then
			if not species or t.photos[species] then
				return 0
			end
			t.photos[species] = true
		end
		t.counts[key] += 1
		if t.counts[key] == j[3] then
			return j[4]
		end
	end
	return 0
end
function P.penCost(level)
	if level >= 10 then
		return nil
	end
	return 100 * level * level
end
function P.ticket(t, slot, base)
	local o = t.owned
	local mult = 1 + (t.levels[slot] - 1) * 0.12 + (t.toys[slot] and 0.08 or 0)
	if o.Feeder then
		mult += 0.1
	end
	if o.Vet then
		mult += 0.05
	end
	if o.Annex then
		mult += 0.15
	end
	return math.floor(base * mult) + (o.Cafe and 5 or 0) + (o.Shop and 8 or 0)
end
return P
