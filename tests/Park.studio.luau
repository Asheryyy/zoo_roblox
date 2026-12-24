-- Run on the Studio server during Play.
local construction = require(game.ServerScriptService.Server.Construction)
local park = workspace:WaitForChild("SafariPark", 10)
assert(park.Medallion and park.Print and park.Kerb)
for _, part in park:GetChildren() do
	assert(not part.CanCollide and not part.CanQuery and not part.CanTouch, part.Name)
end
for i, feature in {"Flower","Leaf","Cactus","Crest","Koi","Crest","Falls"} do
	local folder = Instance.new("Folder")
	construction.paint({layout={{habitat=i,rot=i%4,color=1}}},1,folder,CFrame.identity)
	assert(folder:FindFirstChild(feature) and folder.Habitat and not folder:FindFirstChild("Rail"), feature)
	for _, part in folder:GetChildren() do
		assert(not part.CanCollide and not part.CanQuery, part.Name)
	end
	folder:Destroy()
end
return "7 habitats OK"
