-- Builds decor Parts. Shared so the client's placement preview matches what the server places.
local Zoo = require(script.Parent.Zoo)

local DecorPart = {}

-- floorCF: position on the ground + yaw. Returns the part's CFrame.
function DecorPart.cframe(id, floorCF)
	local d = Zoo.DecorById[id]
	local height = d.shape == "Cylinder" and d.size[1] or d.size[2]
	local cf = floorCF + Vector3.new(0, height / 2, 0)
	if d.shape == "Cylinder" then
		cf *= CFrame.Angles(0, 0, math.rad(90)) -- Roblox cylinders lie along X; stand it up
	end
	return cf
end

function DecorPart.make(id, floorCF)
	local d = Zoo.DecorById[id]
	local p = Instance.new("Part")
	p.Anchored = true
	p.Shape = Enum.PartType[d.shape]
	p.Size = Vector3.new(d.size[1], d.size[2], d.size[3])
	p.CFrame = DecorPart.cframe(id, floorCF)
	p.Color = Color3.fromRGB(d.color[1], d.color[2], d.color[3])
	p.Material = Enum.Material[d.material]
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if d.material == "Neon" then
		local light = Instance.new("PointLight")
		light.Range = 16
		light.Brightness = 2
		light.Parent = p
	end
	if id == "Fountain" then
		local water = Instance.new("ParticleEmitter")
		water.EmissionDirection = Enum.NormalId.Right -- the cylinder is stood up, so its +X face points up
		water.Color = ColorSequence.new(Color3.fromRGB(170, 220, 255))
		water.LightEmission = 0.3
		water.Size = NumberSequence.new(0.6, 0.2)
		water.Transparency = NumberSequence.new(0.2, 1)
		water.Lifetime = NumberRange.new(0.8, 1.1)
		water.Speed = NumberRange.new(14, 18)
		water.SpreadAngle = Vector2.new(12, 12)
		water.Acceleration = Vector3.new(0, -35, 0)
		water.Rate = 60
		water.Parent = p
	end
	return p
end

return DecorPart
