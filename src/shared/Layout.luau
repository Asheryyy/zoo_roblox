local L = {}
L.tiles = { Arcade=45,Waterfall=110,Fish=65,Peak=80,Palm=38,Lantern=40, Path = 3, Pond = 7, Bridge = 12, Fence = 5, Erase = 0 }
L.names = { Arcade="Đường đèn",Waterfall="Thác nước",Fish="Hồ cá",Peak="Núi đá",Palm="Cọ",Lantern="Đèn lồng", Path = "Đường", Pond = "Ao", Bridge = "Cầu", Fence = "Rào", Erase = "Xóa ô" }
L.habitats = { "Đồng cỏ", "Rừng", "Sa mạc", "Băng", "Biển", "Núi lửa", "Cổ đại" }
L.colors = { "Gỗ", "Ngọc", "Cam", "Trắng" }
function L.integer(v, lo, hi)
	return type(v) == "number" and v % 1 == 0 and v >= lo and v <= hi
end
local function clear(layout, i, x, z)
	if
		type(x) ~= "number"
		or type(z) ~= "number"
		or not (math.abs(x) >= 17 and math.abs(x) <= 59 and z >= -60 and z <= -7)
	then
		return false
	end
	for j, p in layout do
		if i ~= j and math.abs(x - p.x) < 31 and math.abs(z - p.z) < 33 then
			return false
		end
	end
	return true
end
function L.copy(defaults, raw)
	local out = {}
	for i in defaults do
		local p = type(raw) == "table" and raw[i]
		if type(p) ~= "table" or not clear(out, i, p.x, p.z) then
			assert(raw ~= defaults, "Invalid default pen layout")
			return L.copy(defaults, defaults)
		end
		out[i] = {
			x = p.x,
			rot=L.integer(p.rot,0,3) and p.rot or 0,
			z = p.z,
			habitat = L.integer(p.habitat, 1, #L.habitats) and p.habitat or 1,
			color = L.integer(p.color, 1, #L.colors) and p.color or 1,
		}
	end
	return out
end
function L.move(layout, i, x, z, decor, tiles)
	if not L.integer(i, 1, #layout) or not L.integer(x, -60, 60) or not L.integer(z, -60, 0) then
		return
	end
	local dest = table.clone(layout)
	local from = table.clone(layout[i])
	dest[i] = from
	for j, p in layout do
		if i ~= j and math.abs(x - p.x) <= 14 and math.abs(z - p.z) <= 14 then
			dest[j] = table.clone(p)
			dest[j].x, dest[j].z = from.x, from.z
			from.x, from.z = p.x, p.z
			return dest, j
		end
	end
	if not clear(layout, i, x, z) then
		return
	end
	for _, list in { decor or {}, tiles or {} } do
		for _, d in list do
			if math.abs(d.x - x) < 17 and math.abs(d.z - z) < 17 then
				return
			end
		end
	end
	from.x, from.z = x, z
	return dest
end
function L.garden(x,z)
	return L.integer(x,-48,48) and math.abs(x)>=30 and L.integer(z,-96,-78)
end
function L.cell(x, z, annex)
	if ((L.integer(x, -72, 72) and L.integer(z, -72, 72)) or (annex and L.garden(x,z))) and x % 6 == 0 and z % 6 == 0 then
		return x .. "_" .. z
	end
end
function L.free(animals, pens, preferred)
	local counts = table.create(pens, 0)
	for _, a in animals do
		counts[a.slot] += 1
	end
	if L.integer(preferred, 1, pens) and counts[preferred] < 2 then
		return preferred
	end
	return table.find(counts, 0) or table.find(counts, 1)
end
function L.front(p,dist,side)
 local r=(p.rot or 0)*math.pi/2
 return p.x+math.sin(r)*dist+math.cos(r)*(side or 0),p.z+math.cos(r)*dist-math.sin(r)*(side or 0)
end
-- The front edge extends past the rail so players can walk in without jumping.
L.dropRadius = 6
function L.inYard(pos)
	return math.abs(pos.X) <= 74 and pos.Z >= -75 and pos.Z <= 8 and math.abs(pos.Y) < 14
end
function L.dropDistance(p, pos)
	local x, z = L.front(p, 11)
	return math.sqrt((pos.X - x)^2 + (pos.Z - z)^2)
end
return L
