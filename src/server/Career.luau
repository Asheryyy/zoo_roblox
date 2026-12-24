local Http = game:GetService("HttpService")
local Shared = game.ReplicatedStorage.Shared
local Zoo = require(Shared.Zoo)
local G = require(Shared.Genes)
local P = require(Shared.Progress)
local Career = {}
local function week()
	return math.floor((P.day(os.time()) + 3) / 7)
end
local function reset(c)
	if c.week ~= week() then
		c.week = week()
		c.counts = {}
		c.claimed = {}
	end
end
function Career.start(z, data)
	local c = data.career or {}
	z.career = c
	c.aliases=c.aliases or {}
	c.bred=c.bred or {}
	c.lab = c.lab or 0
	c.medals = c.medals or {}
	c.awards = c.awards or {}
	c.records = c.records or {}
	c.recipes = c.recipes or {}
	c.perks = c.perks or {}
	reset(c)
end
function Career.publish(z)
	local c = z.career
	local kinds, base = 0, 0
	for name in z.discovered do
		kinds += 1
		if Zoo.isBaseSpecies(name) then
			base += 1
		end
	end
	c.kinds, c.base = kinds, base
	local title = z.rebirths > 0 and "Huyền thoại"
		or kinds >= 10 and "Nhà sưu tầm"
		or c.breeder and "Nhà lai tạo"
		or kinds > 0 and "Người giữ thú"
		or ""
	z.player:SetAttribute("ZooTitle", title)
	z.model:SetAttribute("Career", Http:JSONEncode(c))
end
function Career.record(z, a)
	local c = z.career
	local g = G.ensure(a, not a.dna and Http:GenerateGUID(false))
	if g.secret then
		c.recipes[tostring(g.secret)] = true
	end
	for i, r in c.records do
		if r.id == g.id then
			table.remove(c.records, i)
			break
		end
	end
	local score = Zoo.appealOf(a)
		+ (g.secret and 300 or 0)
		+ (a.mutant and 100 or 0)
		+ a.gen * 25
		+ (a.rarity and 200 or 0)
	table.insert(
		c.records,
		{ id = g.id, name = a.name, score = score, gen = a.gen, mutation = a.mutation, secret = g.secret, exhibit={look=a.look,color=a.color,gen=a.gen,mutation=a.mutation,mutant=a.mutant} }
	)
	table.sort(c.records, function(a, b)
		return a.score > b.score
	end)
	if #c.records > 6 then
		table.remove(c.records)
	end
	if z.ready then
		Career.publish(z)
	end
end
function Career.credit(z, key)
	local c = z.career
	reset(c)
	if key == "breed" then
		c.breeder = true
	end
	c.counts[key] = (c.counts[key] or 0) + 1
	if key ~= "visits" or c.counts[key] % 10 == 0 then
		Career.publish(z)
	end
end
function Career.child(z, a, b)
	local baby = G.cross(a, b, Zoo.hybrid(a,b,nil,workspace:GetAttribute("ZooWeather"),workspace:GetAttribute("Phase")=="Night"), Http:GenerateGUID(false), z.career.lab)
	if baby.gen>0 and not Zoo.isBaseSpecies(baby.name) then
		z.career.bred[baby.name]=true
	end
	Career.credit(z, "breed")
	return baby
end
local function spend(z, n)
	if z.cash.Value < n then
		return false
	end
	z.cash.Value -= n
	return true
end
function Career.bind(actions, refresh)
	function actions.Career(z, key, arg)
		local c = z.career
		reset(c)
		local bonus = 0
		if key == "Daily" then
			local today = P.day(os.time())
			if c.last == today then
				return false, "Hôm nay đã nhận"
			end
			c.streak = c.last == today - 1 and (c.streak or 0) + 1 or 1
			c.last = today
			bonus = 100 + 25 * math.min(6, c.streak - 1)
		elseif key == "Weekly" then
			local goal = ({ breed = 5, events = 4, visits = 300 })[arg]
			if not goal or c.claimed[arg] or (c.counts[arg] or 0) < goal then
				return false, "Chưa đủ tiến độ hoặc đã nhận"
			end
			c.claimed[arg] = true
			bonus = 750
		elseif key == "Milestone" then
			local earned = { keeper = c.kinds >= 1, breeder = c.breeder, collector = c.kinds >= 10, legend = z.rebirths
				> 0 }
			if not earned[arg] or c.medals[arg] then
				return false, "Chưa đạt hoặc đã nhận"
			end
			c.medals[arg] = true
			bonus = 200
		elseif key == "Collection" then
			local goal = ({ first = 5, half = 12, all = #Zoo.Animals })[arg]
			if not goal or c.base < goal or c.awards[arg] then
				return false, "Chưa đủ loài hoặc đã nhận"
			end
			c.awards[arg] = true
			bonus = goal * 100
		elseif key == "Lab" then
			if c.lab >= 3 or not spend(z, 500 * (c.lab + 1)) then
				return false, "Đã tối đa hoặc thiếu vàng"
			end
			c.lab += 1
		elseif key == "Boost" then
			local a = z.animals[arg]
			if not a or a.dna.rank >= c.lab or not spend(z, 200) then
				return false, "Nâng phòng DNA trước hoặc kiểm tra vàng"
			end
			a.dna.rank += 1
			a.baseAppeal += 8
			refresh(a)
			Career.record(z, a)
		elseif key == "Perk" then
			local used = 0
			for _ in c.perks do
				used += 1
			end
			if (arg ~= "ticket" and arg ~= "breed" and arg ~= "feed") or used >= z.rebirths or c.perks[arg] then
				return false, "Cần thêm một lần tái sinh"
			end
			c.perks[arg] = true
		else
			return false, "Không hợp lệ"
		end
		z.cash.Value += bonus
		Career.publish(z)
		return true, bonus > 0 and "+" .. bonus .. " vàng" or "Đã nâng cấp"
	end
end
function Career.board(zoos, live)
	task.spawn(function()
		local ds
		if live then
			local ok, value = pcall(function()
				return game:GetService("DataStoreService"):GetOrderedDataStore("ZooAppeal_v1")
			end)
			if ok then
				ds = value
			end
		end
		local names = {}
		while true do
			task.wait(5)
			local rows = {}
			local global = false
			for player, z in zoos do
				local score = z.stars.Value
				names[player.UserId] = player.Name
				table.insert(rows, { name = player.Name, score = score })
				if ds and z.canSave and z.lastScore ~= score then
					local ok = pcall(function()
						ds:SetAsync(tostring(player.UserId), score)
					end)
					if ok then
						z.lastScore = score
					end
				end
			end
			table.sort(rows, function(a, b)
				return a.score > b.score
			end)
			if ds and #rows > 0 then
				local ok, page = pcall(function()
					return ds:GetSortedAsync(false, 10):GetCurrentPage()
				end)
				if ok and #page > 0 then
					rows = {}
					global = true
					for _, entry in page do
						local id = tonumber(entry.key)
						if not names[id] then
							local got, n = pcall(game.Players.GetNameFromUserIdAsync, game.Players, id)
							if got then
								names[id] = n
							end
						end
						table.insert(rows, { name = names[id] or entry.key, score = entry.value })
					end
				end
			end
			workspace:SetAttribute("ZooLeaders", Http:JSONEncode({ global = global, rows = rows }))
			task.wait(55)
		end
	end)
end
return Career
