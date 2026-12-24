local G = require("../src/shared/Genes")
assert(G.tier(1)==1 and G.tier(2)==2 and G.tier(3)==2)
assert(G.tier(4)==3 and G.tier(1,1)==3)
local Zoo = require("../src/shared/Zoo")
local L = require("../src/shared/Layout")
local a, b = Zoo.newAnimal(Zoo.AnimalById.Lion), Zoo.newAnimal(Zoo.AnimalById.Penguin)
G.ensure(a, "a")
G.ensure(b, "b")
a.dna.horn = { 1, 0 }
b.dna.horn = { 0, 0 }
local function breed(parent, i, allele)
	local baby = Zoo.hybrid(parent, b)
	local before = baby.baseAppeal
	G.cross(parent, b, baby, tostring(i), 2, function()
		return allele
	end)
	assert(baby.baseAppeal == before + 8 + (baby.dna.secret and 25 or 0))
	return baby
end
local c = breed(a, 1, 1)
assert(c.dna.secret == 1 and c.look.traits.horn == 1 and c.dna.horn[2] == 0)
assert(breed(c, 2, 2).look.traits.horn == 0)
for i = 2, 7 do
	c = breed(c, i, 1)
end
assert(#c.dna.tree == 6 and c.dna.weight > 0)
for _, v in c.dna.tree do
	assert(v[3] <= 3)
end
local state = Zoo.deserialize({ animals = { Zoo.packAnimal(c), Zoo.newAnimal(Zoo.AnimalById.Lion) } })
local loaded = G.ensure(state.animals[1], "unused")
assert(loaded.id == "7" and loaded.weight == c.dna.weight)
assert(G.ensure(state.animals[2], "old").id == "old")
local layout = L.copy(Zoo.PEN_SLOTS)
assert(Zoo.canBuildHere(-54, -30, layout, "Arcade"))
assert(not Zoo.canBuildHere(-54, -30, layout, "Peak"))
assert(not Zoo.canBuildHere(-54, -48, layout, "Path"))
layout[1].rot = 1
local pen = L.copy(Zoo.PEN_SLOTS, layout)[1]
local x, z = L.front(pen, 12)
assert(x == pen.x + 12 and math.abs(z - pen.z) < 0.001)
print("DNA, lineage, legacy saves and pen rotation ok")
