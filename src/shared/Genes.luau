local G = {}
G.traits = { "coat", "eye", "horn", "wings", "tail" }
G.moods = { "Hiếu động", "Thân thiện", "Điềm tĩnh" }
G.recipes = {
	{ "Lion", "Penguin", "Sư tử cực quang" },
	{ "Zebra", "Giraffe", "Hươu thiên hà" },
	{ "Monkey", "Parrot", "Khỉ cầu vồng" },
}
local horns = { Rhino = true, Unicorn = true, Dragon = true, GoldenDragon = true, LavaDragon = true, Giraffe = true }
local wings = { Dragon = true, GoldenDragon = true, Phoenix = true, LavaDragon = true, Parrot = true }
local tails =
	{ Lion = true, Monkey = true, Zebra = true, Giraffe = true, Dragon = true, Fennec = true, Tiger = true, Raptor = true }
function G.tier(gen, secret)
	if secret or gen>=4 then return 3,"SIÊU HIẾM" end
	if gen>=2 then return 2,"HIẾM" end
	return 1,"THẾ HỆ MỚI"
end
function G.expressed(pair)
	return math.max(pair[1], pair[2])
end
local function apply(a)
	local g = a.dna
	local t = {}
	for _, key in G.traits do
		t[key] = G.expressed(g[key])
	end
	a.look.traits = t
	a.look.wings = t.wings > 0
	local size = a.size
	g.weight = math.max(1, math.floor(size[1] * size[2] * size[3] * 0.75 * (g.height / 100) ^ 3 + 0.5))
	return g
end
function G.ensure(a, id)
	if a.dna then
		return apply(a)
	end
	local body = a.look.body
	local function pair(active)
		if active then
			return { 1, 1 }
		end
		return { 0, 0 }
	end
	local g = {
		id = id,
		tree = {},
		height = math.random(90, 110),
		mood = math.random(3),
		rank = 0,
		coat = { math.random(0, 2), math.random(0, 2) },
		eye = { math.random(0, 3), math.random(0, 3) },
		horn = pair(horns[a.look.head]),
		wings = pair(a.look.wings or wings[body] or wings[a.look.head]),
		tail = pair(tails[body]),
	}
	a.dna = g
	return apply(a)
end
function G.cross(a, b, baby, id, lab, choose)
	local x, y = a.dna, b.dna
	local g = G.ensure(baby, id)
	choose = choose or function()
		return math.random(2)
	end
	for _, key in G.traits do
		g[key] = { x[key][choose()], y[key][choose()] }
	end
	g.height = math.clamp(math.floor((x.height + y.height) / 2) + math.random(-6, 6), 82, 120)
	g.mood = choose() == 1 and x.mood or y.mood
	for _, parent in { a, b } do
		table.insert(g.tree, { parent.name, parent.dna.id, 1 })
		for _, v in parent.dna.tree do
			if v[3] < 3 then
				table.insert(g.tree, { v[1], v[2], v[3] + 1 })
			end
		end
	end
	for i, r in G.recipes do
		if (a.name == r[1] and b.name == r[2]) or (a.name == r[2] and b.name == r[1]) then
			g.secret = i
			g.eye = { 3, 3 }
			baby.baseAppeal += 25
			break
		end
	end
	baby.baseAppeal += lab * 4
	baby.born = os.time()
	apply(baby)
	if not baby.mutant then
		local shade = ({ 0.84, 1, 1.12 })[baby.look.traits.coat + 1]
		for i, c in baby.color do
			baby.color[i] = math.clamp(math.floor(c * shade + 0.5), 0, 255)
		end
	end
	return baby
end
return G
