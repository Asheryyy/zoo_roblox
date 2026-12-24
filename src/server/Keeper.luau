local TweenService = game:GetService("TweenService")
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local Keeper = {}

function Keeper.start(z, clean, notify)
	local npc = Instance.new("Model")
	npc.Name = "Keeper"
	local home = z.cf * CFrame.new(-17, 0, Zoo.PLOT_SIZE / 2 + 1)
	local function block(name, size, offset, color)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = name, size, color
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.CFrame = home * CFrame.new(offset)
		p.Parent = npc
		return p
	end
	local v, rgb = Vector3.new, Color3.fromRGB
	local shirt = rgb(32, 126, 107)
	local torso = block("Uniform", v(2, 2, 1), v(0, 2.5, 0), shirt)
	block("Head", v(1.6, 1.5, 1.4), v(0, 4.2, 0), rgb(233, 172, 118))
	block("Brim", v(2.8, 0.24, 2.4), v(0, 4.95, 0), rgb(244, 198, 114))
	block("Hat", v(1.8, 0.65, 1.6), v(0, 5.3, 0), shirt)
	for _, s in { -1, 1 } do
		block("Eye", v(0.18, 0.24, 0.12), v(s * 0.32, 4.24, -0.71), rgb(42, 32, 34))
		block("Leg", v(0.8, 1.6, 0.85), v(s * 0.5, 0.8, 0), rgb(76, 71, 65))
		block("Arm", v(0.5, 1.75, 0.8), v(s * 1.22, 2.55, 0), shirt)
	end
	block("Handle", v(0.16, 4, 0.16), v(1.4, 2.4, -0.43), rgb(134, 83, 41))
	block("Brush", v(1.45, 0.6, 0.72), v(1.4, 0.35, -0.43), rgb(255, 195, 90))
	npc.Parent = z.model
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Nhân viên vệ sinh"
	prompt.ActionText = "Thuê lâu dài $" .. Zoo.KEEPER_COST
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 1
	prompt.Enabled = not z.keeper
	prompt.Parent = torso
	prompt.Triggered:Connect(function(player)
		if player ~= z.player or z.keeper or not z.ready then
			return
		end
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - torso.Position).Magnitude > 12 then
			return
		end
		if not next(z.animals) then
			notify(torso.Position, "Mua thú trước khi thuê nhé")
			return
		end
		if z.cash.Value < Zoo.KEEPER_COST then
			notify(torso.Position, "Cần $" .. Zoo.KEEPER_COST)
			return
		end
		z.keeper = true
		z.cash.Value -= Zoo.KEEPER_COST
		prompt.Enabled = false
		notify(torso.Position, "Đã thuê nhân viên!")
	end)

	local pose = Instance.new("CFrameValue")
	pose.Value = home
	pose.Parent = npc
	pose.Changed:Connect(function(cf)
		npc:PivotTo(cf)
	end)
	-- Fix the pivot at the feet, independent of the hat and broom.
	npc.WorldPivot = home
	local function walk(to)
		local delta = to - pose.Value.Position
		if not npc.Parent or delta.Magnitude < 0.1 then
			return
		end
		local target = CFrame.lookAt(to, to + delta)
		local tween =
			TweenService:Create(pose, TweenInfo.new(delta.Magnitude / 13, Enum.EasingStyle.Linear), { Value = target })
		tween:Play()
		tween.Completed:Wait()
	end
	task.spawn(function()
		while npc.Parent and z.model.Parent do
			local pile = z.keeper and z.model.Poop:GetChildren()[1]
			if pile then
				-- Follow the central aisle and sweep from the front rail of the nearest pen.
				
				local x,row=require(game.ReplicatedStorage.Shared.Layout).front(z.layout[pile:GetAttribute("Slot")],17)
				local aisle = z.cf * Vector3.new(0,0,row)
				local entry = z.cf * Vector3.new(0,0,60)
				walk(entry)
				walk(aisle)
				walk(z.cf * Vector3.new(x,0,row))
				if npc.Parent and pile.Parent == z.model.Poop then
					clean(z, pile.Name)
				end
				walk(aisle)
				walk(entry)
			elseif z.keeper then
				walk(home.Position)
				if npc.Parent then
					pose.Value = home
				end
			end
			task.wait(3)
		end
	end)
end

return Keeper
