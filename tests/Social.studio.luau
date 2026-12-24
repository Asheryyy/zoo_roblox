-- Run in an isolated Studio server command during Play.
local S = game.ServerScriptService.Server
local F = require(S.Field)
assert(not F.zoos, "Use an isolated command environment")
F.fxTo = function() end
local X = require(S.Exchange)
local Social = require(S.Social)
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local G = require(game.ReplicatedStorage.Shared.Genes)
local function owner(id, name)
	local char = Instance.new("Model")
	local root = Instance.new("Part", char)
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	char.PrimaryPart = root
	Instance.new("Humanoid", char)
	local p =
		{ UserId = id, Name = name, Character = char, GetAttribute = function() end, SetAttribute = function() end }
	local a = Zoo.newAnimal(Zoo.AnimalById[name])
	G.ensure(a, name)
	a.slot = 1
	return {
		userId = id,
		index = id,
		cf = CFrame.identity,
		cash = { Value = 100 },
		materials = 0,
		displayName = name,
		player = p,
		model = Instance.new("Model"),
		ready = true,
		canSave = true,
		animals = { pet = a },
		pens = 4,
		storage = {},
	}
end
local z, w = owner(21, "Monkey"), owner(22, "Lion")
F.zoos = { [z.player] = z, [w.player] = w }
local actions = {}
local records = {}
local store = {}
function store:UpdateAsync(key, fn)
	local data = fn(records[key])
	if data ~= nil then
		records[key] = data
	end
	return data
end
local function snapshot(o)
	return { animals = { Zoo.packAnimal(o.animals.pet) } }
end
for _, o in { z, w } do
	records["player_" .. o.userId] = { lock = { jobId = game.JobId } }
end
local rewards = {}
Social.bind(actions, {
	give = function(o, a)
		assert(not rewards[o])
		rewards[o] = a
		return true, true, true
	end,
	find = function(id)
		return id == 21 and z or id == 22 and w
	end,
	store = store,
	snapshot = snapshot,
	remove = function(o)
		o.animals.pet = nil
	end,
	add = function(o, a)
		assert(not o.animals.pet)
		o.animals.pet = a
	end,
})
assert(actions.Vote(z, 22) and not actions.Vote(z, 22))
assert(actions.Offer(z, 22, "Gift", "pet"))
assert(actions.Reply(w, z.offer.id, false) and not z.offer)
z.nextOffer = nil
assert(actions.Offer(z, 22, "Trade", "pet", "pet"))
Social.leave(w)
assert(not z.offer and not w.offer)
z.nextOffer = nil
assert(actions.Offer(z, 22, "Trade", "pet", "pet"))
local id = z.offer.id
assert(not actions.Reply(z, id, true))
assert(actions.Reply(w, id, true))
assert(actions.Reply(z, id, true))
assert(not actions.Reply(z, id, true))
for _, o in { z, w } do
	local d = records["player_" .. o.userId]
	X.recover(store, d)
	X.recover(store, d)
	assert(#d.animals == 1 and d.animals[1].dna.id == o.animals.pet.dna.id)
end
assert(z.animals.pet.name == "Lion" and w.animals.pet.name == "Monkey")
local partial = snapshot(w)
partial.exchange = { key = "unfinished", out = "Monkey" }
X.recover(store, partial)
assert(records.unfinished == "no" and #partial.animals == 1)
local bait
local prompt = F.prompt
F.prompt = function(o, part, title, action, fn, ...)
	local p = prompt(o, part, title, action, fn, ...)
	if part.Name == "Bait" then
		bait = function()
			fn(p)
		end
	end
	return p
end
z.nextOffer = nil
assert(actions.Offer(z, 22, "Trip"))
assert(actions.Reply(w, z.offer.id, true))
assert(actions.Reply(z, z.offer.id, true))
F.prompt = prompt
local folder = z.trip.folder
assert(w.trip.folder == folder)
for i, o in { z, w, z } do
	o.player.Character:PivotTo(folder["Print" .. i].CFrame)
	task.wait(0.3)
	assert(not folder:FindFirstChild("Print" .. i))
	assert(z.materials==i and not folder:FindFirstChild("Crystal"))
end
bait()
for _, o in { z, w } do
	o.player.Character:PivotTo(folder.Bait.CFrame * CFrame.new(0, 3, -27))
end
task.wait(3)
assert(rewards[z] and rewards[w] and rewards[z] ~= rewards[w])
assert(not z.trip and not w.trip)
for _, o in { z, w } do
	o.model:Destroy()
	o.player.Character:Destroy()
end
F.zoos = {}
return "Trade, cancel, leave, replay, vote, recovery and duo safari passed"
