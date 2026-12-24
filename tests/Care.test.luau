local Zoo = require("../src/shared/Zoo")
local Layout = require("../src/shared/Layout")
local state = {}
assert(Zoo.careReward(state) == 100)
assert(state.taught and Zoo.careReward(state) == 0)
assert(Zoo.careReward({ taught = true }) == 0)
local z = {animals={}, pens=Zoo.START_PENS}
assert(Zoo.tutorial(z)=="Shop")
z.pending="Monkey"
assert(Zoo.tutorial(z)=="Place")
z.pending=nil
z.animals.a=Zoo.newAnimal(Zoo.AnimalById.Monkey)
assert(Zoo.tutorial(z)=="Partner")
assert(Zoo.careReward(z)==100)
local step,target=Zoo.tutorial(z)
assert(step=="Partner" and target=="Penguin")
z.animals.b=Zoo.newAnimal(Zoo.AnimalById.Monkey)
assert(Zoo.tutorial(z)=="Partner")
z.animals.b=Zoo.newAnimal(Zoo.AnimalById.Penguin)
assert(Zoo.tutorial(z)=="Breed")
z.animals.c=Zoo.hybrid(z.animals.a,z.animals.b,function() return 1 end)
assert(z.animals.c.name==Zoo.crossName("Monkey","Penguin"))
assert(Zoo.crossName("Penguin","Monkey")~=z.animals.c.name)
assert(Zoo.tutorial(z)=="Exhibit")
z.featured="c"
assert(Zoo.tutorial(z)=="Ticket")
z.exhibitPaid=true
assert(Zoo.tutorial(z)=="Expand")
z.pens+=1
assert(Zoo.tutorial(z)=="Done")
local born = 1700000000
assert(Zoo.growth(nil, born) == 1)
assert(Zoo.growth(born, born) == 0.55)
assert(Zoo.growth(born, born + 300) > 0.75)
assert(Zoo.growth(born, born + 600) == 1)
local baby = Zoo.newAnimal(Zoo.AnimalById.Penguin)
baby.bond = 48
baby.nickname = "Mây"
baby.pinned = true
baby.born = born
baby.slot = 4
local save = Zoo.serialize({ animals = { baby }, storage = {}, pens = 4, decor = {}, discovered = {}, cash = 100 })
local a = Zoo.deserialize(save).animals[1]
assert(a.slot == 4 and a.born == born and a.bond == 48 and a.nickname == "Mây")
assert(a.pinned)
local herd = {}
for i=1,12 do herd[i]={volume=i} end
local ranked = Zoo.displayOrder(herd,1000)
assert(ranked[1]==12 and ranked[Zoo.DISPLAY_LIMIT]==3)
herd[1].pinned=true
herd[12].born=1000
ranked = Zoo.displayOrder(herd,1000)
assert(ranked[1]==1 and ranked[2]==11 and ranked[Zoo.DISPLAY_LIMIT]==3)
assert(Layout.free({ a }, 4, 4) == 4)
assert(Layout.free({ a, a }, 4, 4) ~= 4)
assert(Layout.cell(-42, -84, true) and not Layout.cell(-42, -84, false))
assert(not Layout.cell(0, -90, true))
print("Care tests ok")
