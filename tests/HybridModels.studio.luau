-- Run in Studio play mode. Models stay unparented and do not alter player data.
local shared = game:GetService("ReplicatedStorage").Shared
local AnimalModel = require(shared.AnimalModel)
local Zoo = require(shared.Zoo)

local sample = Zoo.newAnimal(Zoo.AnimalById.Lion)
sample.dna = {height=100}
for gen,expected in {[1]=1,[2]=1.2,[4]=1.45} do
	sample.gen=gen
	assert(AnimalModel.scaleFor(sample)==expected)
end
sample.gen=1
sample.dna.secret=1
assert(AnimalModel.scaleFor(sample)==1.45)
sample.mutation="Tiny"
assert(AnimalModel.scaleFor(sample)<1)

local function signature(model)
	local heads, limbs = {}, {}
	for _, p in model:GetChildren() do
		if p:GetAttribute("OnHead") then
			table.insert(heads, p.Name)
		elseif p:GetAttribute("Swing") or p.Name == "Tail" or p.Name == "Curl" then
			table.insert(limbs, p.Name)
		end
	end
	table.sort(heads)
	table.sort(limbs)
	return table.concat(heads, ","), table.concat(limbs, ",")
end

local heads, limbs = {}, {}
for id, kind in Zoo.AnimalById do
	local model = AnimalModel.build({body=id, head=id}, kind.color, 1)
	heads[id], limbs[id] = signature(model)
	model:Destroy()
end

local tested = 0
for body, first in Zoo.AnimalById do
	for head, second in Zoo.AnimalById do
		if body == head then continue end
		local baby = Zoo.hybrid(Zoo.newAnimal(first), Zoo.newAnimal(second), function() return .99 end)
		local model = AnimalModel.build(baby.look, baby.color, AnimalModel.scaleFor(baby), false, false, baby.gen)
		local face, legs = signature(model)
		local pair = body .. " + " .. head
		assert(face == heads[head] and legs == limbs[body], pair)
		assert(model:GetAttribute("Species") == head and model.PrimaryPart == model.Body, pair)
		assert(not baby.look.wings or model:FindFirstChild("Wing"), pair)
		local cf, size = model:GetBoundingBox()
		assert(math.abs(cf.Y - size.Y / 2) < .02, pair)
		model:Destroy()
		tested += 1
	end
end
return tested
