-- Run on the Studio client during Play in an isolated command environment.
local p = game.Players.LocalPlayer
local z = workspace.Zoos["Zoo_" .. p.UserId]
local module = p.PlayerScripts.Client.Lessons:Clone()
module.Parent = p.PlayerScripts.Client
local A = require(module)
local hud = p.PlayerGui.ZooUI.HUD
local ui =
	{ bar = hud.Navigation, panel = hud.Menu, Home = hud.Help, Plaza = hud.Help, Lock = hud.Help, Slap = hud.Help }
local function menu()
	local b = {}
	A.menu(function(s)
		assert(#s > 0)
	end, function(s, color, click)
		assert(#s > 0 and color)
		table.insert(b, { s, click })
	end, function() end, function() end)
	return b
end
local total = 0
local root = menu()
for i = 2, #root do
	root[i][2]()
	local group = menu()
	for j = 2, #group do
		group[j][2]()
		local detail = menu()
		assert(detail[1][1] == "Bắt đầu chỉ dẫn")
		detail[1][2]()
		local hint, obj = A.hint(z, ui, z.Ground.Position, {})
		assert(hint and #hint > 0, group[j][1])
		if obj and typeof(obj) == "Instance" then
			assert(obj:IsA("GuiObject") or obj:IsA("PVInstance"))
		end
		total += 1
		local tracked = menu()
		assert(tracked[1][1]:find("Dừng"))
		tracked[1][2]()
		assert(not A.hint(z, ui, z.Ground.Position, {}))
		root[i][2]()
	end
	menu()[1][2]()
end
local park = Instance.new("Model", workspace)
local event = Instance.new("Folder", park)
event.Name = "ParkEvent"
event:SetAttribute("Kind", "Storm")
event:SetAttribute("Progress", "0/4")
park:SetAttribute("Tutorial","Done")
root[1][2]()
local _,target=A.hint(park,ui,z.Ground.Position,{})
assert(target==nil,"Optional park events must not divert the tutorial")
local _,wild=A.hint(park,ui,Vector3.zero,{})
assert(wild and wild:FindFirstChild("Catch"),"Guide to a wild animal at the plaza")
park:Destroy()
module:Destroy()
return total
