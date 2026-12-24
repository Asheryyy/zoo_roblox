-- Run on an isolated Play client with at least one animal.
local p = game.Players.LocalPlayer
local z = workspace.Zoos["Zoo_" .. p.UserId]
local client = p.PlayerScripts.Client
local copy = client.Notebook:Clone()
copy.Parent = client
local book = require(copy)
local reveal = require(client.BreedReveal)
local visits = 0
local open
local function card(data, shadow)
	local f = Instance.new("Frame")
	reveal.card(f, data, shadow)
	local view = f:FindFirstChildOfClass("ViewportFrame")
	assert(view and view.CurrentCamera and view:FindFirstChildOfClass("Model"))
	assert((view.ImageColor3 == Color3.new()) == shadow)
	f:Destroy()
	visits += 1
end
book.mount(z, function() end, function(title, col, fn)
	if title:find("Bảo tàng") then
		open = fn
	end
end, function() end, card, function() end)
book.open()
assert(open)
open()
book.open()
assert(visits > 0 and visits <= 6)
card({ look = { body = "Lion", head = "Penguin" }, gen = 1, color = { 140, 140, 150 } }, true)
copy:Destroy()
return visits
