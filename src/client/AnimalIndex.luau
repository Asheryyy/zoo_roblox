local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local reveal = require(script.Parent.BreedReveal)
local rgb, px = Color3.fromRGB, UDim2.fromOffset
local ink, white, dark = rgb(16, 9, 19), rgb(255, 252, 255), rgb(42, 43, 57)
local blue, green, gold = rgb(52, 169, 255), rgb(110, 243, 79), rgb(255, 193, 65)
local vi = game.LocalizationService.RobloxLocaleId:sub(1, 2) == "vi"
local groups = {
	{ title = vi and "Thế giới" or "World", icon = "🌎", art = "🏝️", color = gold, animals = {} },
	{ title = vi and "Thám hiểm" or "Safari", icon = "🧭", art = "🌋", color = green, animals = {} },
	{ title = vi and "Đặc biệt" or "Special", icon = "⭐", art = "🏰", color = rgb(185, 120, 255), animals = {} },
}
for _, k in Zoo.Animals do
	table.insert(groups[k.region and 2 or k.hidden and 3 or 1].animals, k)
end

local function box(parent, name, x, y, w, h, color, r, class)
	local b = Instance.new(class or "Frame")
	b.Name, b.Position, b.Size = name, px(x, y), px(w, h)
	b.BorderSizePixel = 0
	if color then
		b.BackgroundColor3 = color
	else
		b.BackgroundTransparency = 1
	end
	if b:IsA("TextButton") then
		b.Text = ""
	end
	if r then
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, r)
	end
	b.Parent = parent
	return b
end

local function outline(b, color, width)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness = color, width
	if b:IsA("TextButton") then
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end
	s.Parent = b
	return s
end

local function tile(parent, name, x, y, w, h, color, button)
	local b = box(parent, name, x, y, w, h, color, 19, button and "TextButton")
	outline(b, ink, 4)
	local g = Instance.new("UIGradient", b)
	g.Rotation = 90
	g.Color = ColorSequence.new(color:Lerp(white, 0.34), color:Lerp(ink, 0.32))
	b.BackgroundColor3 = white
	for i = 15, w - 10, 26 do
		for j = 15, h - 10, 26 do
			local dot = box(b, "Stud", i - 5, j - 5, 11, 11, white, 2)
			dot.BackgroundTransparency = 0.89
			outline(dot, ink, 1.5).Transparency = 0.91
		end
	end
	return b
end

local function label(parent, name, value, x, y, w, h, color)
	local t = box(parent, name, x, y, w, h, nil, nil, "TextLabel")
	t.Text, t.TextColor3, t.TextScaled = value, color or white, true
	t.Font = Enum.Font.FredokaOne
	t.ZIndex = 8
	outline(t, ink, math.clamp(h * 0.091, 2, 5))
	return t
end

local function progress(parent, name, x, y, w, h, n, total, title)
	local bar = box(parent, name, x, y, w, h, ink, 16)
	outline(bar, ink, 4)
	if n > 0 then
		local fill = box(bar, "Fill", 0, 0, w * n / total, h, white, 16)
		local gradient = Instance.new("UIGradient", fill)
		gradient.Color = ColorSequence.new(rgb(243, 255, 113), green)
		gradient.Rotation = 90
	end
	label(bar, "Count", title .. n .. "/" .. total, 4, 4, w - 8, h - 8)
end

local function style(k)
	if k.rarity then
		return Color3.fromRGB(table.unpack(Zoo.RarityById[k.rarity].color)),
			vi and Zoo.RarityById[k.rarity].label or k.rarity:gsub("^%l", string.upper)
	end
	if k.region then
		return blue, vi and "Thám hiểm" or "Safari"
	end
	if k.price > Zoo.EGG_POOL_MAX_PRICE then
		return green, vi and "Cao cấp" or "Premium"
	end
	return rgb(145, 167, 212), vi and "Thường" or "Common"
end

return function(gui, zooModel, discoveredList)
	if gui:FindFirstChild("AnimalIndex") then
		return
	end
	local overlay = box(gui, "AnimalIndex", 0, 0, 0, 0, ink, nil, "TextButton")
	overlay.AutoButtonColor = false
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 0.32
	overlay.ZIndex = 50
	local root = box(overlay, "Window", 0, 0, 1000, 620, rgb(25, 25, 36), 25)
	root.Active = true
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	outline(root, ink, 6)
	local scale = Instance.new("UIScale", root)
	local function resize()
		local size = overlay.AbsoluteSize
		scale.Scale = math.min(size.X / 1030, size.Y / 650)
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	tile(root, "Header", 0, 0, 1000, 82, blue)
	label(root, "Title", "Animal Index", 25, 8, 300, 63)
	local close = tile(root, "Close", 926, 10, 61, 61, rgb(255, 79, 25), true)
	label(close, "X", "×", 5, -4, 51, 65)
	close.Activated:Connect(function()
		overlay:Destroy()
	end)

	local page = box(root, "Page", 0, 95, 1000, 520)
	local current, selected = 1, nil
	local function draw()
		page:ClearAllChildren()
		local known = {}
		for _, name in discoveredList() do
			known[name] = true
		end
		local total, count = 0, 0
		local group = groups[current]
		for _, k in Zoo.Animals do
			if known[k.name] then
				total += 1
			end
		end
		for _, k in group.animals do
			if known[k.name] then
				count += 1
				selected = selected or k
			end
		end
		selected = selected or group.animals[1]
		for i, g in groups do
			local tab = tile(page, "Tab" .. i, 15 + (i - 1) * 234, 4, 225, 56, i == current and blue or dark, true)
			label(tab, "Name", g.icon .. "  " .. g.title, 6, 10, 213, 34)
			tab.Activated:Connect(function()
				if i ~= current then
					current, selected = i, nil
					draw()
				end
			end)
		end
		local board = box(page, "Board", 15, 74, 694, 364, dark, 19)
		outline(board, ink, 5)
		local banner = tile(board, "Biome", 10, 10, 148, 344, group.color)
		banner.UIStroke.Color = white
		label(banner, "Title", group.title, 4, 20, 140, 36)
		label(banner, "Art", group.art, 4, 90, 140, 150)
		label(banner, "Percent", math.floor(100 * count / #group.animals) .. "%", 4, 272, 140, 40)
		local grid = box(board, "Cards", 164, 3, 526, 305, nil, nil, "ScrollingFrame")
		grid.ScrollBarThickness = 5
		grid.ScrollBarImageColor3 = white
		grid.CanvasSize = px(0, math.ceil(#group.animals / 4) * 150 + 4)
		local detail
		local highlight
		local function selectCard(k, card)
			if highlight then
				highlight.Color = ink
			end
			highlight = card.UIStroke
			highlight.Color = white
			selected = k
			if detail then detail:Destroy() end
			detail = box(page, "Detail", 723, 4, 263, 501, dark, 21)
			outline(detail, ink, 5)
			local color, rank = style(k)
			local found = known[k.name]
			local view = tile(detail, "Preview", 11, 11, 241, 168, color)
			reveal.card(view, Zoo.newAnimal(k), not found)
			label(detail, "Name", found and k.label or "???", 6, 187, 251, 39)
			label(detail, "Rank", rank, 6, 230, 251, 27, color:Lerp(white, 0.4))
			local info = tile(detail, "Source", 10, 273, 243, 121, rgb(60, 61, 81))
			local source = k.region and "🧭 " .. (vi and "Vùng " or "Region ") .. k.region
				or k.hidden and "🥚 " .. (vi and "Trứng" or "Eggs")
				or "🛒 $" .. k.price
			label(info, "Method", source, 5, 16, 233, 40)
			label(info, "Appeal", "⭐ Sức hút +" .. k.appeal, 6, 68, 231, 30, gold)
			local state = tile(detail, "Status", 11, 409, 241, 79, found and green or rgb(143, 142, 158))
			label(state, "Text", found and "✓ Đã mở" or (vi and "ĐANG KHÓA" or "LOCKED"), 6, 17, 229, 42)
		end
		for i, k in group.animals do
			local color, rank = style(k)
			local card =
				tile(grid, k.id, 7 + ((i - 1) % 4) * 128, 6 + math.floor((i - 1) / 4) * 150, 117, 138, color, true)
			local view = box(card, "Model", 0, 14, 117, 109)
			reveal.card(view, Zoo.newAnimal(k), not known[k.name])
			view.Turn:Destroy()
			label(card, "Name", known[k.name] and k.label or "???", 4, 6, 109, 24)
			label(card, "Rank", rank, 3, 110, 111, 23)
			card.Activated:Connect(function()
				selectCard(k, card)
			end)
			if selected == k then
				selectCard(k, card)
			end
		end
		progress(board, "Progress", 170, 316, 512, 34, count, #group.animals, "")
		progress(page, "Total", 16, 454, 692, 51, total, #Zoo.Animals, "📘  Đã mở  ")
	end
	local connection = zooModel:GetAttributeChangedSignal("Discovered"):Connect(draw)
	overlay.Destroying:Once(function()
		connection:Disconnect()
	end)
	draw()
end
