local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local Animal = require(RS.Shared.AnimalModel)
local Zoo = require(RS.Shared.Zoo)
local Skin = require(script.Parent.ZooSkin)
local player = Players.LocalPlayer
local px = UDim2.fromOffset
local V = Vector3.new
local Activities = require(script.Parent:WaitForChild("Lessons"))
local Layout = require(RS.Shared.Layout)
local Guide = {}
-- One lightweight, local display per carrier. Authoritative ownership lives on the server.
local held = {}
local function carrier(p)
	local function refresh()
		if held[p] then
			held[p]:Destroy()
			held[p] = nil
		end
		local kind = Zoo.AnimalById[p:GetAttribute("HoldingPet")]
		if not kind or not p.Parent then
			return
		end
		local pet = Zoo.newAnimal(kind)
		local model = Animal.build(pet.look, pet.color, 1, false, false)
		local size = model:GetExtentsSize()
		model:ScaleTo(2.65 / math.max(size.X, size.Y, size.Z))
		model.Name = "InHand_" .. p.UserId
		model.Parent = workspace
		held[p] = model
	end
	p:GetAttributeChangedSignal("HoldingPet"):Connect(refresh)
	refresh()
end
local function hands()
	Players.PlayerAdded:Connect(carrier)
	for _, p in Players:GetPlayers() do
		carrier(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		if held[p] then
			held[p]:Destroy()
			held[p] = nil
		end
	end)
	Run.RenderStepped:Connect(function()
		for p, m in held do
			local c = p.Character
			local root = c and c:FindFirstChild("HumanoidRootPart")
			local hand = c and (c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm"))
			if root and hand then
				local loc = root.CFrame:PointToObjectSpace(hand.Position)
				m:PivotTo(
					root.CFrame
						* CFrame.new(loc.X, math.max(-0.8, loc.Y + 0.15), math.min(-0.95, loc.Z - 0.45))
						* CFrame.Angles(0, math.pi + 0.35, 0)
				)
			else
				m:PivotTo(CFrame.new(0, -500, 0))
			end
		end
	end)
end
local function widget(parent, name, w, h, color)
	local b = Instance.new("TextButton")
	b.Name = name
	b.BackgroundColor3 = color
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Size = px(w, h)
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Skin.ink
	b.TextSize = 17
	b.ZIndex = 25
	b.Parent = parent
	return Skin.round(b, 16, 2)
end
function Guide.start(gui, ui, z, call, selected)
	hands()
	local quick, offer
	local shortcut = widget(ui.root, "NextAction", 292, 60, Skin.gold)
	shortcut.AnchorPoint = Vector2.new(0.5, 1)
	shortcut.Position = UDim2.new(0.5, 0, 1, -105)
	shortcut.TextSize = 21
	shortcut.Visible = false
	local function nextAction(step, list)
		if step == "Breed" and z:GetAttribute("FirstCross") and #list == 2 and #selected == 0 then
			if list[1]:GetAttribute("AnimalName") ~= list[2]:GetAttribute("AnimalName") then
				table.sort(list, function(a, b)
					return tonumber(a.Name) < tonumber(b.Name)
				end)
				return "🧬  Lai thú  •  Miễn phí", "Breed", list[1].Name, list[2].Name
			end
		elseif step == "Exhibit" then
			return "⭐  Trưng bày   +50% 🎟️", "Exhibit", z:GetAttribute("TutorialTarget")
		elseif step == "Expand" then
			return "🔓  Mở rộng chuồng   $" .. Zoo.penPrice(z:GetAttribute("Pens")), "BuyPen"
		elseif step == "Done" then
			local baby = z.Animals:FindFirstChild(z:GetAttribute("NewHybrid") or "")
			if baby and baby:GetAttribute("Shown") then
				return "⭐  Trưng bày   +50% 🎟️", "Exhibit", baby.Name
			end
			local caught = z.Animals:FindFirstChild(z:GetAttribute("Caught") or "")
			if caught then
				local partner
				for _,pet in list do
					if pet:GetAttribute("AnimalName") ~= caught:GetAttribute("AnimalName")
						and (not partner or (pet:GetAttribute("BreedAt") or 0)<(partner:GetAttribute("BreedAt") or 0)) then
						partner=pet
					end
				end
				if partner then return "🧬  Lai thú  →", "Pair", caught.Name, partner.Name end
			end
			if #list >= z:GetAttribute("Pens")*2 then
				local pens=z:GetAttribute("Pens")
				if pens<Zoo.MAX_ANIMALS and player.leaderstats.Cash.Value>=Zoo.penPrice(pens) then
					return "🔓  Mở rộng chuồng   $" .. Zoo.penPrice(pens), "BuyPen"
				end
				return "📦  Cất bớt thú", "StoreMenu"
			end
			local left=math.ceil((z:GetAttribute("CatchReady") or 0)-workspace:GetServerTimeNow())
			if left>0 then return "🐾  "..left.."s    •    📘 Sổ", "Book" end
			return "🐾  Bắt thú  →", "GoPlaza"
		end
	end
	shortcut.Activated:Connect(function()
		local _, key, a, b = nextAction(z:GetAttribute("Tutorial"), z.Animals:GetChildren())
		if shortcut.Visible and key and shortcut:GetAttribute("Action") == key then
			if key == "Pair" or key == "StoreMenu" or key == "Book" then
				table.clear(selected)
				if a and b then selected[1],selected[2]=a,b end
				ui.openPets(key=="Book")
			else
				call(key, a, b)
			end
		end
	end)
	local cancel = widget(gui, "ReturnPet", 126, 37, Skin.cream)
	cancel.Text = "Trả thú"

	cancel.Visible = false
	local arrow = Instance.new("TextLabel")
	arrow.Name = "GuideArrow"
	arrow.Size = px(56, 56)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Text = "⬇"
	arrow.TextSize = 44
	arrow.Font = Enum.Font.GothamBlack
	arrow.BackgroundTransparency = 1
	arrow.TextColor3 = Skin.gold
	arrow.TextStrokeColor3 = Skin.ink
	arrow.TextStrokeTransparency = 0
	arrow.ZIndex = 30
	arrow.Parent = gui
	local markers = {}
	local layout
	local function reload()
		layout = Http:JSONDecode(z:GetAttribute("Layout") or "[]")
	end
	reload()
	z:GetAttributeChangedSignal("Layout"):Connect(reload)
	local entering, enteredAt
	cancel.Activated:Connect(function()
		call("ReturnPet")
	end)
	local function closeShop()
		entering = nil
		if player:GetAttribute("HoldingPet") then
			ui.tracked = nil
			ui.setOpen(false)
		end
	end
	player:GetAttributeChangedSignal("HoldingPet"):Connect(closeShop)
	closeShop()
	local function point(pos, rotation)
		arrow.Visible = true
		arrow.Position = px(pos.X - gui.AbsolutePosition.X, pos.Y - gui.AbsolutePosition.Y)
		arrow.Rotation = rotation
	end
	local rings = {}
	local function showRing(i, p, bob)
		local ring = rings[i]
		if not ring then
			ring = Instance.new("Part")
			ring.Name = "DropRing" .. i
			ring.Anchored = true
			ring.CanCollide, ring.CanQuery, ring.CanTouch = false, false, false
			ring.Transparency = 1
			ring.Size = V(Layout.dropRadius * 2, 0.05, Layout.dropRadius * 2)
			local surface = Instance.new("SurfaceGui", ring)
			surface.Face = Enum.NormalId.Top
			surface.LightInfluence = 0
			surface.CanvasSize = Vector2.new(256, 256)
			surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			local disc = Instance.new("Frame", surface)
			disc.Position = UDim2.fromScale(0.025, 0.025)
			disc.Size = UDim2.fromScale(0.95, 0.95)
			disc.BackgroundColor3 = Skin.mint
			Instance.new("UICorner", disc).CornerRadius = UDim.new(0.5, 0)
			local rim = Instance.new("UIStroke", disc)
			rim.Color = Color3.fromRGB(55, 255, 162)
			rim.Thickness = 11
			ring.Parent = workspace
			rings[i] = ring
		end
		local x, y = Layout.front(p, 11)
		ring.CFrame = z.Ground.CFrame * CFrame.new(x, 0.74, y)
		ring.SurfaceGui.Frame.BackgroundTransparency = 0.67 + bob * 0.025
		ring.SurfaceGui.Enabled = true
	end
	local function marker(i)
		if markers[i] then
			return markers[i]
		end
		local b = Instance.new("BillboardGui")
		b.Name = "PenTarget" .. i
		b.Adornee = z.Ground
		b.AlwaysOnTop = true
		b.Size = px(62, 35)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundColor3 = Skin.mint
		label.Font = Enum.Font.GothamBold
		label.TextSize = 15
		label.TextColor3 = Skin.ink
		label.Text = "🐾 " .. i
		label.Parent = b
		Skin.round(label, 12, 2)
		b.Parent = gui
		markers[i] = b
		return b
	end
	local busyUntil = 0
	RS.ZooFx.OnClientEvent:Connect(function(k, value)
		if k == "GuideDone" then
			Activities.finish(value)
		end
		if k == "ExhibitTicket" then
			ui.notify("Vé xem thú lai +" .. value .. " vàng • Đã gồm 50% thưởng")
			return
		end
		if k ~= "FirstPet" then
			return
		end
		busyUntil = os.clock() + 2
		local win = widget(gui, "WelcomeReward", 298, 56, Skin.gold)
		win.Text = "♥ Vuốt ve lần đầu   +" .. value .. " vàng"
		win.Position = UDim2.fromScale(0.5, 0.3)
		local zoom = Instance.new("UIScale", win)
		zoom.Scale = 0.35
		game:GetService("TweenService"):Create(zoom, TweenInfo.new(0.42, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		task.delay(2, function()
			win:Destroy()
		end)
	end)
	local last = 0
	local trail = {}
	for i = 1, 7 do
		local pair = {}
		for _, side in { -1, 1 } do
			local part = Instance.new("Part")
			part.Name = "TutorialArrow"
			part.Anchored = true
			part.CanQuery = false
			part.CanCollide = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = Skin.gold
			part.Size = V(0.46, 0.16, 2.2)
			part.Transparency = 1
			part.Parent = workspace
			pair[side] = part
		end
		trail[i] = pair
	end
	local showing = false
	local function lead(pos, goal, now)
		local distance = (goal - pos).Magnitude
		if distance < 5 then
			return
		end
		local base = CFrame.lookAt(pos, goal)
		for i, pair in trail do
			local d = 4 + (i - 1) * 5 + now * 5 % 5
			for side, part in pair do
				if d < distance then
					part.CFrame = base * CFrame.new(side * 0.68, 0, -d) * CFrame.Angles(0, side * 0.7, 0)
					part.Transparency = 0.08 + 0.5 * (d / 40) ^ 2
				end
			end
		end
		showing = true
	end
	local beacon = Instance.new("Highlight")
	beacon.Name = "ActivityTarget"
	beacon.FillColor = Skin.gold
	beacon.FillTransparency = 0.65
	beacon.OutlineColor = Skin.cream
	beacon.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	beacon.Parent = workspace
	local function project(goal, bob)
		local camera = workspace.CurrentCamera
		local v, on = camera:WorldToViewportPoint(goal)
		local dir = Vector2.new(v.X, v.Y) - camera.ViewportSize * 0.5
		if on and v.Y > 80 then
			point(Vector2.new(v.X, v.Y + bob), 0)
		else
			if v.Z < 0 then
				dir = -dir
			end
			if dir.Magnitude < 0.01 then
				dir = Vector2.yAxis
			end
			point(
				camera.ViewportSize * 0.5 + dir.Unit * (gui.AbsoluteSize.Y * 0.22 + bob),
				math.deg(math.atan2(-dir.X, dir.Y))
			)
		end
	end
	local nextHint, hint, target, landmark = 0
	local function track(root, now, bob)
		if now >= nextHint then
			nextHint = now + 0.15
			hint, target, landmark = Activities.hint(z, ui, root.Position, selected)
		end
		local obj = target
		local button = typeof(obj) == "Instance" and obj:IsA("GuiObject") and obj
		if button then
			obj = landmark
		end
		local goal
		if typeof(obj) == "Vector3" then
			goal = obj
		elseif obj and obj.Parent then
			goal = obj:GetPivot().Position
			if obj.Name ~= "Plaza" then
				beacon.Adornee = obj
				beacon.Enabled = true
			end
		end
		local message = hint
		if goal then
			local distance = (goal - root.Position).Magnitude
			message = hint .. " • " .. math.floor(distance) .. " studs"
			local y = root.Position.Y - 2.6
			lead(V(root.Position.X, y, root.Position.Z), V(goal.X, y, goal.Z), now)
			if not button then
				project(goal + V(0, 4, 0), bob)
			end
		end
		if button and button.Parent and button.Visible then
			if button.Parent == ui.bar then
				point(button.AbsolutePosition + Vector2.new(button.AbsoluteSize.X / 2, -22 + bob), 0)
			elseif button.AbsolutePosition.X < 50 then
				point(
					button.AbsolutePosition + Vector2.new(button.AbsoluteSize.X + 22 + bob, button.AbsoluteSize.Y / 2),
					90
				)
			else
				point(button.AbsolutePosition + Vector2.new(-24 + bob, button.AbsoluteSize.Y * 0.5), -90)
			end
		end
		if ui.tracked ~= message then
			ui.tracked = message
			ui.goal.Text = message or ui.defaultGoal or ""
		end
		return hint ~= nil
	end
	Run.RenderStepped:Connect(function()
		local now = os.clock()
		if now - last < 0.04 then
			return
		end
		last = now
		if showing then
			for _, pair in trail do
				for _, part in pair do
					part.Transparency = 1
				end
			end
			showing = false
		end
		local holding = player:GetAttribute("HoldingPet")
		local step = z:GetAttribute("Tutorial")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local size = gui.AbsoluteSize
		local bob = math.sin(now * 6) * 5
		local bottom = ui.bar.AbsolutePosition.Y - gui.AbsolutePosition.Y
		cancel.Position = px(size.X * 0.5, bottom - 86)
		local enabled = gui.Enabled and root and not gui.Parent:FindFirstChild("ZooLoading") and now >= busyUntil
		arrow.Visible = false
		beacon.Enabled = false
		local tracking = enabled and not holding and (track(root, now, bob) or ui.open and ui.current == "Help")
		local direct = enabled and not tracking and not holding and not ui.open and not player:GetAttribute("Carrying")
		local kind = direct
			and (step == "Shop" or step == "Partner")
			and Zoo.AnimalById[z:GetAttribute("TutorialTarget")]
		if kind and kind ~= offer then
			if quick then
				quick:Destroy()
			end
			offer = kind
			quick = Skin.firstBuy(ui.root, kind)
			quick.Activated:Connect(function()
				call("BuyAnimal", kind.id)
			end)
		end
		if quick then
			quick.Visible = kind and true or false
		end
		local list = enabled and (step == "Breed" or step == "Done" or holding) and z.Animals:GetChildren()
		local title, key
		if direct then
			title, key = nextAction(step, list)
		end
		shortcut.Visible = title ~= nil
		if title and (shortcut:GetAttribute("Action") ~= key or key=="Book" or key=="BuyPen") then
			shortcut:SetAttribute("Action", key)
			shortcut.Text = title
		end
		cancel.Visible = enabled and holding ~= nil or false
		for _, ring in rings do
			ring.SurfaceGui.Enabled = false
		end
		for _, b in markers do
			b.Enabled = false
		end
		if not enabled then
			return
		end
		if tracking then
			if ui.current == "Help" and ui.open then
				arrow.Visible = false
			end
			return
		end
		if step == "Done" and not holding and not title then
			return
		end
		if not holding then
			if step == "Ticket" then
				local star = z.Animals:FindFirstChild(z:GetAttribute("Featured") or "")
				if star then
					project(star:GetPivot().Position + V(0, 6, 0), bob)
				end
				return
			end
			local mine = step == "Breed" or step == "Exhibit" or step == "Space"
			local tab = mine and "Mine" or "Animals"
			local target = ui.bar[tab]
			if direct then
				local buy = kind and quick or shortcut
				if buy.Visible then
					if kind then
						local pos = z.Ground.CFrame:PointToObjectSpace(root.Position)
						for i = 1, z:GetAttribute("Pens") or 0 do
							local p = layout[i]
							if p and Layout.dropDistance(p, pos) <= Layout.dropRadius then
								showRing(i, p, bob)
							end
						end
					end
					point(
						buy.AbsolutePosition + Vector2.new(buy.AbsoluteSize.X + 24 + bob, buy.AbsoluteSize.Y * 0.65),
						90
					)
					return
				end
			end
			if ui.open and ui.current == tab then
				local name = z:GetAttribute("TutorialTarget")
				if step == "Expand" then
					name = "BuyPen"
				elseif step == "Exhibit" then
					name = "Exhibit"
				elseif step == "Breed" then
					name = "Breed"
					local first = z.Animals:FindFirstChild(selected[1] or "")
					local second = z.Animals:FindFirstChild(selected[2] or "")
					if
						not first
						or not second
						or first:GetAttribute("AnimalName") == second:GetAttribute("AnimalName")
					then
						for _, m in list do
							if not first or m:GetAttribute("AnimalName") ~= first:GetAttribute("AnimalName") then
								name = "Pet" .. m.Name
								break
							end
						end
					end
				end
				target = name and ui.list:FindFirstChild(name, true)
				if not target then
					return
				end
				local y = target.AbsolutePosition.Y - ui.list.AbsolutePosition.Y
				if y < 0 or y + target.AbsoluteSize.Y > ui.list.AbsoluteSize.Y then
					local pos = ui.list.AbsolutePosition
						+ Vector2.new(ui.list.AbsoluteSize.X - 22, y < 0 and 24 or ui.list.AbsoluteSize.Y - 24)
					point(pos, y < 0 and 180 or 0)
					return
				end
			end
			local pos = target.AbsolutePosition
			point(Vector2.new(pos.X + target.AbsoluteSize.X * 0.5, pos.Y - 23 + bob), 0)
			return
		end
		local counts = {}
		for _, m in list do
			local i = m:GetAttribute("Slot")
			if i then
				counts[i] = (counts[i] or 0) + 1
			end
		end
		local dist = math.huge
		local slot
		local localPos = z.Ground.CFrame:PointToObjectSpace(root.Position)
		for i = 1, z:GetAttribute("Pens") or 0 do
			local p = layout[i]
			if not p or (counts[i] or 0) >= 2 then
				continue
			end
			local b = marker(i)
			local x, y = Layout.front(p, 11)
			b.StudsOffsetWorldSpace = z.Ground.CFrame:VectorToWorldSpace(V(x, 7, y))
			local d = Layout.dropDistance(p, localPos)
			if d < dist then
				dist = d
				slot = i
			end
		end
		if not slot then
			return
		end
		local p = layout[slot]
		showRing(slot,p,bob)
		markers[slot].Enabled = true
		local x, y = Layout.front(p, 11)
		local goal = z.Ground.CFrame:PointToWorldSpace(V(x, 0.85, y))
		lead(V(root.Position.X, goal.Y, root.Position.Z), goal, now)
		project(goal + V(0, 4, 0), bob)
		if not Layout.inYard(localPos) then
			entering = nil
		elseif entering ~= slot then
			-- Give character replication a moment to reach the server before the distance check.
			entering, enteredAt = slot, now
		elseif enteredAt and now - enteredAt >= 0.2 then
			enteredAt = nil
			task.spawn(call, "PlacePet", slot)
		end
	end)
end
return Guide
