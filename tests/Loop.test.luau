local Zoo = require("../src/shared/Zoo")
local a = Zoo.newAnimal(Zoo.AnimalById.Monkey)
local b = Zoo.newAnimal(Zoo.AnimalById.Penguin)
local now = os.time()
a.breedAt = now + Zoo.BREED_COOLDOWN
assert(Zoo.feed(a,"Banana",now))
assert(Zoo.breedWait(a,b,now)==45 and Zoo.breedWait(a,b,now+45)==0)
assert(not Zoo.feed(a,"Meat",now))
b.born = now
assert(Zoo.feed(b,"Meat",now) and b.born==now-90)
local appeal = Zoo.appealOf(b)
assert(Zoo.feed(b,"Berry",now) and Zoo.appealOf(b)==appeal+25)
assert(not Zoo.feed(b,"Berry",now))
assert(not Zoo.feed(a,"Unknown",now))
local function roll() return .3 end
assert(not Zoo.hybrid(a,b,roll,"Mưa",false).mutant)
assert(Zoo.hybrid(a,b,roll,"Mưa",true).mutation=="Water")
assert(Zoo.feed(a,"Rainbow",now) and not Zoo.feed(a,"Rainbow",now))
for weather,info in Zoo.Weather do
	local child=Zoo.hybrid(a,b,roll,weather,false)
	assert(child.mutant and (not info[3] or child.mutation==info[3]))
	local save=Zoo.serialize({animals={a,b,child},storage={},pens=4,decor={},discovered={},cash=100})
	local pets=Zoo.deserialize(save).animals
	assert(pets[1].rainbow and pets[1].breedAt==now+45)
	assert(pets[2].berryUntil==now+90 and pets[3].mutation==child.mutation)
end
print("Loop tests ok")
