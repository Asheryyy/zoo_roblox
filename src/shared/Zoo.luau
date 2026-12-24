-- Game config + pure rules, shared by server and client (and testable with Lune).
local Zoo = {}

Zoo.TUTORIAL_REWARD = 100
Zoo.GROW_SECONDS = 600
function Zoo.growth(born, now)
	if type(born)~="number" or born<=0 then return 1 end
	return .55+.45*math.clamp((now-born)/Zoo.GROW_SECONDS,0,1)
end

function Zoo.careReward(state)
	if state.taught then return 0 end
	state.taught=true
	return Zoo.TUTORIAL_REWARD
end

Zoo.START_CASH = 500
Zoo.DAY_SECONDS = 120
Zoo.NIGHT_SECONDS = 60
Zoo.NIGHT_VISIT_RATE = 0.5 -- night still brings visitors, half as many
Zoo.MAX_ANIMALS = 8
Zoo.DISPLAY_LIMIT = 10
Zoo.MAX_STORAGE = 30 -- animals kept in the barn: no appeal, can't be stolen
Zoo.REBIRTH_BASE = 25000 -- first rebirth price; each one costs 3x the last
Zoo.REBIRTH_BONUS = 0.5 -- +50% visitor money per rebirth
Zoo.EGG_POOL_MAX_PRICE = 600 -- eggs only hatch shop animals up to this price
Zoo.START_PENS = 4
Zoo.MAX_DECOR = 30
Zoo.DECOR_REFUND = 0.5
Zoo.BREED_COST = 150
Zoo.BREED_COOLDOWN = 75
Zoo.Foods = {
	{ id="Apple", label="🍎 Táo", effect="+8 thân thiện", cost=10, color={238,63,49} },
	{ id="Meat", label="🥩 Thịt", effect="Lớn thêm 90 giây", cost=20, color={198,72,81} },
	{ id="Banana", label="🍌 Chuối", effect="Giảm 30 giây hồi lai", cost=20, color={255,215,40} },
	{ id="Berry", label="🍓 Dâu", effect="+25 sức hút trong 90 giây", cost=25, color={255,57,113} },
	{ id="Rainbow", label="🌈 Trái cầu vồng", effect="+20% đột biến lần lai khác loài tới", cost=40, color={157,88,255} },
}
Zoo.Weather = {
	["Nắng"]={"☀️","Lớn nhanh hơn 50%"},
	["Mưa"]={"🌧️","Đột biến Nước","Water"},
	["Tuyết"]={"❄️","Đột biến Băng","Ice"},
	["Mưa sao"]={"☄️","Đột biến Dung nham","Lava"},
	["Cầu vồng"]={"🌈","Đột biến Cầu vồng","Rainbow"},
	["Nhật thực"]={"🌑","Đột biến Bóng tối","Shadow"},
}
Zoo.Toys = {Ball="⚽ Bóng", Bounce="🌀 Bạt nhún", Pool="💧 Hồ bơi", Swing="🌿 Xích đu", Scratch="🐾 Cột cào"}
Zoo.DISCOVERY_BONUS = 100 -- per hybrid generation, paid the first time a species is bred
Zoo.MUTATION_CHANCE = 0.25
Zoo.WALK_SPEED = 4 -- studs per second, animals in pens
Zoo.TRICK_SECONDS = 0.8

-- Daytime chores
Zoo.MAX_POOP = 12
Zoo.POOP_PENALTY = 0.02
Zoo.POOP_REWARD = 15
Zoo.POOP_MIN = 90
Zoo.POOP_MAX = 150
Zoo.KEEPER_COST = 500
Zoo.POOP_EGG_CHANCE = 0.03
Zoo.VIP_CHANCE = 1 / 15 -- per visitor
Zoo.VIP_TICKETS = 20 -- a VIP pays this many tickets when clicked
Zoo.VIP_EGG_CHANCE = 0.25

-- Player interaction: plaza and stealing
Zoo.PLAZA_RADIUS = 30
Zoo.PLAYER_SPEED = 32 -- fast, speedrun-style movement (Roblox default is 16)
Zoo.PLAYER_JUMP = 11 -- jump height in studs (default 7.2), enough to hop pen fences
Zoo.STEAL_CARRY_SPEED = 24
Zoo.STEAL_HOLD_SECONDS = 1.5
Zoo.TAG_DISTANCE = 6
Zoo.TAG_IMMUNITY_SECONDS = 2 -- right after grabbing something you can't lose it
Zoo.LOCK_SECONDS = 60
Zoo.LOCK_COOLDOWN = 180
Zoo.NEWBIE_STARS = 400 -- zoos below this many stars can't be stolen from (~15 min of play)
Zoo.SLAP_RANGE = 10
Zoo.SLAP_COOLDOWN = 3
Zoo.KNOCK_STUN_SECONDS = 1.5
Zoo.BANANA_PRICE = 50
Zoo.BANANA_COOLDOWN = 4
Zoo.BANANA_SECONDS = 60
Zoo.MAX_BANANAS = 3 -- live traps per player

-- Mystery eggs (gacha). Checked top to bottom; common takes whatever is left.
Zoo.EGG_PRICE = 400
Zoo.RARITIES = {
	{ id = "mythic", label = "THẦN THOẠI", icon = "🌈", chance = 1e-7, color = { 255, 80, 200 } },
	{ id = "legendary", label = "HUYỀN THOẠI", icon = "🌟", chance = 0.001, color = { 255, 200, 40 } },
	{ id = "epic", label = "SỬ THI", icon = "🔮", chance = 0.049, color = { 180, 90, 255 } },
	{ id = "rare", label = "HIẾM", icon = "💎", chance = 0.25, color = { 70, 160, 255 } },
	{ id = "common", label = "THƯỜNG", icon = "🐾", chance = 1, color = { 220, 220, 220 } },
}

-- Map: one plot per player in the corners, egg plaza in the middle
Zoo.PLOT_CENTERS = { { -94, -101 }, { 94, -101 }, { -94, 101 }, { 94, 101 } }
Zoo.MAX_PLAYERS = #Zoo.PLOT_CENTERS
Zoo.MAP_SIZE = 512 -- baseplate width (see default.project.json)

-- Plot layout: offsets in studs from the plot center; +Z is the gate side
Zoo.PLOT_SIZE = 150
Zoo.PEN_SIZE = 28
Zoo.PEN_SLOTS = {}
for i = 0, Zoo.MAX_ANIMALS - 1 do
	table.insert(Zoo.PEN_SLOTS, { x = -52.5 + (i % 4) * 35, z = -50 + math.floor(i / 4) * 35 })
end

-- name is ASCII on purpose: hybrid names are built by slicing it
Zoo.Animals = {
	{ id="Tiger",name="Tiger",label="Hổ",price=0,appeal=34,color={241,133,42},size={4,4,6},hidden=true,region=1 },
	{ id="Parrot",name="Parrot",label="Vẹt",price=0,appeal=35,color={225,62,68},size={2,3,2},hidden=true,region=1 },
	{ id="Fennec",name="Fennec",label="Cáo sa mạc",price=0,appeal=48,color={247,203,133},size={4,4,6},hidden=true,region=2 },
	{ id="PolarBear",name="PolarBear",label="Gấu Bắc Cực",price=0,appeal=68,color={240,250,255},size={4,4,6},hidden=true,region=3 },
	{ id="Turtle",name="Turtle",label="Rùa biển",price=0,appeal=82,color={98,186,128},size={4,4,6},hidden=true,region=4 },
	{ id="LavaDragon",name="LavaDragon",label="Rồng dung nham",price=0,appeal=115,color={101,54,65},size={4,4,6},hidden=true,region=5 },
	{ id="Raptor",name="Raptor",label="Khủng long",price=0,appeal=145,color={71,157,136},size={4,4,6},hidden=true,region=6 },
	{ id = "Monkey", name = "Monkey", label = "Khỉ", price = 120, appeal = 12, color = { 130, 80, 40 }, size = { 2, 3, 2 } },
	{ id = "Penguin", name = "Penguin", label = "Chim cánh cụt", price = 150, appeal = 15, color = { 30, 30, 40 }, size = { 2, 3, 2 } },
	{ id = "Zebra", name = "Zebra", label = "Ngựa vằn", price = 200, appeal = 20, color = { 240, 240, 240 }, size = { 3, 5, 7 } },
	{ id = "Lion", name = "Lion", label = "Sư tử", price = 300, appeal = 30, color = { 230, 170, 60 }, size = { 4, 4, 7 } },
	{ id = "Giraffe", name = "Giraffe", label = "Hươu cao cổ", price = 450, appeal = 42, color = { 235, 190, 80 }, size = { 3, 12, 5 } },
	{ id = "Elephant", name = "Elephant", label = "Voi", price = 600, appeal = 55, color = { 140, 140, 150 }, size = { 7, 7, 10 } },
	-- late-game shop animals: big money sinks
	{ id = "Hippo", name = "Hippo", label = "Hà mã", price = 2500, appeal = 120, color = { 170, 130, 150 }, size = { 6, 5, 9 } },
	{ id = "Rhino", name = "Rhino", label = "Tê giác", price = 7000, appeal = 260, color = { 150, 150, 140 }, size = { 6, 5, 10 } },
	{ id = "Mammoth", name = "Mammoth", label = "Voi ma mút", price = 20000, appeal = 600, color = { 120, 80, 50 }, size = { 9, 9, 12 } },
	-- hidden: egg-only, never in the shop
	{ id = "Unicorn", name = "Unicorn", label = "Kỳ lân", price = 0, appeal = 150, color = { 250, 250, 255 }, size = { 3, 5, 7 }, hidden = true, rarity = "legendary" },
	{ id = "Dragon", name = "Dragon", label = "Rồng", price = 0, appeal = 200, color = { 200, 40, 40 }, size = { 4, 5, 9 }, hidden = true, rarity = "legendary" },
	{ id = "Phoenix", name = "Phoenix", label = "Phượng hoàng", price = 0, appeal = 180, color = { 255, 110, 30 }, size = { 2, 4, 2 }, hidden = true, rarity = "legendary" },
	{ id = "GoldenDragon", name = "GoldenDragon", label = "Rồng Vàng", price = 0, appeal = 2000, color = { 255, 205, 50 }, size = { 7, 8, 14 }, hidden = true, rarity = "mythic" },
}

-- Cylinder size is {height, diameter, diameter}
Zoo.Decor = {
	{ id = "Bench", label = "Ghế gỗ", price = 50, appeal = 4, shape = "Block", size = { 6, 2, 2 }, color = { 150, 110, 70 }, material = "Wood" },
	{ id = "Bush", label = "Bụi cây", price = 70, appeal = 6, shape = "Ball", size = { 6, 6, 6 }, color = { 60, 160, 70 }, material = "Grass" },
	{ id = "Lamp", label = "Đèn", price = 90, appeal = 8, shape = "Block", size = { 1, 9, 1 }, color = { 255, 230, 150 }, material = "Neon" },
	{ id = "Fountain", label = "Đài phun nước", price = 400, appeal = 35, shape = "Cylinder", size = { 3, 10, 10 }, color = { 90, 170, 230 }, material = "Glass" },
}

Zoo.Tricks = {
	{ id = "Jump", label = "Nhảy", price = 100, appeal = 10 },
	{ id = "Spin", label = "Xoay vòng", price = 180, appeal = 18 },
	{ id = "Dance", label = "Nhảy múa", price = 300, appeal = 30 },
}

local function byId(list)
	local t = {}
	for _, v in list do
		t[v.id] = v
	end
	return t
end
Zoo.AnimalById = byId(Zoo.Animals)
Zoo.FoodById = byId(Zoo.Foods)
Zoo.DecorById = byId(Zoo.Decor)
Zoo.TrickById = byId(Zoo.Tricks)
Zoo.RarityById = byId(Zoo.RARITIES)

local baseNames = {}
for _, a in Zoo.Animals do
	baseNames[a.name] = true
end
function Zoo.isBaseSpecies(name)
	return baseNames[name] == true
end

function Zoo.newAnimal(kind)
	return {
		name = kind.name,
		baseAppeal = kind.appeal,
		color = table.clone(kind.color),
		size = table.clone(kind.size),
		gen = 0,
		tricks = {},
		look = { body = kind.id, head = kind.id }, -- which species' body and head the model uses
		rarity = kind.rarity, -- legendary/mythic get an aura; hybrids don't inherit it
	}
end

local winged = { Parrot=true, LavaDragon=true, Dragon = true, GoldenDragon = true, Phoenix = true }
local function hasWings(look)
	return look.wings or winged[look.body] or winged[look.head] or false
end

Zoo.Mutations = { "Giant", "Tiny", "Glow", "Ice", "Lava" }

local seasonal = {Water=true, Rainbow=true, Shadow=true}
function Zoo.breedWait(a,b,now)
	return math.max(0,math.ceil(math.max(a.breedAt or 0,b.breedAt or 0)-now))
end

function Zoo.feed(a,id,now)
	if id=="Meat" then
		if Zoo.growth(a.born,now)>=1 then return false,"Thú đã trưởng thành" end
		a.born=math.max(1,a.born-90)
	elseif id=="Banana" then
		if (a.breedAt or 0)<=now then return false,"Thú đã sẵn sàng lai" end
		a.breedAt=math.max(now,a.breedAt-30)
	elseif id=="Berry" then
		if (a.berryUntil or 0)>now then return false,"Dâu vẫn còn hiệu lực" end
		a.berryUntil=now+90
	elseif id=="Rainbow" then
		if a.rainbow then return false,"Đã có hiệu ứng cầu vồng" end
		a.rainbow=true
	elseif id~="Apple" then return false,"Thức ăn không hợp lệ" end
	return true
end

function Zoo.crossName(a,b)
	return string.sub(a,1,math.ceil(#a/2)) .. string.sub(b,math.floor(#b/2)+1)
end

-- rng is injectable for tests; defaults to math.random
function Zoo.hybrid(a, b, rng, weather, night)
	rng = rng or math.random
	if a.name == b.name then
		return {
			name = a.name,
			baseAppeal = math.max(a.baseAppeal, b.baseAppeal),
			color = table.clone(a.color),
			size = table.clone(a.size),
			gen = math.max(a.gen, b.gen),
			tricks = {},
			mutant = a.mutant and b.mutant,
			mutation = a.mutant and b.mutant and a.mutation or nil,
			look = table.clone(a.look),
		}
	end
	local gen = math.max(a.gen, b.gen) + 1
	local baby = {
		name = Zoo.crossName(a.name,b.name),
		baseAppeal = math.floor((a.baseAppeal + b.baseAppeal) * 0.6) + 10 * gen,
		color = {},
		size = {},
		gen = gen,
		tricks = {},
		look = { body = a.look.body, head = b.look.head, wings = hasWings(a.look) or hasWings(b.look) }, -- body from the first parent, head from the second
	}
	for i = 1, 3 do
		baby.color[i] = math.floor((a.color[i] + b.color[i]) / 2)
		baby.size[i] = (a.size[i] + b.size[i]) / 2
	end
	local chance=Zoo.MUTATION_CHANCE+(night and .1 or 0)+((a.rainbow or b.rainbow) and .2 or 0)
	if rng() < chance then
		local climate=Zoo.Weather[weather]
		Zoo.mutate(baby,rng,climate and climate[3])
	end
	return baby
end

function Zoo.mutate(animal, rng, forced)
	animal.mutant = true
	animal.baseAppeal += 15
	animal.mutation = forced or Zoo.Mutations[math.min(#Zoo.Mutations, 1 + math.floor(rng() * #Zoo.Mutations))]
	if animal.mutation=="Water" then animal.color={44,175,255}
	elseif animal.mutation=="Rainbow" then animal.color={255,110,221}
	elseif animal.mutation=="Shadow" then animal.color={65,37,99}
	elseif animal.mutation == "Ice" then
		animal.color = { 132, 222, 255 }
	elseif animal.mutation == "Lava" then
		animal.color = { 76, 45, 58 }
	elseif animal.mutation == "Glow" then
		animal.color = { 144, 255, 182 }
	end
end

-- r in [0, 1)
function Zoo.rollRarity(r)
	local acc = 0
	for _, rarity in Zoo.RARITIES do
		acc += rarity.chance
		if r < acc then
			return rarity.id
		end
	end
	return "common"
end

local SHOP, EGG_POOL, LEGENDS = {}, {}, {}
for _, kind in Zoo.Animals do
	if not kind.hidden then
		table.insert(SHOP, kind)
		if kind.price <= Zoo.EGG_POOL_MAX_PRICE then
			table.insert(EGG_POOL, kind)
		end
	elseif kind.rarity == "legendary" then
		table.insert(LEGENDS, kind)
	end
end
Zoo.ShopAnimals = SHOP

local function pick(list, rng)
	return list[math.min(#list, math.floor(rng() * #list) + 1)]
end

-- two different egg-pool species
local function pickPair(rng)
	local n = #EGG_POOL
	local i = math.min(n, math.floor(rng() * n) + 1)
	local j = (i + math.floor(rng() * (n - 1))) % n + 1 -- any index but i
	return Zoo.newAnimal(EGG_POOL[i]), Zoo.newAnimal(EGG_POOL[j])
end

-- Returns rarityId, animal
function Zoo.rollEgg(rng, forcedRarity)
	rng = rng or math.random
	local rarity = forcedRarity or Zoo.rollRarity(rng())
	local animal
	if rarity == "mythic" then
		animal = Zoo.newAnimal(Zoo.AnimalById.GoldenDragon)
		animal.mutant = true
	elseif rarity == "legendary" then
		animal = Zoo.newAnimal(pick(LEGENDS, rng))
	elseif rarity == "epic" then
		local a, b = pickPair(rng)
		animal = Zoo.hybrid(Zoo.hybrid(a, b, rng), Zoo.newAnimal(pick(EGG_POOL, rng)), rng)
		if not animal.mutant then
			Zoo.mutate(animal, rng)
		end
	elseif rarity == "rare" then
		local a, b = pickPair(rng)
		animal = Zoo.hybrid(a, b, rng)
	else
		animal = Zoo.newAnimal(pick(EGG_POOL, rng))
	end
	return rarity, animal
end

-- visitor multiplier from uncleaned poop
function Zoo.cleanliness(poops)
	return math.max(0.8, 1 - Zoo.POOP_PENALTY * poops)
end

function Zoo.walkSpeed(animal)
	if animal.dna and animal.dna.mood==1 then return Zoo.WALK_SPEED*1.45 end
	if animal.mutation == "Tiny" or animal.look.wings then return Zoo.WALK_SPEED * 1.35 end
	if animal.mutation == "Giant" then return Zoo.WALK_SPEED * .85 end
	return Zoo.WALK_SPEED
end

function Zoo.appealOf(animal)
	local total = animal.baseAppeal + ((animal.berryUntil or 0)>os.time() and 25 or 0)
	if animal.mutation == "Glow" or animal.mutation == "Lava" then total += 8 end
	for _, id in animal.tricks do
		total += Zoo.TrickById[id].appeal
	end
	return total
end

-- decor: list or map of { id = ... }
function Zoo.totalAppeal(animals, decor)
	local total = 0
	for _, a in animals do
		total += Zoo.appealOf(a)
	end
	for _, d in decor do
		total += Zoo.DecorById[d.id].appeal
	end
	return total
end

function Zoo.ticket(totalAppeal)
	return 5 + math.floor(totalAppeal / 10)
end

-- seconds between visitors: more appeal, more visitors
function Zoo.visitInterval(totalAppeal)
	return math.clamp(8 - totalAppeal / 60, 1.5, 8) -- fastest at ~390 stars; tickets keep growing after
end

function Zoo.sellPrice(appeal)
	return appeal * 5
end

function Zoo.displayOrder(animals,now)
	local ids, scores = {}, {}
	for id,a in animals do
		table.insert(ids,id)
		scores[id] = a.volume * Zoo.growth(a.born,now)^3
	end
	table.sort(ids,function(x,y)
		local a,b = animals[x],animals[y]
		if (a.pinned == true) ~= (b.pinned == true) then return a.pinned == true end
		if scores[x] ~= scores[y] then return scores[x] > scores[y] end
		return (a.dna and a.dna.id or x) < (b.dna and b.dna.id or y)
	end)
	return ids
end

function Zoo.tutorial(z)
	if z.pending then return "Place" end
	if z.exhibitPaid then
		return z.pens > Zoo.START_PENS and "Done" or "Expand"
	end
	local first, pair, hybrid
	local count=0
	for uid,a in z.animals do
		count+=1
		if first and a.name~=first then pair=true end
		first=a.name
		if a.gen>0 then hybrid=uid end
	end
	if not first then return "Shop", "Monkey" end
	if z.featured then return "Ticket" end
	if hybrid then return "Exhibit", hybrid end
	if count>=z.pens*2 then return "Space" end
	if pair then return "Breed" end
	return "Partner", first=="Monkey" and "Penguin" or "Monkey"
end

function Zoo.penPrice(pens)
	return 300 * 2 ^ (pens - Zoo.START_PENS)
end

function Zoo.rebirthPrice(rebirths)
	return Zoo.REBIRTH_BASE * 3 ^ rebirths
end

-- visitor and VIP money multiplier
function Zoo.rebirthMult(rebirths)
	return 1 + Zoo.REBIRTH_BONUS * rebirths
end

function Zoo.isProtected(stars)
	return stars < Zoo.NEWBIE_STARS
end

-- dx, dz: offset from a plot center
function Zoo.inPlot(dx, dz)
	return math.abs(dx) <= Zoo.PLOT_SIZE / 2 and math.abs(dz) <= Zoo.PLOT_SIZE / 2
end

-- x, z: offset from plot center. Decor must be on the plot and keep a walkway around every pen.
function Zoo.canPlaceDecor(x, z, layout, tile)
	if type(x) ~= "number" or type(z) ~= "number" or x ~= x or z ~= z then
		return false
	end
	local edge = Zoo.PLOT_SIZE / 2 - 3
	if math.abs(x) > edge or math.abs(z) > edge then
		return false
	end
	-- Flat paving may extend under a fence on the six-stud grid.
	local reach = Zoo.PEN_SIZE / 2 + ((tile=="Path" or tile=="Arcade") and 1 or 3)
	for _, p in layout or Zoo.PEN_SLOTS do
		if math.abs(x - p.x) < reach and math.abs(z - p.z) < reach then
			return false
		end
	end
	return true
end

-- Existing saves keep their placed decor. Only new placement reserves the service strip.
function Zoo.canBuildHere(x,z,layout,tile)
	if not Zoo.canPlaceDecor(x,z,layout,tile) then return false end
	if math.abs(x)>66 or math.abs(z)>66 or (x < -48 and z>=26 and z<=43) or (x>54 and z>46) or (x< -51 and z>54) then return false end
	if math.abs(x-44)<11 and z>=56 then return false end
	local ax=math.abs(x)
	if ax>=11 and ax<=71 and z>=11 and z<=27 then return false end
	if ax>=2 and ax<=21 and z>=50 and z<=63 then return false end
	if math.abs(x+27)<=10 and z>=57 then return false end
	return not (math.abs(x-29)<6 and math.abs(z-58)<6)
end

-- Session lock: true if a different server claimed this save and its lock has not expired
function Zoo.lockedByOther(data, jobId, now, timeout)
	local lock = type(data) == "table" and data.lock
	return type(lock) == "table" and lock.jobId ~= jobId and now - lock.time < timeout
end

-- Save format: only plain fields go to the DataStore.
-- state = { cash, pens, animals = list/map, decor = list/map of {id,x,z,rot}, discovered = set }
-- plain copy of an animal: drops server-only fields (part, home, ...)
function Zoo.packAnimal(a)
	return {
		breedAt=a.breedAt, foodAt=a.foodAt, berryUntil=a.berryUntil, rainbow=a.rainbow,
		dna=a.dna, born=a.born, bond=a.bond, nickname=a.nickname,
		name = a.name,
		baseAppeal = a.baseAppeal,
		color = a.color,
		size = a.size,
		gen = a.gen,
		tricks = a.tricks,
		mutant = a.mutant,
		mutation = a.mutation,
		slot = a.slot,
		pinned = a.pinned == true,
		look = a.look,
		rarity = a.rarity,
	}
end

function Zoo.serialize(state)
	local animals, decor, discovered, storage = {}, {}, {}, {}
	for _, a in state.animals do
		table.insert(animals, Zoo.packAnimal(a))
	end
	for _, a in state.storage or {} do
		table.insert(storage, Zoo.packAnimal(a))
	end
	for _, d in state.decor do
		table.insert(decor, { id = d.id, x = d.x, z = d.z, rot = d.rot })
	end
	for name in state.discovered do
		table.insert(discovered, name)
	end
	return {
		version = 2,
		keeper = state.keeper == true,
		cash = state.cash,
		pens = state.pens,
		eggs = state.eggs,
		likes = state.likes,
		rebirths = state.rebirths,
		animals = animals,
		storage = storage,
		decor = decor,
		discovered = discovered,
	}
end

-- Saves from before models existed have no look: base species use their own, hybrids fall back to Lion
function Zoo.validLook(look, name)
	if type(look) == "table" and Zoo.AnimalById[look.body] and Zoo.AnimalById[look.head] then
		return { body = look.body, head = look.head, wings = look.wings == true }
	end
	local id = Zoo.AnimalById[name] and name or "Lion"
	return { body = id, head = id }
end

-- Returns a clean state; drops tricks/decor that were removed from the config since the save
function Zoo.deserialize(data, layout)
	local state = { cash = Zoo.START_CASH, pens = Zoo.START_PENS, eggs = 0, likes = 0, rebirths = 0, animals = {}, storage = {}, decor = {}, discovered = {} }
	if type(data) ~= "table" then
		return state
	end
	state.keeper = data.keeper == true
	state.cash = data.cash or Zoo.START_CASH
	state.pens = math.clamp(data.pens or Zoo.START_PENS, Zoo.START_PENS, Zoo.MAX_ANIMALS)
	state.eggs = math.max(0, math.floor(tonumber(data.eggs) or 0))
	state.likes = math.max(0, math.floor(tonumber(data.likes) or 0))
	state.rebirths = math.max(0, math.floor(tonumber(data.rebirths) or 0))
	local function unpack(a)
		local tricks = {}
		for _, id in a.tricks or {} do
			if Zoo.TrickById[id] then
				table.insert(tricks, id)
			end
		end
		state.discovered[a.name] = true
		return {
			name = a.name,
			breedAt=tonumber(a.breedAt), foodAt=tonumber(a.foodAt),
			berryUntil=tonumber(a.berryUntil), rainbow=a.rainbow==true,
			dna=type(a.dna)=="table" and a.dna or nil,
			born=type(a.born)=="number" and a.born or nil,
			bond=math.clamp(tonumber(a.bond) or 0,0,100),
			nickname=type(a.nickname)=="string" and a.nickname or nil,
			baseAppeal = a.baseAppeal,
			color = a.color,
			size = a.size,
			gen = a.gen or 0,
			tricks = tricks,
			mutant = a.mutant,
			mutation = (seasonal[a.mutation] or table.find(Zoo.Mutations, a.mutation)) and a.mutation or nil,
			slot = a.slot,
			pinned = a.pinned == true,
			look = Zoo.validLook(a.look, a.name),
			rarity = Zoo.RarityById[a.rarity] and a.rarity or nil,
		}
	end
	for _, a in data.animals or {} do
		table.insert(state.animals, unpack(a))
	end
	for _, a in data.storage or {} do
		if #state.storage < Zoo.MAX_STORAGE then
			local s = unpack(a)
			s.slot = nil
			table.insert(state.storage, s)
		end
	end
	for i, d in data.decor or {} do
		if type(d) == "string" then -- v1 saves stored only the id
			d = { id = d }
		end
		if Zoo.DecorById[d.id] then
			if not Zoo.canPlaceDecor(d.x, d.z, layout) then
				-- v1 save or layout changed: put it on a row in front of the pens
				d = { id = d.id, x = -60 + ((i - 1) % 13) * 10, z = 20 + math.floor((i - 1) / 13) * 12, rot = 0 }
			end
			table.insert(state.decor, { id = d.id, x = d.x, z = d.z, rot = d.rot or 0 })
		end
	end
	for _, name in data.discovered or {} do
		state.discovered[name] = true
	end
	return state
end

return Zoo
