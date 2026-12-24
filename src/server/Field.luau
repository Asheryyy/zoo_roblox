-- Server-only helpers for physical activity stations.
local Rules = require(game.ReplicatedStorage.Shared.Progress)
local Career=require(script.Parent.Career)
local Field = {}
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
Field.ink = rgb(23, 57, 65)
Field.gold = rgb(255, 184, 64)
Field.mint = rgb(58, 193, 158)
Field.cream = rgb(255, 245, 203)
function Field.block(parent, name, size, cf, color, material, solid)
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Color = name, size, cf, color
	part.Anchored = true
	part.CanCollide = solid == true
	part.CanQuery = solid == true
	part.CanTouch = false
	part.CastShadow = false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end
function Field.folder(parent, name)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end
local signs = {
	Daily="🎯", Notice="🎉", CupBoard="🏆", Safari="🧭", Upgrade="⬆️", Port="🏝️", VIPClub="👑", Stop="🚆",
	Feeder="🥕", Vet="🩺", Guard="🛡️", Cafe="🍔", Shop="🎁", Hotel="🏨", Annex="🌳", Cart="🚗",
}
function Field.board(parent, name, cf, w, h, caption)
	local panel = Field.block(parent, name, V(w, h, 0.48), cf, Field.ink)
	Field.block(panel, "Trim", V(w + 0.32, 0.3, 0.65), cf * C(0, h / 2, 0), Field.gold)
	for _, side in { -1, 1 } do
		Field.block(
			panel,
			"Post",
			V(0.48, h / 2 + 1, 0.45),
			cf * C(w * 0.38 * side, -h * 0.66, 0),
			rgb(125, 78, 49),
			Enum.Material.Wood
		)
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.CanvasSize = Vector2.new(w * 55, h * 55)
	gui.LightInfluence = 0
	gui.Parent = panel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.9)
	label.Position = UDim2.fromScale(0.03, 0.05)
	label.BackgroundTransparency = 1
	label.TextColor3 = Field.cream
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextWrapped = true
	label.Text = caption
	label.Parent = gui
	local symbol = signs[name == "Sign" and parent.Name or name]
	if symbol then
		local icon = label:Clone()
		icon.Name = "Icon"
		icon.Text = symbol
		icon.Parent = gui
		label.Visible = false
		gui:AddTag("ZooSign")
	end
	return panel, label
end
function Field.root(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		return char:FindFirstChild("HumanoidRootPart"), hum
	end
end
function Field.tell(z, msg)
	if z.player.Parent then
		Field.fxTo(z.player, "Alert", msg)
	end
end
function Field.credit(z, key, species)
	if key=="events" or key=="visits" then Career.credit(z,key) end
	local reward = Rules.advance(z.progress, Rules.day(os.time()), key, species)
	if reward > 0 then
		z.cash.Value += reward
		Field.fxTo(
			z.player,
			"Text",
			z.player.Character and z.player.Character:GetPivot().Position + V(0, 5, 0) or z.center,
			"Nhiệm vụ +$" .. reward
		)
	end
end
function Field.prompt(z, part, title, action, callback, key, cooperative)
	local p = Instance.new("ProximityPrompt")
	p.ObjectText, p.ActionText = title, action
	p.HoldDuration = 0.38
	p.KeyboardKeyCode = key or Enum.KeyCode.E
	p.RequiresLineOfSight = false
	p.MaxActivationDistance = 9
	p:SetAttribute("Owner", not cooperative and z.userId or nil)
	p.Parent = part
	local ready = 0
	p.Triggered:Connect(function(player)
		local actor = Field.zoos[player]
		if
			not actor
			or (player ~= z.player and not cooperative)
			or not z.ready
			or not actor.ready
			or actor.exchanging
			or actor.racing
			or actor.pending
			or actor.mount
			or actor.riding
			or not p.Enabled
			or os.clock() < ready
		then
			return
		end
		local root = Field.root(player)
		if not root or not part:IsDescendantOf(z.model) or (root.Position - part.Position).Magnitude > 11 then
			return
		end
		ready = os.clock() + 0.45
		callback(p, root, actor)
	end)
	return p
end
function Field.pay(z, price)
	if z.cash.Value < price then
		Field.tell(z, "Thiếu $" .. (price - z.cash.Value))
		return false
	end
	z.cash.Value -= price
	return true
end
function Field.at(z, slot)
	for uid, a in z.animals do
		if a.slot == slot then
			return a, uid
		end
	end
end
function Field.person(parent, cf, color)
	Field.block(parent, "Coat", V(2, 2.3, 1), cf * C(0, 2.6, 0), color)
	Field.block(parent, "Head", V(1.5, 1.5, 1.35), cf * C(0, 4.35, 0), rgb(228, 167, 120))
	Field.block(parent, "Hat", V(2, 0.35, 1.8), cf * C(0, 5.15, 0.15), color)
	for _, s in { -1, 1 } do
		Field.block(parent, "Leg", V(0.72, 1.55, 0.8), cf * C(0.5 * s, 0.78, 0), Field.ink)
		Field.block(parent, "Eye", V(0.16, 0.2, 0.1), cf * C(0.31 * s, 4.4, 0.68), Field.ink)
	end
end
return Field
