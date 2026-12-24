local F = require(script.Parent.Field)
local P = require(game.ReplicatedStorage.Shared.Progress)
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local Animal = require(game.ReplicatedStorage.Shared.AnimalModel)
local Tween = game:GetService("TweenService")
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local Events = {}
local positions = { { -30, 40 }, { 31, 47 }, { -55, 54 }, { 55, 34 }, { -10, 31 } }
local function paint(z)
	local t = z.progress
	P.reset(t, P.day(os.time()))
	local lines = { "NHẬT KÝ • 00:00 VN" }
	for _, job in P.jobs do
		local n = t.counts[job[1]]
		table.insert(lines, job[2] .. "  " .. n .. "/" .. job[3] .. "   " .. (n == job[3] and "✓" or "$" .. job[4]))
	end
	table.insert(lines, "Huy chương " .. t.medals .. " • Cúp " .. t.wins .. " • Sao " .. t.dust)
	z.dailyLabel.Text = table.concat(lines, "\n")
end

function Events.attach(z)
	local _, label = F.board(z.model, "Daily", z.cf * C(-11, 5.5, 55), 14, 9, "")
	z.dailyLabel = label
	paint(z)
	local board, event = F.board(z.model, "Notice", z.cf * C(-27, 5, 64), 14, 6, "SẮP CÓ SỰ KIỆN")
	z.eventLabel = event
	z.eventPrompt = F.prompt(z, board, "🎉", "Sự kiện trong vườn", function(prompt)
		local now = os.clock()
		if now < (z.nextEvent or 0) or z.model:FindFirstChild("ParkEvent") then return end
		if not z.eventBag or #z.eventBag == 0 then z.eventBag = table.clone(P.events) end
		z.eventEnds = now + P.eventDuration
		z.nextEvent = now + P.eventPeriod
		prompt.Enabled = false
		Events.launch(z, table.remove(z.eventBag, math.random(#z.eventBag)), z.eventEnds)
	end, Enum.KeyCode.R)
	z.eventPrompt.UIOffset = Vector2.new(0, -80)
	F.prompt(z, board, "Xưởng sao", "Đổi 5 sao lấy +1 cấp chuồng", function()
		local t = z.progress
		if t.dust < 5 then
			F.tell(z, "Cần 5 sao từ hoạt động chăm thú cùng nhau")
			return
		end
		for slot = 1, z.pens do
			if t.levels[slot] < 10 then
				t.dust -= 5
				t.levels[slot] += 1
				z.repaint[slot]()
				F.tell(z, "Chuồng " .. slot .. " lên cấp " .. t.levels[slot])
				return
			end
		end
		F.tell(z, "Các chuồng đều tối đa")
	end)
end

local function decorate(parent, part, id)
	local cf = part.CFrame
	if id == "Escape" or id == "Wild" then
		local a = Zoo.newAnimal(Zoo.AnimalById[id == "Escape" and "Monkey" or "Zebra"])
		local m = Animal.build(a.look, a.color, 0.88, false, false)
		m:PivotTo(cf * C(0, -1.5, 0))
		m.Parent = parent
		part.Transparency = 1
		local move = Tween:Create(
			part,
			TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ CFrame = cf * C(10, 0, 0) }
		)
		part:GetPropertyChangedSignal("CFrame"):Connect(function()
			m:PivotTo(part.CFrame * C(0, -1.5, 0))
		end)
		move:Play()
	elseif id == "Sick" then
		F.block(parent, "Cross", V(1, 4, 1), cf, F.cream)
		F.block(parent, "Cross", V(3, 1, 1), cf, F.cream)
	elseif id == "Storm" then
		for j = -1, 1 do
			F.block(parent, "Plank", V(5, 0.55, 0.6), cf * C(0, j, 0) * CFrame.Angles(0, 0, j * 0.42), rgb(155, 92, 50))
		end
	end
	local beacon = F.block(
		parent,
		"Marker",
		V(0.65, 3, 0.65),
		cf * C(0, 5, 0) * CFrame.Angles(0, 0, 0.35),
		F.gold,
		Enum.Material.Neon
	)
	if id == "Wild" or id == "Escape" then
		part:GetPropertyChangedSignal("CFrame"):Connect(function()
			beacon.Position = part.Position + V(0, 5, 0)
		end)
	end
end

function Events.launch(z, event, ends)
	local id, title, action, goal, reward = table.unpack(event)
	local folder = F.folder(z.model, "ParkEvent")
	folder:SetAttribute("Kind",id)
	folder:SetAttribute("Title",title)
	local completed = 0
	local targets = {}
	local timed = id == "Storm" or id == "Sick"
	local function highlight()
		for i, part in targets do
			if part.Parent then
				local activeNow = (math.floor(os.clock() / 3) + i) % 2 == 0
				part:SetAttribute("Ready",activeNow)
				part.Color = activeNow and F.mint or F.ink
				part.Parent.Marker.Color = part.Color
				part.Parent.Marker.Size = V(0.85, activeNow and 7 or 2, 0.85)
			end
		end
	end
	local function active()
		return folder.Parent and os.clock() < ends and completed < goal
	end
	local function refresh()
		local text = title .. " • " .. completed .. "/" .. goal .. " • $" .. reward
		if timed then
			text ..= "\nChỉ thao tác khi cột xanh"
		end
		folder:SetAttribute("Progress",completed.."/"..goal)
		z.eventTitle = text
	end
	refresh()
	for i = 1, goal do
		local pos = positions[i]
		if id == "Storm" then
			pos = { z.layout[i].x, z.layout[i].z + 14 }
		end
		local target = F.folder(folder, id .. i)
		local part = F.block(target, "Target", V(2, 2, 2), z.cf * C(pos[1], 1.5, pos[2]), F.gold, Enum.Material.Neon)
		decorate(target, part, id)
		targets[i] = part
		if id == "Sick" then
			local animal = Zoo.newAnimal(Zoo.AnimalById[i == 1 and "Penguin" or "Lion"])
			local model = Animal.build(animal.look, animal.color, 0.85, false, false)
			model:PivotTo(part.CFrame * C(3, -1.5, 0))
			model.Parent = target
		end
		local price = id == "Sick" and not z.progress.owned.Vet and 20 or 0
		F.prompt(z, part, title, action .. (price > 0 and " $" .. price or ""), function(p)
			if not active() or not target.Parent then
				return
			end
			if timed and (math.floor(os.clock() / 3) + i) % 2 ~= 0 then
				F.tell(z, "Chờ cột xanh")
				return
			end
			if id == "Sick" and not z.progress.owned.Vet and not F.pay(z, 20) then
				return
			end
			completed += 1
			p.Enabled = false
			F.fxTo(z.player, "Puff", part.Position)
			if id == "Storm" then
				for j = -1, 1 do
					F.block(folder, "Restored", V(5, 0.55, 0.6), part.CFrame * C(0, j, 0), F.mint)
				end
			end
			target:Destroy()
			refresh()
			if completed == goal then
				folder:SetAttribute("Done",true)
				z.cash.Value += reward
				F.credit(z, "events")
				F.tell(z, title .. " hoàn tất • +$" .. reward)
				z.eventTitle = "Hoàn tất • +$" .. reward
			else
				F.tell(z, action .. " • " .. completed .. "/" .. goal)
			end
		end)
	end
	if timed then
		task.spawn(function()
			while active() do
				highlight()
				task.wait(0.12)
			end
		end)
	end
end

function Events.start(zoos)
	task.spawn(function()
		while true do
			local now = os.clock()
			for _, z in zoos do
				if not z.ready then continue end
				paint(z)
				local folder = z.model:FindFirstChild("ParkEvent")
				if folder and now < z.eventEnds then
					z.eventLabel.Text = z.eventTitle .. "\n⏳ " .. math.ceil(z.eventEnds - now) .. "s"
				else
					if folder then folder:Destroy() end
					local waitLeft = math.ceil((z.nextEvent or 0) - now)
					z.eventPrompt.Enabled = waitLeft <= 0
					z.eventLabel.Text = waitLeft > 0 and ("⏳ " .. waitLeft .. "s") or "🎉  Sự kiện trong vườn"
				end
			end
			task.wait(1)
		end
	end)
end
return Events
