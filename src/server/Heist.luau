-- Stolen animals return to their owner when the carrier is tagged.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Zoo = require(ReplicatedStorage.Shared.Zoo)
local AnimalModel = require(ReplicatedStorage.Shared.AnimalModel)

local Heist = {}
local ctx -- set by Heist.init: functions and state from the main server script
local carrying = {}
local stunnedUntil = {}
local bananas = {} -- [player] = live trap count
local function now()
	return workspace:GetServerTimeNow()
end

local function rootOf(player)
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

local function setSpeed(player, speed)
	local _, humanoid = rootOf(player)
	if humanoid then
		humanoid.WalkSpeed = speed
	end
end

-- weld every part of a visual above the carrier's head
local function attach(player, visual)
	local root = rootOf(player)
	visual:PivotTo(root.CFrame * CFrame.new(0, 4.5, 0))
	local parts = visual:IsA("BasePart") and { visual } or {}
	for _, d in visual:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	for _, p in parts do
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = root, p
		weld.Parent = p
	end
	visual.Parent = player.Character
end

local function carry(player, item)
	item.since = os.clock()
	carrying[player] = item
	attach(player, item.visual)
	setSpeed(player,Zoo.STEAL_CARRY_SPEED)
	player:SetAttribute("Carrying","🦁 "..item.a.name)
end

local function release(player)
	local item = carrying[player]
	carrying[player] = nil
	if item.visual then
		item.visual:Destroy()
	end
	setSpeed(player, Zoo.PLAYER_SPEED)
	player:SetAttribute("Carrying", nil)
	return item
end

local function ownerStillHere(item)
	return ctx.zoos[item.owner] == item.fromZoo
end

-- the animal goes back to its old pen; if that zoo is full it stays with whoever has it
local function returnAnimal(item)
	if ownerStillHere(item) and ctx.giveAnimal(item.fromZoo, item.a) then
		ctx.fxTo(item.owner, "Alert", "✅ Đã lấy lại " .. item.a.name .. "!")
		return true
	end
	return false
end

function Heist.recall(z)
	for carrier, item in carrying do
		if item.fromZoo == z and returnAnimal(item) then release(carrier) end
	end
end

-- carrier dies, leaves or gets tagged with nobody to hand it to
local function drop(player)
	local item = carrying[player]
	if not item then
		return
	end
	if returnAnimal(item) then release(player) end
end

local function tag(carrier)
	local item = carrying[carrier]
	if returnAnimal(item) then
		release(carrier)
		ctx.fxTo(carrier, "Alert", "🚓 Bị bắt! " .. item.a.name .. " đã về nhà cũ")
	end
end

-- slap or banana: the victim flies off and drops what they carry
local function knock(victim, from)
	local root = rootOf(victim)
	if not root then
		return
	end
	stunnedUntil[victim] = os.clock() + Zoo.KNOCK_STUN_SECONDS
	if carrying[victim] then
		local item = carrying[victim]
		drop(victim)
		if carrying[victim] == nil then
			ctx.fxTo(victim, "Alert", "💥 " .. item.a.name .. " chạy về nhà cũ!")
		end
	end
	local away = root.Position - from
	away = Vector3.new(away.X, 0, away.Z)
	ctx.fxTo(victim, "Knock", away.Magnitude > 0.1 and away.Unit or Vector3.xAxis)
	ctx.fx("Puff", root.Position)
end

local function deposit(player,item,own)
	if ctx.freeSlot(own) then
		release(player)
		item.a.pinned = false
		ctx.addAnimal(own, item.a)
		ctx.fxTo(player,"GuideDone","Steal")
		ctx.fxTo(player, "Alert", "🦹 Trộm thành công " .. item.a.name .. "!")
		if ownerStillHere(item) then
			ctx.fxTo(item.owner, "Alert", "😭 " .. player.DisplayName .. " đã trộm mất " .. item.a.name .. "!")
		end
	elseif not item.warnedFull then
		item.warnedFull = true
		ctx.fxTo(player, "Alert", "Hết chuồng trống! Bán bớt thú hoặc mở thêm chuồng")
	end
end

local function isLocked(z)
	return now() < (z.lockedUntil or 0)
end

local function steal(thief, z, uid)
	local own = ctx.zoos[thief]
	local a = z.animals[uid]
	if not own or own.exchanging or z.exchanging or own.trip or z.trip or own.pending or own.riding or own.racing or z.racing or own == z or not a or carrying[thief] then
		return
	end
	local root = rootOf(thief)
	if not a.shown or not root or (root.Position-a.penCenter).Magnitude > 12+a.fullReach then return end
	if not ctx.freeSlot(own) then
		ctx.fxTo(thief, "Alert", "📦 Cất bớt thú")
		return
	end
	if isLocked(z) then
		ctx.fxTo(thief, "Alert", "🔒 Sở thú này đang khóa cổng!")
		return
	end
	-- checked live, not from the 2s cache, so a newbie is never robbed
	if Zoo.isProtected(Zoo.totalAppeal(z.animals, z.decor)) then
		ctx.fxTo(thief, "Alert", "🐣 Sở thú người mới (dưới " .. Zoo.NEWBIE_STARS .. "⭐) được bảo vệ!")
		return
	end
	if z.progress.owned.Guard and now()>=(z.guardReady or 0) then
		z.guardReady=now()+90
		ctx.fxTo(thief,"Alert","Bảo vệ đã chặn bạn!")
		ctx.fxTo(z.player,"Alert","Bảo vệ đã giữ được "..a.name)
		return
	end
	ctx.removeAnimal(z, uid)
	local visual = AnimalModel.build(a.look, a.color, AnimalModel.scaleFor(a) * 0.5, a.mutant, a.rarity ~= nil, a.gen, a.mutation)
	carry(thief, { a = a, fromZoo = z, owner = z.player, visual = visual })
	ctx.fxTo(thief, "Alert", "🏃 Chạy về sở thú của bạn! Đừng để ai chạm vào")
	ctx.fxTo(z.player, "Robbed", thief.DisplayName, a.name) -- banner with a "go home" button
end

-- protected zoos show no steal prompts at all
function Heist.setProtected(z, protected)
	for _, a in z.animals do
		local prompt = a.part.PrimaryPart:FindFirstChild("StealPrompt")
		if prompt then
			prompt.Enabled = a.shown and not protected
		end
	end
end

-- called by addAnimal for every animal placed in a zoo
function Heist.onAnimalAdded(z, uid, a)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "StealPrompt"
	prompt.ActionText = "Trộm"
	prompt.ObjectText = a.name
	prompt.HoldDuration = Zoo.STEAL_HOLD_SECONDS
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Enabled = z.protected == false -- unknown yet counts as protected
	prompt.Triggered:Connect(function(thief)
		steal(thief, z, uid)
	end)
	prompt.Parent = a.part.PrimaryPart
end

local function wildAnimals()
	local habitat = Instance.new("Folder",workspace)
	habitat.Name = "Wildlife"
	local kinds = {"Tiger","Parrot","Zebra","Penguin","Monkey"}
	for i=1,3 do
		local pos = Vector3.new((i-2)*15,.6,i==2 and -13 or -5)
		local pad = Instance.new("Part")
		pad.Name, pad.Shape = "Meadow", Enum.PartType.Cylinder
		pad.Size = Vector3.new(.25,12,12)
		pad.Anchored, pad.CanCollide = true,false
		pad.Material, pad.Color = Enum.Material.Grass, Color3.fromRGB(115,211,116)
		pad.CFrame = CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2)
		pad.Parent = habitat
		local index = i
		local function spawnWild()
			local kind = Zoo.AnimalById[kinds[index]]
			local data = Zoo.newAnimal(kind)
			local model = AnimalModel.build(data.look,data.color,1,false,false)
			model.Name = kind.id
			model:PivotTo(CFrame.lookAt(pos,pos+pos.Unit))
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ActionText, prompt.ObjectText = "Catch", "Bắt thú", kind.label
			prompt.HoldDuration, prompt.MaxActivationDistance = .6, 10
			prompt.RequiresLineOfSight = false
			prompt.Parent = model.PrimaryPart
			prompt.Triggered:Connect(function(player)
				local z = ctx.zoos[player]
				local root,hum = rootOf(player)
				if not z or not z.ready or not root or not hum or hum.Health<=0 or not prompt.Enabled
					or (root.Position-pos).Magnitude>11 or carrying[player] or z.pending or z.trip
					or z.racing or z.exchanging or z.mount or z.riding or z.onIsland then return end
				if (z.model:GetAttribute("CatchReady") or 0)>now() then
					ctx.fxTo(player,"Alert","⏳ "..math.ceil(z.model:GetAttribute("CatchReady")-now()).."s")
					return
				end
				if not ctx.freeSlot(z) then
					ctx.fxTo(player,"Alert","📦 Cất bớt thú")
					return
				end
				prompt.Enabled=false
				z.model:SetAttribute("CatchReady",now()+60)
				ctx.addAnimal(z,data)
				z.model:SetAttribute("Caught",data.part.Name)
				z.model:SetAttribute("NewHybrid",nil)
				ctx.fx("Birth",pos+Vector3.yAxis*2, pad.Color)
				ctx.actions.Visit(z,z.userId)
				ctx.fxTo(player,"Alert","✓ "..kind.label)
				model:Destroy()
				index = (index+2)%#kinds+1
				task.delay(6,spawnWild)
			end)
			model.Parent = habitat
		end
		spawnWild()
	end
end

local function buildPlaza()
	local floor = Instance.new("Part")
	floor.Name = "Plaza"
	floor.Shape = Enum.PartType.Cylinder
	floor.Size = Vector3.new(0.4, Zoo.PLAZA_RADIUS * 2, Zoo.PLAZA_RADIUS * 2)
	floor.CFrame = CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90))
	floor.Anchored = true
	floor.Color = Color3.fromRGB(200, 190, 170)
	floor.Material = Enum.Material.Slate
	floor.Parent = workspace
	local sign = Instance.new("Part")
	sign.Name = "PlazaSign"
	sign.Anchored = true
	sign.CanCollide = false
	sign.Transparency = 1
	sign.Position = Vector3.new(0, 14, 0)
	sign.Parent = workspace
	local signGui = ctx.billboard(sign, "🐾  Bắt thú", 0).Parent
	signGui.Size = UDim2.fromOffset(160, 36)
	signGui.MaxDistance = 85
	wildAnimals()
end

function Heist.init(context)
	ctx = context
	buildPlaza()

	function ctx.actions.GoPlaza(z)
		local char = z.player.Character
		if not char then
			return false, "Chưa có nhân vật"
		end
		if carrying[z.player] then
			return false, "🎒 Đang cầm đồ thì phải tự chạy, không dịch chuyển được"
		end
		char:PivotTo(CFrame.new(0, 4, 0))
		return true, "🐾  Bắt thú"
	end

	-- Lock: a timed shield against thieves
	function ctx.actions.Lock(z)
		local t = now()
		if t < (z.lockReadyAt or 0) then
			return false, "🔒 Chưa khóa lại được, chờ " .. math.ceil(z.lockReadyAt - t) .. "s"
		end
		z.lockedUntil = t + Zoo.LOCK_SECONDS
		z.lockReadyAt = t + Zoo.LOCK_COOLDOWN
		z.model:SetAttribute("LockedUntil", z.lockedUntil)
		z.model:SetAttribute("LockReadyAt", z.lockReadyAt)
		local shield = Instance.new("Part")
		shield.Name = "Shield"
		shield.Anchored = true
		shield.CanCollide = false
		shield.CanQuery = false
		shield.CanTouch = false
		shield.CastShadow = false -- plot-sized: its shadow would black out the whole zoo
		shield.Size = Vector3.new(Zoo.PLOT_SIZE, 30, Zoo.PLOT_SIZE)
		shield.CFrame = z.cf + Vector3.new(0, 15, 0)
		shield.Material = Enum.Material.ForceField
		shield.Color = Color3.fromRGB(90, 170, 255)
		shield.Parent = z.model
		task.delay(Zoo.LOCK_SECONDS, function()
			shield:Destroy()
		end)
		return true, "🔒 Đã khóa cổng " .. Zoo.LOCK_SECONDS .. "s: không ai trộm được"
	end

	-- Slap: shove the nearest player within reach
	function ctx.actions.Slap(z)
		local me = z.player
		local root = rootOf(me)
		if not root then
			return false, "Chưa có nhân vật"
		end
		if os.clock() < (z.slapReadyAt or 0) or os.clock() < (stunnedUntil[me] or 0) then
			return false, "👋 Chờ chút rồi tát tiếp"
		end
		local best, bestDist = nil, Zoo.SLAP_RANGE
		for _, other in Players:GetPlayers() do
			local otherRoot = other ~= me and rootOf(other)
			local dist = otherRoot and (otherRoot.Position - root.Position).Magnitude
			if dist and dist < bestDist then
				best, bestDist = other, dist
			end
		end
		z.slapReadyAt = os.clock() + Zoo.SLAP_COOLDOWN
		me:SetAttribute("SlapReadyAt", now() + Zoo.SLAP_COOLDOWN)
		if not best then
			return false, "👋 Hụt! Lại gần người khác hơn"
		end
		knock(best, root.Position)
		ctx.fx("Text", rootOf(best).Position + Vector3.new(0, 4, 0), "👋 BỐP!")
		return true, "👋 Tát trúng " .. best.DisplayName .. "!"
	end

	-- Banana trap: dropped at your feet; the first other player to step on it slips
	function ctx.actions.Banana(z)
		local me = z.player
		local root = rootOf(me)
		if not root then
			return false, "Chưa có nhân vật"
		end
		if os.clock() < (z.bananaReadyAt or 0) then
			return false, "🍌 Chờ chút rồi đặt tiếp"
		end
		if (bananas[me] or 0) >= Zoo.MAX_BANANAS then
			return false, "🍌 Tối đa " .. Zoo.MAX_BANANAS .. " bẫy cùng lúc"
		end
		if z.cash.Value < Zoo.BANANA_PRICE then
			return false, "Không đủ tiền ($" .. Zoo.BANANA_PRICE .. ")"
		end
		z.cash.Value -= Zoo.BANANA_PRICE
		z.bananaReadyAt = os.clock() + Zoo.BANANA_COOLDOWN
		bananas[me] = (bananas[me] or 0) + 1
		local peel = Instance.new("Part")
		peel.Name = "Banana"
		peel.Size = Vector3.new(2.5, 0.6, 1.2)
		peel.Color = Color3.fromRGB(255, 225, 50)
		peel.Material = Enum.Material.SmoothPlastic
		peel.Anchored = true
		peel.CanCollide = false
		peel.CFrame = CFrame.new(root.Position.X, 0.5, root.Position.Z) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		ctx.billboard(peel, "🍌", 2)
		local function gone()
			if peel.Parent then
				peel:Destroy()
				if bananas[me] then
					bananas[me] -= 1
				end
			end
		end
		peel.Touched:Connect(function(hit)
			local victim = Players:GetPlayerFromCharacter(hit.Parent)
			if victim and victim ~= me and peel.Parent and os.clock() >= (stunnedUntil[victim] or 0) then
				gone()
				knock(victim, peel.Position - (rootOf(victim) and rootOf(victim).CFrame.LookVector or Vector3.zero))
				ctx.fx("Text", peel.Position + Vector3.new(0, 4, 0), "🍌 TRƯỢT!")
				if me.Parent then
					ctx.fxTo(me, "Alert", "🍌 " .. victim.DisplayName .. " giẫm bẫy của bạn!")
				end
			end
		end)
		peel.Parent = workspace
		task.delay(Zoo.BANANA_SECONDS, gone)
		return true, "🍌 Đã đặt bẫy chuối"
	end

	Players.PlayerRemoving:Connect(function(player)
		stunnedUntil[player] = nil
		bananas[player] = nil -- their traps still expire on their own
	end)

	local function watchDeaths(player)
		local function hook(char)
			char:WaitForChild("Humanoid").Died:Connect(function()
				drop(player)
			end)
		end
		player.CharacterAdded:Connect(hook)
		if player.Character then
			task.spawn(hook, player.Character)
		end
	end
	Players.PlayerAdded:Connect(watchDeaths)
	for _, p in Players:GetPlayers() do
		watchDeaths(p)
	end
	Players.PlayerRemoving:Connect(drop)

	-- carriers: bring it home, or get tagged
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.15 then
			return
		end
		acc = 0
		-- snapshot: tagging hands items to other players while we loop
		local list = {}
		for player, item in carrying do
			table.insert(list, { player, item })
		end
		for _, entry in list do
			local player, item = entry[1], entry[2]
			if carrying[player] ~= item then
				continue
			end
			local root = rootOf(player)
			local own = ctx.zoos[player]
			if not root or not own then
				drop(player)
				continue
			end
			local offset = own.cf:PointToObjectSpace(root.Position)
			if Zoo.inPlot(offset.X, offset.Z) then
				deposit(player, item, own)
				continue
			end
			if os.clock() - item.since > Zoo.TAG_IMMUNITY_SECONDS then
				for _, other in Players:GetPlayers() do
					local otherRoot = other ~= player and rootOf(other)
					if otherRoot and (otherRoot.Position - root.Position).Magnitude < Zoo.TAG_DISTANCE then
						tag(player)
						break
					end
				end
			end
		end
	end)
end

return Heist
