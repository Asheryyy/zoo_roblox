local F = require(script.Parent.Field)
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local Layout = require(game.ReplicatedStorage.Shared.Layout)
local TextService = game:GetService("TextService")
local Rally=require(script.Parent.Rally)
local Care = {}
local function publish(z)
	z.player:SetAttribute("HoldingPet", z.pending)
	local step,target=Zoo.tutorial(z)
	z.model:SetAttribute("TutorialTarget",target)
	z.model:SetAttribute("FirstCross",not z.crossed)
	z.model:SetAttribute("Featured",z.featured)
	z.model:SetAttribute("Tutorial",step)
end
Care.publish=publish
function Care.start(z, data)
	z.crossed=data.crossed==true or next(z.career.bred)~=nil
	z.exhibitPaid=data.exhibitPaid==true
	for uid,a in z.animals do
		if a.gen>0 and data.featureId and a.dna.id==data.featureId then
			z.featured=uid
			break
		end
	end
	z.taught = data.taught == true
	local kind = Zoo.AnimalById[data.pending]
	if kind and not kind.hidden then
		z.pending = kind.id
	end
	publish(z)
end
local function near(z, i)
	if not Layout.integer(i, 1, z.pens) then
		return false
	end
	local r = F.root(z.player)
	if not r then
		return false
	end
	return Layout.inYard(z.cf:PointToObjectSpace(r.Position))
end
local rideable =
	{ Zebra = true, Lion = true, Rhino = true, Elephant = true, Hippo = true, Mammoth = true, Tiger = true }
function Care.dismount(z)
	local ride = z.mount
	if not ride then
		return
	end
	z.mount = nil
	z.player:SetAttribute("Mount", nil)
	ride.pet.part:SetAttribute("Rider", nil)
	ride.pet.label.Parent.Enabled = true
	if ride.pose then
		ride.pose:Stop(0.2)
		ride.pose:Destroy()
	end
	if ride.hum.Parent then
		ride.hum.HipHeight = ride.height
		if not z.player:GetAttribute("Carrying") then
			ride.hum.WalkSpeed = ride.speed
		end
	end
end
function Care.canRide(a)
	return rideable[a.look.body] == true and a.mutation ~= "Tiny"
end
function Care.bind(actions, addAnimal, refresh)
	function actions.Ride(z, uid)
		if z.mount then
			Care.dismount(z)
			return true, "Đã xuống thú"
		end
		local a = z.animals[uid]
		if not a or not a.shown or not Care.canRide(a) or Zoo.growth(a.born, os.time()) < 1 then
			return false, "Cần thú lớn đã trưởng thành"
		end
		local root, hum = F.root(z.player)
		if
			not root
			or root.Anchored
			or hum.Sit
			or z.player:GetAttribute("Carrying")
			or z.player:GetAttribute("ParkCart")
			or z.signed
			or z.offer
		then
			return false, "Hãy kết thúc hoạt động khác trước"
		end
		if not near(z, a.slot) then
			return false, "Đến gần chuồng trước khi cưỡi"
		end
		local ride = { pet = a, hum = hum, height = hum.HipHeight, speed = hum.WalkSpeed }
		z.mount = ride
		local body = a.part.PrimaryPart
		local top = body.Position.Y - a.part:GetPivot().Position.Y + body.Size.Y / 2
		local leg = hum.RigType == Enum.HumanoidRigType.R6 and root.Parent:FindFirstChild("Left Leg")
		hum.HipHeight = math.max(0, top - (leg and leg.Size.Y or 0))
		hum.WalkSpeed = Zoo.PLAYER_SPEED * 1.35
		a.part:SetAttribute("Rider", z.userId)
		a.label.Parent.Enabled = false
		z.player:SetAttribute("Mount", uid)
		local animate = root.Parent:FindFirstChild("Animate")
		local sit = animate and animate:FindFirstChild("sit")
		local clip = sit and sit:FindFirstChildOfClass("Animation")
		local animator = hum:FindFirstChildOfClass("Animator")
		if clip and animator then
			local ok, pose = pcall(animator.LoadAnimation, animator, clip)
			if ok then
				pose.Priority = Enum.AnimationPriority.Action
				pose.Looped = true
				pose:Play(0.2)
				ride.pose = pose
			end
		end
		return true, "Đang cưỡi • di chuyển như bình thường"
	end
	function actions.BuyAnimal(z, id)
		local kind = Zoo.AnimalById[id]
		if not kind or kind.hidden then
			return false, "Không có loài này"
		end
		if z.pending or z.player:GetAttribute("Carrying") or z.player:GetAttribute("ParkCart") or z.signed then
			return false, "Trả đồ, xuống xe hoặc hủy đăng ký cúp trước"
		end
		if not Layout.free(z.animals, z.pens) then
			return false, "Chuồng đã đầy"
		end
		if z.cash.Value < kind.price then
			return false, "Không đủ vàng"
		end
		z.pending = id
		z.cash.Value -= kind.price
		publish(z)
		return true, "Đang bế " .. kind.label .. " • bước vào vòng xanh"
	end
	function actions.ReturnPet(z)
		local kind = Zoo.AnimalById[z.pending]
		if not kind then
			return false, "Bạn không cầm thú"
		end
		z.pending = nil
		z.cash.Value += kind.price
		publish(z)
		return true, "Đã trả thú • +" .. kind.price .. " vàng"
	end
	function actions.PlacePet(z, i)
		local kind = Zoo.AnimalById[z.pending]
		local root = F.root(z.player)
		if not kind or not root or not Layout.integer(i, 1, z.pens) then
			return false, "Đến gần chuồng đã mở"
		end
		local pos = z.cf:PointToObjectSpace(root.Position)
		if not Layout.inYard(pos) then
			return false, "Bước vào vòng xanh trong chuồng"
		end
		if Layout.free(z.animals, z.pens, i) ~= i then
			return false, "Chuồng đã đầy"
		end
		local a = Zoo.newAnimal(kind)
		a.slot = i
		z.pending = nil
		addAnimal(z, a)
		F.fxTo(z.player, "Birth", a.home.Position + Vector3.yAxis * 2, Color3.fromRGB(table.unpack(a.color)))
		publish(z)
		return true, "🐾  "..kind.label
	end
	function actions.Toy(z,uid,kind)
		local a=z.animals[uid]
		if not a or not near(z,a.slot) or not Zoo.Toys[kind] then return false,"Đến gần chuồng và chọn đồ chơi" end
		if z.progress.toyKinds[a.slot]==kind then return false,"Đồ chơi này đã có trong chuồng" end
		if os.clock()<(z.toyReady or 0) then return false,"Chờ một chút để đổi đồ chơi" end
		z.toyReady=os.clock()+.6
		return z.playsets[a.slot](kind)
	end
	function actions.Care(z, uid, mode, foodId)
		local a = z.animals[uid]
		if not a or not near(z, a.slot) then
			return false, "Đến gần chuồng của thú"
		end
		local food=mode=="Feed" and Zoo.FoodById[foodId or "Apple"]
		if not food and mode~="Pet" then return false,"Chọn vuốt ve hoặc thức ăn" end
		local now=workspace:GetServerTimeNow()
		local key=food and "foodAt" or "nextPet"
		if now<(a[key] or 0) then return false,"Chờ "..math.ceil(a[key]-now).." giây" end
		if food then
			local root=F.root(z.player)
			if not root then return false,"Đến gần chuồng của thú" end
			local cost=z.career.perks.feed and 0 or food.cost
			if z.cash.Value<cost then return false,"Cần "..cost.." vàng" end
			local ok,msg=Zoo.feed(a,food.id,now)
			if not ok then return false,msg end
			z.cash.Value-=cost
			a.nextMeal=os.clock()+43
			a.part:SetAttribute("SnackId",food.id)
			a.part:SetAttribute("ThrowFrom",root.Position)
			for _,other in z.animals do
				if other~=a and other.slot==a.slot then
					other.part:SetAttribute("WatchPoint",a.home.Position)
					other.part:SetAttribute("WatchUntil",now+3.6)
				end
			end
			a.part:SetAttribute("MealAt",now)
		end
		a[key]=now+(food and 30 or 12)
		local points=food and (food.id=="Apple" and 8 or 2) or 4
		a.bond=math.min(100,(a.bond or 0)+points+(a.dna.mood==2 and 2 or 0))
		a.part:SetAttribute("Care",mode)
		a.part:SetAttribute("CareTime",now)
		refresh(a)
		Rally.care(z)
		local reward = not food and Zoo.careReward(z) or 0
		if reward > 0 then
			z.cash.Value += reward
			publish(z)
			F.fxTo(z.player, "FirstPet", reward)
		end
		F.fxTo(z.player, "Text", a.home.Position + Vector3.yAxis * 5, food and food.label or "♥")
		return true,(a.nickname or a.name).." • "..(food and food.effect or "Thân thiết "..a.bond.."/100")
	end
	function actions.Favorite(z, uid)
		local a = z.animals[uid]
		if not a or not a.shown then
			return false, "Chọn thú trong vườn"
		end
		local old = z.animals[z.favorite]
		if old then
			old.part:SetAttribute("Following", nil)
		end
		z.favorite = z.favorite ~= uid and uid or nil
		if z.favorite then
			a.part:SetAttribute("Following", z.userId)
		end
		return true, z.favorite and "Thú sẽ chạy theo bạn" or "Thú đã về chuồng"
	end
	function actions.Nickname(z, uid, name, species)
		local a = z.animals[uid]
		if
			not a
			or type(name) ~= "string"
			or #name > 80
			or not utf8.len(name)
			or utf8.len(name) > 18
			or not name:match("%S")
			or name:find("%c")
		then
			return false, "Tên từ 1 đến 18 ký tự"
		end
		if (z.namingAt or 0) > os.clock() then
			return false, "Chờ một chút"
		end
		z.namingAt = os.clock() + 3
		local ok, filtered = pcall(function()
			return TextService:FilterStringAsync(name, z.userId):GetNonChatStringForBroadcastAsync()
		end)
		if not ok or filtered == "" or filtered:find("#") or z.animals[uid] ~= a or F.zoos[z.player] ~= z then
			return false, "Không thể dùng tên này"
		end
		if species == true then
			if not z.career.bred[a.name] then
				return false, "Chỉ đặt tên loài bạn đã lai"
			end
			z.career.aliases[a.name] = filtered
			for _, pet in z.animals do
				if pet.name == a.name then
					pet.alias = filtered
					refresh(pet)
				end
			end
			require(script.Parent.Career).publish(z)
			return true, "Đã đặt tên loài • " .. filtered
		end
		a.nickname = filtered
		refresh(a)
		return true, "Đã đặt tên " .. filtered
	end
end
return Care
