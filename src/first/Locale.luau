local locale = game:GetService("LocalizationService").RobloxLocaleId
local original = setmetatable({}, {__mode = "k"})
if locale:sub(1, 2) == "vi" then return original end

local translate = require(script.Parent:WaitForChild("English"))
local screens = {ZooLoading=true, ZooUI=true, ZooAnnounce=true, BreedReveal=true, EggReveal=true}
local watched = setmetatable({}, {__mode = "k"})
local function watch(obj, property)
	local last
	local function update()
		local source = obj[property]
		if source == last then return end
		if property == "Text" then original[obj] = source end
		last = translate(source)
		if last ~= source then obj[property] = last end
	end
	obj:GetPropertyChangedSignal(property):Connect(update)
	update()
end

local function bind(obj)
	if watched[obj] then return end
	if obj:IsA("ProximityPrompt") then
		watch(obj, "ActionText")
		watch(obj, "ObjectText")
	elseif obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
		local screen = obj:FindFirstAncestorOfClass("ScreenGui")
		if screen and not screens[screen.Name] then return end
		obj.AutoLocalize = false
		watch(obj, obj:IsA("TextBox") and "PlaceholderText" or "Text")
	else
		return
	end
	watched[obj] = true
end

for _, root in {game.Players.LocalPlayer:WaitForChild("PlayerGui"), workspace} do
	root.DescendantAdded:Connect(bind)
	for _, obj in root:GetDescendants() do bind(obj) end
end
return original
