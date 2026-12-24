-- Keep player controls, collision and camera while showing the selected pet.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local A = {}
local V, C = Vector3.new, CFrame.new
local active = {}
local function cart()
	local model = Instance.new("Model")
	model.Name = "SafariCart"
	local function part(size, offset, col)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Size, p.CFrame, p.Color = size, C(offset), col
		p.Parent = model
	end
	local yellow, dark = Color3.fromRGB(255, 176, 49), Color3.fromRGB(20, 56, 64)
	part(V(4, 0.6, 5.6), V(0, 1, 0), yellow)
	part(V(4, 1.2, 1.8), V(0, 1.8, -2), yellow)
	part(V(4, 0.35, 5), V(0, 6, 0), dark)
	for _, s in { -1, 1 } do
		part(V(0.75, 0.48, 0.18), V(s * 1.3, 1.8, -2.9), Color3.new(1, 1, 0.8))
		for _, t in { -1, 1 } do
			part(V(0.18, 4.8, 0.18), V(s * 1.8, 3.6, t * 2.2), dark)
			part(V(0.8, 1.5, 1.5), V(s * 2, 0.75, t * 1.8), dark)
		end
	end
	model.WorldPivot = C()
	model.Parent = workspace
	return model
end
local function release(p)
	local rec = active[p]
	if not rec then
		return
	end
	if rec.car then
		rec.car:Destroy()
	end
	for obj, value in rec.hidden do
		if obj.Parent then
			obj.LocalTransparencyModifier = value
		end
	end
	active[p] = nil
end
local function update(p, now)
	local char = p.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local name = p:GetAttribute("CupPet")
	local driving = p:GetAttribute("ParkCart")
	local rec = active[p]
	if rec and (char ~= rec.char or rec.name ~= name or rec.driving ~= driving) then
		release(p)
		rec = nil
	end
	if not (name or driving) or not root or not hum then
		return
	end
	if not rec then
		rec = { char = char, name = name, driving = driving, hidden = {}, limbs = {} }
		if name then
			local arena = workspace:FindFirstChild("SafariCup")
			local m = arena and arena:FindFirstChild(name)
			if not m or not m.PrimaryPart then
				return
			end
			rec.model = m
			for _, part in char:GetDescendants() do
				if part:IsA("BasePart") or part:IsA("Decal") then
					rec.hidden[part] = part.LocalTransparencyModifier
				end
			end
			for _, part in m:GetChildren() do
				if part:GetAttribute("Swing") then
					table.insert(
						rec.limbs,
						{ part, m:GetPivot():ToObjectSpace(part.CFrame), part:GetAttribute("Swing") }
					)
				end
			end
		else
			rec.car = cart()
		end
		active[p] = rec
	end
	local ground = root.CFrame
		- V(0, hum.HipHeight + root.Size.Y * 0.5 + (hum.RigType == Enum.HumanoidRigType.R6 and 2 or 0), 0)
	if rec.car then
		rec.car:PivotTo(ground)
		return
	end
	if not rec.model.Parent then
		release(p)
		return
	end
	for part in rec.hidden do
		if part.Parent then
			part.LocalTransparencyModifier = 1
		end
	end
	local stride = math.sin(now * 16) * math.min(1, root.AssemblyLinearVelocity.Magnitude / 12)
	local turn = math.clamp(now - (p:GetAttribute("CupMove") or 0), 0, 1)
	local pose = ground * CFrame.Angles(0, math.pi + 2 * math.pi * turn, 0)
		+ V(0, math.abs(stride) * 0.25 + math.sin(turn * math.pi) * 3, 0)
	rec.model:PivotTo(pose)
	for _, limb in rec.limbs do
		local half = limb[1].Size.Y * 0.5
		limb[1].CFrame = pose * limb[2] * C(0, half, 0) * CFrame.Angles(stride * limb[3] * 0.55, 0, 0) * C(0, -half, 0)
	end
end
local function hideForeign(p)
	if not p:IsA("ProximityPrompt") then
		return
	end
	local owner = p:GetAttribute("Owner")
	if owner and owner ~= Players.LocalPlayer.UserId then
		p.Enabled = false
		p:GetPropertyChangedSignal("Enabled"):Connect(function()
			if p.Enabled then
				p.Enabled = false
			end
		end)
	end
end

function A.start()
	local collection = game:GetService("CollectionService")
	local nextCheck = 0
	workspace.DescendantAdded:Connect(hideForeign)
	for _, obj in workspace:GetDescendants() do
		hideForeign(obj)
	end
	Players.PlayerRemoving:Connect(release)
	RunService:BindToRenderStep("SafariActivities", Enum.RenderPriority.Camera.Value + 1, function()
		local now = workspace:GetServerTimeNow()
		if now >= nextCheck then
			nextCheck = now + .2
			local char = Players.LocalPlayer.Character
			if char then
				local pos = char:GetPivot().Position
				for _, gui in collection:GetTagged("ZooSign") do
					local icon, text = gui:FindFirstChild("Icon"), gui:FindFirstChild("TextLabel")
					if icon and text then
						local near = (gui.Parent.Position - pos).Magnitude < 10
						icon.Visible, text.Visible = not near, near
					end
				end
			end
		end
		for _, p in Players:GetPlayers() do
			update(p, now)
		end
	end)
	game.ReplicatedStorage:WaitForChild("ZooFx").OnClientEvent:Connect(function(kind, start)
		if kind == "CupStart" then
			task.wait(0.3)
			local char = Players.LocalPlayer.Character
			if not char then
				return
			end
			local pos = char:GetPivot().Position
			workspace.CurrentCamera.CFrame = CFrame.lookAt(pos + V(0, 9, 17), pos - V(0, 0, 10))
		end
	end)
end
return A
