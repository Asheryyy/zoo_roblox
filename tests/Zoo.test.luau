-- Run: lune run tests/Zoo.test.luau
local Zoo = require("../src/shared/Zoo")

local noMutation = function()
	return 1
end
local lion = Zoo.newAnimal(Zoo.AnimalById.Lion)
local zebra = Zoo.newAnimal(Zoo.AnimalById.Zebra)

-- breeding
local baby = Zoo.hybrid(lion, zebra, noMutation)
assert(baby.name == "Libra", baby.name)
assert(baby.gen == 1)
assert(baby.baseAppeal == 40, baby.baseAppeal) -- floor(50 * 0.6) + 10
assert(baby.color[1] == 235)
assert(not baby.mutant)
assert(not Zoo.isBaseSpecies(baby.name) and Zoo.isBaseSpecies("Lion"))

assert(baby.look.body == "Lion" and baby.look.head == "Zebra") -- body from 1st parent, head from 2nd
assert(Zoo.hybrid(zebra, lion, noMutation).look.body == "Zebra")
assert(Zoo.validLook(nil, "Giraffe").body == "Giraffe") -- old base-species save
assert(Zoo.validLook({ body = "Nope", head = "Lion" }, "Libra").body == "Lion") -- old/bad hybrid save

local grandBaby =Zoo.hybrid(baby, Zoo.newAnimal(Zoo.AnimalById.Monkey), noMutation)
assert(grandBaby.gen == 2 and grandBaby.baseAppeal == 51, grandBaby.baseAppeal) -- floor(52 * 0.6) + 20

local cub = Zoo.hybrid(lion, Zoo.newAnimal(Zoo.AnimalById.Lion), noMutation)
assert(cub.name == "Lion" and cub.gen == 0 and cub.baseAppeal == 30)

local mutant = Zoo.hybrid(lion, zebra, function()
	return 0
end)
assert(mutant.mutant and mutant.baseAppeal == baby.baseAppeal + 15)

assert(Zoo.POOP_MIN == 90 and Zoo.POOP_MAX == 150 and Zoo.POOP_REWARD == 15)
assert(Zoo.cleanliness(10) == .8 and Zoo.cleanliness(12) == .8)
local wing = Zoo.hybrid(lion, Zoo.newAnimal(Zoo.AnimalById.Dragon), noMutation)
local descendant = Zoo.hybrid(wing, zebra, noMutation)
assert(descendant.look.wings and Zoo.walkSpeed(descendant) > Zoo.WALK_SPEED)
for i, name in Zoo.Mutations do
	local child = Zoo.hybrid(lion,zebra,noMutation)
	Zoo.mutate(child,function() return (i-.5)/#Zoo.Mutations end)
	local saved = Zoo.serialize({ animals={child}, keeper=true, storage={descendant}, decor={}, discovered={} })
	local restored = Zoo.deserialize(saved)
	assert(restored.keeper and restored.animals[1].mutation == name)
	assert(restored.storage[1].look.wings and restored.animals[1].mutant)
	assert(Zoo.appealOf(restored.animals[1]) == Zoo.appealOf(child))
end
assert(not Zoo.deserialize({}).keeper)
-- appeal and income
lion.tricks = { "Jump" }
assert(Zoo.appealOf(lion) == 40)
assert(Zoo.totalAppeal({ lion, zebra }, { { id = "Bench" } }) == 64)
assert(Zoo.ticket(64) == 11)
assert(Zoo.visitInterval(0) == 8 and Zoo.visitInterval(10000) == 1.5)

-- pens and decor placement
assert(Zoo.penPrice(4) == 300 and Zoo.penPrice(7) == 2400)
assert(Zoo.canPlaceDecor(0, 40)) -- open lawn in front of the pens
assert(not Zoo.canPlaceDecor(Zoo.PEN_SLOTS[1].x, Zoo.PEN_SLOTS[1].z)) -- inside a pen
assert(not Zoo.canPlaceDecor(0, 200)) -- off the plot
assert(not Zoo.canPlaceDecor(0 / 0, 40)) -- NaN from a hacked client
assert(not Zoo.canPlaceDecor("1", 40))

-- save round trip
lion.part = {} -- runtime-only field must not be saved
lion.slot = 3
local saved = Zoo.serialize({
	cash = 999,
	pens = 6,
	animals = { lion, mutant },
	decor = { { id = "Bench", x = 0, z = 40, rot = 1 } },
	discovered = { Lion = true, Libra = true },
})
assert(saved.animals[1].part == nil)
saved.animals[1].tricks = { "Jump", "RemovedTrick" }
table.insert(saved.decor, { id = "RemovedDecor", x = 0, z = 40 })
local s = Zoo.deserialize(saved)
assert(s.cash == 999 and s.pens == 6 and #s.animals == 2 and #s.decor == 1)
assert(#s.animals[1].tricks == 1 and s.animals[1].slot == 3 and s.animals[2].mutant)
assert(s.decor[1].rot == 1 and s.decor[1].z == 40)
assert(s.discovered.Libra and s.discovered.Zebra == nil)

-- v1 saves: decor as bare ids, no pens
local old = Zoo.deserialize({ cash = 5, decor = { "Bench", "Lamp" }, pens = 99 })
assert(old.pens == Zoo.MAX_ANIMALS and #old.decor == 2)
for _, d in old.decor do
	assert(Zoo.canPlaceDecor(d.x, d.z), "fallback spot must be valid")
end
local fresh = Zoo.deserialize(nil)
assert(fresh.cash == Zoo.START_CASH and fresh.pens == Zoo.START_PENS and #fresh.animals == 0)

-- session lock
local held = { lock = { jobId = "serverA", time = 1000 } }
assert(Zoo.lockedByOther(held, "serverB", 1010, 180) == true)
assert(Zoo.lockedByOther(held, "serverA", 1010, 180) == false) -- our own lock
assert(Zoo.lockedByOther(held, "serverB", 1200, 180) == false) -- expired (crashed server)
assert(Zoo.lockedByOther({}, "serverB", 1010, 180) == false)
assert(Zoo.lockedByOther(nil, "serverB", 1010, 180) == false)

-- gacha: rarity thresholds
assert(Zoo.rollRarity(0) == "mythic")
assert(Zoo.rollRarity(0.5e-7) == "mythic")
assert(Zoo.rollRarity(0.0005) == "legendary")
assert(Zoo.rollRarity(0.03) == "epic")
assert(Zoo.rollRarity(0.2) == "rare")
assert(Zoo.rollRarity(0.9) == "common" and Zoo.rollRarity(0.99999999) == "common")

-- every rarity produces a sane animal; shop never sells hidden ones
for _, id in { "mythic", "legendary", "epic", "rare", "common" } do
	for _ = 1, 200 do
		local rarity, a = Zoo.rollEgg(nil, id)
		assert(rarity == id)
		assert(type(a.name) == "string" and a.baseAppeal > 0 and a.look.body and a.look.head, id)
		if id == "rare" then
			assert(a.gen == 1, "rare must be a real cross-species hybrid")
		elseif id == "epic" then
			assert(a.mutant and a.gen >= 1, "epic must be a mutated hybrid")
		elseif id == "legendary" then
			assert(a.rarity == "legendary" and Zoo.AnimalById[a.name].hidden)
		elseif id == "mythic" then
			assert(a.name == "GoldenDragon" and a.mutant and a.rarity == "mythic")
		else
			assert(not Zoo.AnimalById[a.name].hidden)
		end
	end
end
for _, k in Zoo.ShopAnimals do
	assert(not k.hidden)
end

-- rough odds check over a million rolls with the real RNG
local counts = { common = 0, rare = 0, epic = 0, legendary = 0, mythic = 0 }
for _ = 1, 1e6 do
	local r = Zoo.rollRarity(math.random())
	counts[r] += 1
end
assert(counts.rare > 240000 and counts.rare < 260000, counts.rare)
assert(counts.epic > 45000 and counts.epic < 53000, counts.epic)
assert(counts.legendary > 800 and counts.legendary < 1200, counts.legendary)

-- poop
assert(Zoo.cleanliness(0) == 1 and Zoo.cleanliness(4) == 0.92 and Zoo.cleanliness(100) == 0.8)

-- eggs and rarity survive a save
local s2 = Zoo.deserialize(Zoo.serialize({
	cash = 1,
	pens = 4,
	eggs = 3,
	animals = { Zoo.newAnimal(Zoo.AnimalById.Dragon) },
	decor = {},
	discovered = {},
}))
assert(s2.eggs == 3 and s2.animals[1].rarity == "legendary")
assert(Zoo.deserialize({ eggs = -5 }).eggs == 0 and Zoo.deserialize({ eggs = "x" }).eggs == 0)

-- heist: home zone
assert(Zoo.inPlot(0, 0) and Zoo.inPlot(75, -75))
assert(not Zoo.inPlot(76, 0) and not Zoo.inPlot(0, -200))

-- newbie protection
assert(Zoo.isProtected(0) and Zoo.isProtected(Zoo.NEWBIE_STARS - 1))
assert(not Zoo.isProtected(Zoo.NEWBIE_STARS))

-- map: plots must not overlap, fit the map, and clear the plaza
do
	local h = Zoo.PLOT_SIZE / 2
	for i, c in Zoo.PLOT_CENTERS do
		assert(math.abs(c[1]) + h <= Zoo.MAP_SIZE / 2 and math.abs(c[2]) + h <= Zoo.MAP_SIZE / 2, "plot off the map")
		assert((math.abs(c[1])-h)^2 + (math.abs(c[2])-h)^2 > Zoo.PLAZA_RADIUS^2, "plot eats the plaza")
		for j, o in Zoo.PLOT_CENTERS do
			if j ~= i then
				assert(math.abs(c[1] - o[1]) >= Zoo.PLOT_SIZE or math.abs(c[2] - o[2]) >= Zoo.PLOT_SIZE, "plots overlap")
			end
		end
	end
end

print("Zoo tests ok")

-- barn and rebirths survive a save; overflow beyond MAX_STORAGE is dropped, never crashes
local barn = {}
for _ = 1, Zoo.MAX_STORAGE + 5 do
	table.insert(barn, Zoo.newAnimal(Zoo.AnimalById.Lion))
end
local s3 = Zoo.deserialize(Zoo.serialize({ cash = 1, pens = 4, eggs = 0, rebirths = 2, animals = {}, storage = barn, decor = {}, discovered = {} }))
assert(#s3.storage == Zoo.MAX_STORAGE and s3.storage[1].slot == nil and s3.rebirths == 2)
assert(s3.discovered.Lion)
assert(Zoo.deserialize({}).rebirths == 0 and #Zoo.deserialize({}).storage == 0)
assert(Zoo.rebirthPrice(0) == Zoo.REBIRTH_BASE and Zoo.rebirthPrice(1) == Zoo.REBIRTH_BASE * 3)
assert(Zoo.rebirthMult(0) == 1 and Zoo.rebirthMult(2) == 2)

-- eggs never hatch the expensive late-game shop animals
for _ = 1, 2000 do
	local _, a = Zoo.rollEgg(nil, "common")
	assert(Zoo.AnimalById[a.name].price <= Zoo.EGG_POOL_MAX_PRICE, a.name)
end
