-- Run on the Studio client after opening a menu tab.
local menu = game.Players.LocalPlayer.PlayerGui.ZooUI.HUD.Menu
local zoo = require(game.ReplicatedStorage.Shared.Zoo)
local counts = {
	["Mua thú"] = #zoo.ShopAnimals,
	["Trang trí"] = #zoo.Decor,
	["Trứng"] = #zoo.RARITIES,
}
assert(menu.Visible)
local actions = menu.Parent.Actions
if actions:FindFirstChild("Guard") then
	for _, button in actions:GetChildren() do
		if button:IsA("TextButton") then
			assert(button:FindFirstChild("Icon") and button.TextFits, button.Text)
			assert(button.AbsolutePosition.Y + button.AbsoluteSize.Y <= actions.AbsolutePosition.Y + actions.AbsoluteSize.Y + 1)
		end
	end
end
local count = 0
for _, v in menu.Content:GetDescendants() do
	if v.Name == "Portrait" then count += 1 end
	if v:IsA("TextLabel") or v:IsA("TextButton") then
		assert(v.TextFits, v.Text)
	end
end
local title = menu.Header.Title.Text
if menu.Content:FindFirstChild("Weekly") then
	for _, id in {"breed", "visits", "events"} do
		local row = menu.Content.Weekly[id]
		assert(row.Track and row.Count.Text:find("/"))
		assert(not (row:FindFirstChild("Done") and row:FindFirstChild("Claim")))
	end
	assert(menu.Content.Daily and menu.Content.Milestone and menu.Content.Collection and menu.Content.Perk)
end
local index = menu.Parent.Parent:FindFirstChild("AnimalIndex")
if index then
	local page = index.Window.Page
	local count = 0
	for _, card in page.Board.Cards:GetChildren() do
		local view = card.Model:FindFirstChildOfClass("ViewportFrame")
		assert(view.CurrentCamera and view:FindFirstChildOfClass("Model"))
		assert((card:FindFirstChild("Name").Text == "???") == (view.ImageColor3 == Color3.new()))
		count += 1
	end
	assert(count > 0 and page.Board.Progress.Count.Text:match("/" .. count .. "$"))
	assert(page.Total.Count.Text:match("/" .. #zoo.Animals .. "$"))
end
assert(not counts[title] or count == counts[title], title)
return title
