local L = require("../src/shared/Layout")
local Zoo = require("../src/shared/Zoo")
for rot = 0, 3 do
	local p = {x=20, z=-20, rot=rot}
	local x, z = L.front(p, 16)
	assert(L.dropDistance(p, {X=x, Z=z}) < L.dropRadius)
	assert(L.dropDistance(p, {X=p.x, Z=p.z}) > L.dropRadius)
end
local defaults = Zoo.PEN_SLOTS
local first = L.copy(defaults, nil)
assert(#first == 8 and first[1].color == 1)
first[1].color = 2
first[1].habitat = 3
local layout, j = L.move(first, 1, -53, -15)
assert(j == 5 and layout[1].z == -15 and layout[5].z == -50)
assert(first[1].z == -50 and defaults[1].color == nil)
local moved = L.move(layout, 1, -55, -11)
assert(moved and moved[1].x == -55 and moved[1].habitat == 3)
assert(not L.move(layout, 1, -55, -11, { { x = -56, z = 5 } }))
assert(not L.move(layout, 1, -55, -11, {}, { { x = -54, z = 0 } }))
assert(not L.move(layout, 1, 0, -23))
assert(not L.move(layout, 1, 0 / 0, -15))
assert(not L.move(layout, 1, math.huge, -15))
assert(not L.move(layout, 1, -42, -10))
assert(not L.cell(12, 3) and not L.cell(-78, 0) and L.cell(-6, 0))
local restored = L.copy(defaults, moved)
assert(restored[1].z == -11 and restored[1].color == 2)
restored[2] = restored[1]
assert(L.copy(defaults, restored)[1].z == -50)
local animals = {}
for i = 1, 16 do
	local n = L.free(animals, 8)
	assert(n == (i - 1) % 8 + 1)
	local a = Zoo.newAnimal(Zoo.AnimalById.Tiger)
	a.slot = n
	animals[i] = a
end
assert(L.free(animals, 8) == nil)
local save = Zoo.serialize({ animals = animals, storage = {}, pens = 8, decor = {}, discovered = {}, cash = 100 })
local back = Zoo.deserialize(save, moved)
assert(#back.animals == 16 and back.animals[16].slot == 8)
for _, id in { "Parrot", "Tiger", "Fennec", "PolarBear", "Turtle", "LavaDragon", "Raptor" } do
	local kind = Zoo.AnimalById[id]
	assert(kind.hidden and kind.region and not table.find(Zoo.ShopAnimals, kind))
	assert(Zoo.validLook(Zoo.newAnimal(kind).look, id).body == id)
end
print("Layout and safari tests ok")
