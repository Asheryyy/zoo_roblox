local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Zoo = require(ReplicatedStorage.Shared.Zoo)
local DecorPart = require(ReplicatedStorage.Shared.DecorPart)
local AnimalModel = require(ReplicatedStorage.Shared.AnimalModel)
local Heist = require(script.Heist)

local Progress = require(ReplicatedStorage.Shared.Progress)
local Layout = require(ReplicatedStorage.Shared.Layout)
local Construction = require(script.Construction)
local Safari = require(script.Safari)
local Career=require(script.Career)
local Social=require(script.Social)
local Exchange=require(script.Exchange)
local Genes=require(ReplicatedStorage.Shared.Genes)
local Care = require(script.Care)
local World = require(script.World)
local Field = require(script.Field)
local Expansion = require(script.Expansion)
local Events = require(script.Events)
local Cup = require(script.Cup)
local Park = require(script.Park)
local Keeper = require(script.Keeper)
Park.build(Zoo)

local store
if game.GameId ~= 0 or not RunService:IsStudio() then
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("ZooSave_v1")
	end)
	if ok then store = result else warn("[Zoo]", result) end
end
local AUTOSAVE_SECONDS = 60
local LOCK_TIMEOUT = AUTOSAVE_SECONDS * 3 -- autosave refreshes the lock; a crashed server's lock expires after this

local PLOT_SIZE = Zoo.PLOT_SIZE
local PEN_SIZE = Zoo.PEN_SIZE
local FLOOR_Y = 0.1
-- Each plot has its own frame (all unrotated today); everything in a zoo is placed in plot-local coords
local PLOT_CFRAMES = {}
for _, c in Zoo.PLOT_CENTERS do
	table.insert(PLOT_CFRAMES, CFrame.new(c[1], 0, c[2]))
end

-- plot-local point -> world
local function plotPoint(z, x, y, zz)
	return z.cf:PointToWorldSpace(Vector3.new(x, y, zz))
end

-- fast movement for everyone; characters spawned from now on use these
local StarterPlayer = game:GetService("StarterPlayer")
StarterPlayer.CharacterWalkSpeed = Zoo.PLAYER_SPEED
StarterPlayer.CharacterUseJumpPower = false
StarterPlayer.CharacterJumpHeight = Zoo.PLAYER_JUMP

local remote = Instance.new("RemoteFunction")
remote.Name = "ZooAction"
remote.Parent = ReplicatedStorage

-- one-way cosmetic events for every client (visitors, puffs, floating text)
local fxEvent = Instance.new("RemoteEvent")
fxEvent.Name = "ZooFx"
fxEvent.Parent = ReplicatedStorage
local function fx(kind, ...)
	fxEvent:FireAllClients(kind, ...)
end
local function fxTo(player, kind, ...)
	if player.Parent then
		fxEvent:FireClient(player, kind, ...)
	end
end

local zoosFolder = Instance.new("Folder")
zoosFolder.Name = "Zoos"
zoosFolder.Parent = workspace

local zoos = {} -- [player] = zoo
Field.fxTo = fxTo
Field.zoos = zoos
Events.start(zoos)
World.start(zoos)
Career.board(zoos,store~=nil)
Cup.start(zoos)
local plotTaken = {}
local nextId = 0

local function newId()
	nextId += 1
	return tostring(nextId)
end

local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

local function newPart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		p[k] = v
	end
	return p
end

local function billboard(adornee, text, height)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(200, 50)
	bb.StudsOffset = Vector3.new(0, height, 0)
	bb.MaxDistance = 120
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = bb
	bb.Parent = adornee
	return label
end

local function isNight()
	return workspace:GetAttribute("Phase") == "Night"
end

local function penPos(z, slot)
	local p = z.layout[slot]
	return plotPoint(z, p.x, 0, p.z)
end

local function buildPen(z, slot)
	local folder = z.model.Pens
	folder = Field.folder(folder, "Fence" .. slot)
	Construction.paint(z,slot,folder,CFrame.new(penPos(z,slot)))
end
local function freeSlot(z, preferred)
	return Layout.free(z.animals,z.pens,preferred)
end

local function publishDiscovered(z)
	local names = {}
	for name in z.discovered do
		table.insert(names, name)
	end
	table.sort(names)
	z.model:SetAttribute("Discovered", table.concat(names, ","))
end

local function refreshAnimal(a)
	local names = {}
	for _, id in a.tricks do
		table.insert(names, Zoo.TrickById[id].label)
	end
	a.label.Text = (a.exhibited and "⭐ " or "") .. (a.mutant and "✨ " or "")
		.. (a.nickname or a.alias or a.name)
		.. (a.gen > 0 and (" (F" .. a.gen .. ")") or "")
		.. (#names > 0 and ("\n🎪 " .. table.concat(names, ", ")) or "")
	a.part:SetAttribute("AnimalName", a.name)
	a.part:SetAttribute("SpeciesAlias",a.alias)
	a.part:SetAttribute("BodyId",a.look.body)
	a.part:SetAttribute("HeadId",a.look.head)
	a.part:SetAttribute("Rideable",Care.canRide(a))
	a.part:SetAttribute("DNA",HttpService:JSONEncode(a.dna))
	a.part:SetAttribute("Gen", a.gen)
	a.part:SetAttribute("Born",a.born)
	a.part:SetAttribute("BreedAt",a.breedAt)
	a.part:SetAttribute("FoodAt",a.foodAt)
	a.part:SetAttribute("BerryUntil",a.berryUntil)
	a.part:SetAttribute("Rainbow",a.rainbow)
	a.part:SetAttribute("Bond",a.bond or 0)
	a.part:SetAttribute("Nickname",a.nickname)
	a.part:SetAttribute("Mutant", a.mutant == true)
	a.part:SetAttribute("Appeal", Zoo.appealOf(a))
	a.part:SetAttribute("Tricks", table.concat(a.tricks, ","))
end

local function refreshDisplay(z)
	local ids = Zoo.displayOrder(z.animals,workspace:GetServerTimeNow())
	for i,id in ids do
		local a = z.animals[id]
		local shown = i <= Zoo.DISPLAY_LIMIT
		if not shown then a.pinned = false end
		a.part:SetAttribute("Pinned",a.pinned == true)
		a.part:SetAttribute("DisplayRank",i)
		if a.shown ~= shown then
			a.shown = shown
			a.part:SetAttribute("Shown",shown)
			a.part.PrimaryPart.StealPrompt.Enabled = shown and z.protected == false
			if not shown then
				if z.mount and z.mount.pet == a then Care.dismount(z) end
				if z.favorite == id then
					z.favorite = nil
					a.part:SetAttribute("Following",nil)
				end
			end
		end
	end
end

-- Caller checks freeSlot first. Returns true if this species is new to the player.
local function addAnimal(z, a)
	Genes.ensure(a,not a.dna and HttpService:GenerateGUID(false))
	a.alias=z.career.aliases[a.name]
	a.slot = freeSlot(z, a.slot)
	local uid = newId()
	-- a.part is the animal's Model; attributes for the client live on it
	a.part = AnimalModel.build(a.look, a.color, AnimalModel.scaleFor(a), a.mutant, a.rarity ~= nil, a.gen, a.mutation)
	a.part.Name = uid
	a.nextMeal=os.clock()+math.random(5,14)
	local tier=Genes.tier(a.gen,a.dna.secret)
	a.part:SetAttribute("HybridTier",tier)
	if tier>1 then
		local bounds=a.part:GetExtentsSize()
		local span=math.max(bounds.X,bounds.Z)
		if span>PEN_SIZE-4 then a.part:ScaleTo(a.part:GetScale()*(PEN_SIZE-4)/span) end
	end
	a.part:SetAttribute("Slot",a.slot)
	a.home = CFrame.new(penPos(z, a.slot) + Vector3.new(0, FLOOR_Y, 0)) * z.cf.Rotation -- face the gate
	a.part:PivotTo(a.home)
	local cf, size = a.part:GetBoundingBox()
	a.volume = size.X * size.Y * size.Z
	a.shown = nil
	-- how far the body can wander from the pen center without poking through the fence (any facing)
	a.reach = math.max(0, PEN_SIZE / 2 - 1.5 - math.max(size.X, size.Z) / 2)
	a.penCenter = a.home.Position
	a.fullReach = a.reach
	if a.look.body == "Monkey" then
		a.perch = Park.perch(z,a.penCenter + Vector3.new(0,0,-10))
		a.climbAt = os.clock()+10
	end
	local root = a.part.PrimaryPart
	a.label = billboard(root, "", cf.Y + size.Y / 2 - root.Position.Y + 1.5)
	a.label.Parent.Size = UDim2.fromOffset(124,28)
	a.label.Parent.MaxDistance = 45
	refreshAnimal(a)
	a.part.Parent = z.model.Animals -- parent last so attributes replicate with the part
	z.animals[uid] = a
	Construction.arrange(z,a.slot)
	Heist.onAnimalAdded(z, uid, a)
	refreshDisplay(z)
	if z.ready then
		fx("Puff", a.home.Position + Vector3.new(0, 2, 0))
	end
	local isNew = not z.discovered[a.name]
	if isNew then
		z.discovered[a.name] = true
		publishDiscovered(z)
	end
	Career.record(z,a)
	if z.ready then Care.publish(z) end
	return isNew
end

local function placeDecor(z, entry)
	local uid = newId()
	local floorCF = z.cf * CFrame.new(entry.x, FLOOR_Y, entry.z) * CFrame.Angles(0, entry.rot * math.pi / 2, 0)
	local p = DecorPart.make(entry.id, floorCF)
	p.Name = uid
	p.Parent = z.model.Decor
	z.decor[uid] = entry
	if z.ready then
		fx("Puff", floorCF.Position + Vector3.new(0, 1, 0))
	end
end

local updateSign -- defined with the visiting actions

-- the barn list goes to the client as JSON (index, name, appeal, mutant, rarity)
local function publishStorage(z)
	local list = {}
	for _, a in z.storage do
		table.insert(list, { n = a.name, a = Zoo.appealOf(a), m = a.mutant == true, r = a.rarity })
	end
	z.model:SetAttribute("Storage", HttpService:JSONEncode(list))
end

-- egg/breed results: into a free pen, else into the barn. Returns placed, isNew, inPen
local function giveAnimal(z, a)
	if freeSlot(z) then
		return true, addAnimal(z, a), true
	end
	if #z.storage >= Zoo.MAX_STORAGE then
		return false
	end
	a.slot = nil
	table.insert(z.storage, a)
	publishStorage(z)
	local isNew = not z.discovered[a.name]
	if isNew then
		z.discovered[a.name] = true
		publishDiscovered(z)
	end
	Career.record(z,a)
	return true, isNew, false
end

local function removeAnimal(z, uid)
	local a = z.animals[uid]
	if z.mount and z.mount.pet==a then Care.dismount(z) end
	if z.favorite==uid then z.favorite=nil end
	if a.perch then
		a.perch:Destroy()
		a.perch = nil
	end
	z.animals[uid].part:Destroy()
	z.animals[uid] = nil
	for _,key in {"Caught","NewHybrid"} do
		if z.model:GetAttribute(key)==uid then z.model:SetAttribute(key,nil) end
	end
	refreshDisplay(z)
	if z.featured==uid then z.featured=nil a.exhibited=nil end
	Care.publish(z)
	Construction.arrange(z,a.slot)
end

-- Actions the client may call. Every argument comes from the client: validate it.
local actions = {}
function actions.Pin(z,uid)
	local a = type(uid)=="string" and z.animals[uid]
	if not a then return false,"Chọn thú trong vườn" end
	if not a.pinned then
		local pinned = 0
		for _,other in z.animals do
			if other.pinned then pinned += 1 end
		end
		if pinned >= Zoo.DISPLAY_LIMIT then return false,"Bỏ ghim một thú trước" end
	end
	a.pinned = not a.pinned
	refreshDisplay(z)
	return true,(a.pinned and "📌 " or "↻ ") .. a.name
end
Construction.bind(actions,buildPen)

Care.bind(actions,addAnimal,refreshAnimal)
Career.bind(actions,refreshAnimal)

function actions.BuyPen(z)
	if z.pens >= Zoo.MAX_ANIMALS then
		return false, "Đã mở hết chuồng"
	end
	local price = Zoo.penPrice(z.pens)
	if z.cash.Value < price then
		return false, "Không đủ tiền"
	end
	z.cash.Value -= price
	z.pens += 1
	buildPen(z, z.pens)
	Expansion.pen(z,z.pens)
	fx("Puff", penPos(z, z.pens) + Vector3.new(0, 2, 0))
	z.model:SetAttribute("Pens", z.pens)
	local graduated=z.model:GetAttribute("Tutorial")=="Expand"
	Care.publish(z)
	return true, graduated and "Hoàn thành! Đảo cặp lai để khám phá loài mới" or "Đã mở chuồng mới"
end

function actions.BuyDecor(z, id, x, zPos, rot)
	local d = Zoo.DecorById[id]
	if not d then
		return false, "Không có món này"
	end
	if not Zoo.canBuildHere(x, zPos,z.layout) then
		return false, "Không đặt được ở đây (ngoài đất, sát chuồng hoặc trùng quầy)"
	end
	if count(z.decor) >= Zoo.MAX_DECOR then
		return false, "Đã đặt tối đa " .. Zoo.MAX_DECOR .. " món"
	end
	if z.cash.Value < d.price then
		return false, "Không đủ tiền"
	end
	z.cash.Value -= d.price
	rot = (rot == 1 or rot == 2 or rot == 3) and rot or 0
	placeDecor(z, { id = id, x = x, z = zPos, rot = rot })
	return true, "Đã đặt " .. d.label
end

function actions.SellDecor(z, uid)
	local entry = z.decor[uid]
	if not entry then
		return false, "Chọn một món nội thất của bạn"
	end
	local refund = math.floor(Zoo.DecorById[entry.id].price * Zoo.DECOR_REFUND)
	z.cash.Value += refund
	z.decor[uid] = nil
	local part = z.model.Decor[uid]
	fx("Puff", part.Position)
	part:Destroy()
	return true, "Đã dọn, hoàn $" .. refund
end

local function revealChild(z,a,b,baby,isNew,inPen,msg)
	fxTo(z.player,"BreedReveal",Zoo.packAnimal(a),Zoo.packAnimal(b),Zoo.packAnimal(baby),isNew,inPen,msg)
	if isNew and Genes.tier(baby.gen,baby.dna.secret)==3 then
		local recipe=Genes.recipes[baby.dna.secret]
		for other in zoos do
			if other~=z.player then fxTo(other,"Alert","⭐ "..z.displayName.." vừa lai được "..(recipe and recipe[3] or baby.name).." • SIÊU HIẾM") end
		end
	end
end
local function finishBreed(a,b)
	local ready=workspace:GetServerTimeNow()+Zoo.BREED_COOLDOWN
	for _,parent in {a,b} do
		parent.breedAt=ready
		if a.name~=b.name then parent.rainbow=nil end
		refreshAnimal(parent)
	end
end
function actions.Breed(z, uidA, uidB)
	local a, b = z.animals[uidA], z.animals[uidB]
	if not a or not b or a == b then
		return false, "Chọn 2 con khác nhau"
	end
	local first=not z.crossed and a.name~=b.name
	local waitLeft=Zoo.breedWait(a,b,workspace:GetServerTimeNow())
	if waitLeft>0 then return false,"Cặp này hồi lai sau "..waitLeft.." giây" end
	if not freeSlot(z) and #z.storage >= Zoo.MAX_STORAGE then
		return false, "Hết chuồng và kho đầy, bán bớt thú đi"
	end
	local fee=first and 0 or z.career.perks.breed and 100 or Zoo.BREED_COST
	if z.cash.Value < fee then
		return false, "Không đủ tiền"
	end
	z.cash.Value -= fee
	local baby=Career.child(z,a,b)
	finishBreed(a,b)
	if first then z.crossed=true end
	Field.credit(z,"breed")
	local msg = (baby.mutant and "✨ ĐỘT BIẾN! " or "") .. "Sinh ra " .. baby.name
	fx("Text", a.home.Position + Vector3.new(0, 6, 0), "💕")
	fx("Text", b.home.Position + Vector3.new(0, 6, 0), "💕")
	local _, isNew, inPen = giveAnimal(z, baby)
	if z.model:GetAttribute("Caught")==uidA or z.model:GetAttribute("Caught")==uidB then
		z.model:SetAttribute("Caught", nil)
		if inPen then z.model:SetAttribute("NewHybrid", baby.part.Name) end
	end
	if not inPen then Care.publish(z) end
	local spot = inPen and baby.home.Position or a.home.Position
	local above = spot + Vector3.new(0, 8, 0)
	if not inPen then
		msg ..= "  📦 (vào kho)"
	end
	if baby.mutant then
		fx("Burst", spot + Vector3.new(0, 3, 0))
		fx("Text", above, "✨ ĐỘT BIẾN!")
	end
	if isNew and baby.gen > 0 then
		fx("Birth", spot + Vector3.yAxis * 3, Color3.fromRGB(table.unpack(baby.color)))
		local bonus = Zoo.DISCOVERY_BONUS * baby.gen
		z.cash.Value += bonus
		msg ..= "  📖 Loài mới! +$" .. bonus
		fx("Text", above + Vector3.new(0, 3, 0), "📖 Loài mới!")
	end
	revealChild(z,a,b,baby,isNew,inPen,msg)
	return true, msg
end

function actions.Exhibit(z,uid)
	local a=z.animals[uid]
	if not a or a.gen<1 then return false,"Chọn thú lai trong chuồng" end
	if not a.shown then return false,"📌 Ghim trong Sổ" end
	if z.featured==uid then return false,"Thú này đang được trưng bày" end
	local previous=z.animals[z.featured]
	if previous then
		previous.exhibited=nil
		refreshAnimal(previous)
	end
	z.featured=uid
	z.model:SetAttribute("NewHybrid",nil)
	a.exhibited=true
	refreshAnimal(a)
	z.showNext=true
	Care.publish(z)
	return true,"Trưng bày "..a.name.." • Khách xem thú này trả thêm 50%"
end

function actions.Train(z, uid, trickId)
	if not isNight() then
		return false, "Chỉ dạy trò được vào ban đêm"
	end
	local a, trick = z.animals[uid], Zoo.TrickById[trickId]
	if not a or not trick then
		return false, "Chọn 1 con và 1 trò"
	end
	if table.find(a.tricks, trickId) then
		return false, "Con này biết trò đó rồi"
	end
	if z.cash.Value < trick.price then
		return false, "Không đủ tiền"
	end
	z.cash.Value -= trick.price
	table.insert(a.tricks, trickId)
	refreshAnimal(a)
	fx("Text", a.home.Position + Vector3.new(0, 6, 0), "🎓 " .. trick.label)
	return true, a.name .. " đã học " .. trick.label
end

function actions.Sell(z, uid)
	local a = z.animals[uid]
	if not a then
		return false, "Chọn 1 con để bán"
	end
	local price = Zoo.sellPrice(Zoo.appealOf(a))
	z.cash.Value += price
	fx("Puff", a.home.Position + Vector3.new(0, 2, 0))
	removeAnimal(z, uid)
	return true, "Đã bán " .. a.name .. " được $" .. price
end

-- Barn -----------------------------------------------------------------------------

function actions.Store(z, uid)
	local a = z.animals[uid]
	if not a then
		return false, "Chọn 1 con để cất"
	end
	if #z.storage >= Zoo.MAX_STORAGE then
		return false, "Kho đầy (" .. Zoo.MAX_STORAGE .. " con)"
	end
	fx("Puff", a.home.Position + Vector3.new(0, 2, 0))
	removeAnimal(z, uid)
	local plain = Zoo.packAnimal(a)
	plain.slot = nil
	table.insert(z.storage, plain)
	publishStorage(z)
	return true, "📦 Đã cất " .. a.name .. " vào kho"
end

local function storedAt(z, index)
	return type(index) == "number" and index == math.floor(index) and z.storage[index]
end

function actions.Unstore(z, index)
	local a = storedAt(z, index)
	if not a then
		return false, "Con này không còn trong kho"
	end
	if not freeSlot(z) then
		return false, "Hết chuồng trống: cất bớt 1 con vào kho trước"
	end
	table.remove(z.storage, index)
	publishStorage(z)
	addAnimal(z, a)
	return true, "🏠 " .. a.name .. " đã ra chuồng"
end

function actions.SellStored(z, index)
	local a = storedAt(z, index)
	if not a then
		return false, "Con này không còn trong kho"
	end
	table.remove(z.storage, index)
	publishStorage(z)
	local price = Zoo.sellPrice(Zoo.appealOf(a))
	z.cash.Value += price
	return true, "Đã bán " .. a.name .. " được $" .. price
end

-- Rebirth: start over with a permanent money bonus. Keeps pens, decor, eggs and the book.
function actions.Rebirth(z)
	local price = Zoo.rebirthPrice(z.rebirths)
	if z.cash.Value < price then
		return false, "Cần $" .. price .. " để tái sinh"
	end
	for uid in z.animals do
		removeAnimal(z, uid)
	end
	z.storage = {}
	publishStorage(z)
	z.rebirths += 1
	Career.publish(z)
	z.model:SetAttribute("Rebirths", z.rebirths)
	z.cash.Value = Zoo.START_CASH
	updateSign(z)
	fx("Burst", plotPoint(z, 0, 6, 0))
	fx("Announce", z.displayName, "rebirth", tostring(z.rebirths))
	return true, string.format("🔁 TÁI SINH lần %d! Tiền khách x%.1f mãi mãi", z.rebirths, Zoo.rebirthMult(z.rebirths))
end

-- Test only: jump to the next day/night phase. Refused outside Studio so live players can't use it.
function actions.SkipPhase()
	if not RunService:IsStudio() then
		return false, "Chỉ dùng khi test trong Studio"
	end
	workspace:SetAttribute("PhaseEnds", workspace:GetServerTimeNow())
	return true, "⏩ Chuyển ngày/đêm"
end

-- Test only: free money. Refused outside Studio.
function actions.TestCash(z)
	if not RunService:IsStudio() then
		return false, "Chỉ dùng khi test trong Studio"
	end
	z.cash.Value += 1000
	return true, "💰 +$1000 (test)"
end

local function setEggs(z, n)
	z.eggs = n
	z.model:SetAttribute("Eggs", n)
end

-- Daytime chores ----------------------------------------------------------------

function actions.CleanPoop(z, uid)
	local poop = type(uid) == "string" and z.model.Poop:FindFirstChild(uid)
	if not poop then
		return false, "Đã dọn rồi"
	end
	fx("Puff", poop.Position)
	poop:Destroy()
	fxTo(z.player,"GuideDone","CleanPoop")
	z.cash.Value += Zoo.POOP_REWARD
	if math.random() < Zoo.POOP_EGG_CHANCE then
		setEggs(z, z.eggs + 1)
		return true, "🧹 +$" .. Zoo.POOP_REWARD .. "  🥚 Nhặt được 1 quả trứng!"
	end
	return true, "🧹 +$" .. Zoo.POOP_REWARD
end

function actions.ClaimVip(z, vipId)
	local expires = z.vips[vipId]
	if not expires or os.clock() > expires then
		return false, "Khách VIP đã đi mất"
	end
	z.vips[vipId] = nil
	local total = Zoo.totalAppeal(z.animals, z.decor)
	local reward = math.floor(Zoo.ticket(total) * Zoo.VIP_TICKETS * Zoo.rebirthMult(z.rebirths))
	z.cash.Value += reward
	if math.random() < Zoo.VIP_EGG_CHANCE then
		setEggs(z, z.eggs + 1)
		return true, "⭐ Khách VIP tip $" .. reward .. "  🥚 và tặng 1 quả trứng!"
	end
	return true, "⭐ Khách VIP tip $" .. reward
end

-- Mystery eggs --------------------------------------------------------------------

function actions.BuyEgg(z)
	if z.cash.Value < Zoo.EGG_PRICE then
		return false, "Không đủ tiền"
	end
	z.cash.Value -= Zoo.EGG_PRICE
	setEggs(z, z.eggs + 1)
	return true, "🥚 Đã mua 1 quả trứng"
end

-- Returns ok, message, rarityId, animalName. forcedRarity is honored only in Studio (testing).
function actions.OpenEgg(z, forcedRarity)
	if z.eggs < 1 then
		return false, "Chưa có trứng: mua hoặc dọn phân để nhặt"
	end
	if not freeSlot(z) and #z.storage >= Zoo.MAX_STORAGE then
		return false, "Hết chuồng và kho đầy, bán bớt thú đi"
	end
	if not (RunService:IsStudio() and Zoo.RarityById[forcedRarity]) then
		forcedRarity = nil
	end
	setEggs(z, z.eggs - 1)
	local rarity, animal = Zoo.rollEgg(nil, forcedRarity)
	local _, isNew, inPen = giveAnimal(z, animal)
	local info = Zoo.RarityById[rarity]
	if rarity == "legendary" or rarity == "mythic" then
		if inPen then
			fx("Burst", animal.home.Position + Vector3.new(0, 3, 0))
		end
		fx("Announce", z.displayName, rarity, animal.name)
	end
	return true,
		info.icon .. " " .. info.label .. ": " .. animal.name .. (isNew and "  📖 Loài mới!" or "") .. (inPen and "" or "  📦 (vào kho)"),
		rarity,
		Zoo.packAnimal(animal)
end

-- Visiting ------------------------------------------------------------------------

function updateSign(z)
	z.sign.Text = "Sở thú của " .. z.displayName .. "\n❤️ " .. z.likes .. (z.rebirths > 0 and ("  🔁 " .. z.rebirths) or "") .. (z.protected ~= false and "  🐣 Người mới" or "")
	z.model:SetAttribute("Owner", z.displayName)
	z.model:SetAttribute("Likes", z.likes)
end

local function zooOf(userId)
	for _, other in zoos do
		if other.userId == userId then
			return other
		end
	end
	return nil
end

-- targetUserId = own id to go home
function actions.Visit(z, targetUserId)
	local target = zooOf(targetUserId)
	local char = z.player.Character
	if not target or not char then
		return false, "Sở thú này không còn nữa"
	end
	if z.player:GetAttribute("Carrying") then
		return false, "🎒 Đang cầm đồ thì phải tự chạy, không dịch chuyển được"
	end
	local pos = plotPoint(target, 0, 4, 5)
	char:PivotTo(CFrame.lookAt(pos, pos + target.cf.LookVector)) -- look into the zoo
	return true, target == z and "🏡 Về nhà" or ("👀 Đang xem sở thú của " .. target.displayName)
end

function actions.Like(z, targetUserId)
	local target = zooOf(targetUserId)
	if not target or target == z then
		return false, "Không thả tim được"
	end
	if z.liked[targetUserId] then
		return false, "Bạn đã thả tim sở thú này rồi"
	end
	z.liked[targetUserId] = true
	target.likes += 1
	updateSign(target)
	fx("Text", plotPoint(target, 0, 16, PLOT_SIZE / 2), "❤️ +1")
	return true, "❤️ Đã thả tim cho " .. target.displayName
end

Heist.init({
	zoos = zoos,
	giveAnimal = giveAnimal,
	actions = actions,
	fx = fx,
	fxTo = fxTo,
	billboard = billboard,
	addAnimal = addAnimal,
	removeAnimal = removeAnimal,
	freeSlot = freeSlot,
})

remote.OnServerInvoke = function(player, action, ...)
	local z = zoos[player]
	local handler = type(action) == "string" and actions[action]
	if not z or not handler then
		return false, "Lỗi"
	end
	if z.exchanging then return false,"Đang đồng bộ trao đổi" end
	if z.mount and action~="Ride" then return false,"Xuống thú trước nhé" end
	if z.pending and action~="PlacePet" and action~="ReturnPet" and action~="Visit" and action~="BuyPen" then return false,"Đặt thú vào chuồng trước nhé" end
	if z.riding or z.onIsland then
		if action=="Visit" and (...)==z.userId then World.home(z) return true,"Đã về vườn" end
		return false,"Về vườn trước nhé"
	end
	if z.trip then
		if action=="Visit" and (...)==z.userId then Safari.finish(z) return true,"Đã về sở thú" end
		return false,"Về sở thú trước nhé"
	end
	if z.racing then return false, "Đang thi đấu" end
	return handler(z, ...)
end

local function buildPlot(player, z)
	local model = Instance.new("Model")
	model.Name = "Zoo_" .. player.UserId
	z.model = model
	newPart({
		Name = "Ground",
		Size = Vector3.new(PLOT_SIZE, 1, PLOT_SIZE),
		CFrame = z.cf * CFrame.new(0, FLOOR_Y - 0.5, 0),
		Color = Color3.fromRGB(110, 170, 90),
		Material = Enum.Material.Grass,
		Parent = model,
	})
	local gate = Park.gate(z,PLOT_SIZE)
	z.sign = billboard(gate, "", 3)
	for _, name in { "Pens", "Animals", "Decor", "Poop" } do
		local f = Instance.new("Folder")
		f.Name = name
		f.Parent = model
	end
	Construction.yard(z)
	for slot = 1, z.pens do buildPen(z, slot) end
	model:SetAttribute("Pens", z.pens)
	model:SetAttribute("Eggs", z.eggs)
	publishDiscovered(z)
	model.Parent = zoosFolder
end

local function saveKey(player)
	return "player_" .. player.UserId
end

-- Claims the save for this server. Retries while another server still holds the lock
-- (e.g. the player just left it and it is still saving).
local function loadData(player)
	if not store then return false, nil end
	for attempt = 1, 10 do
		local locked = false
		local ok, data = pcall(store.UpdateAsync, store, saveKey(player), function(old)
			locked = Zoo.lockedByOther(old, game.JobId, os.time(), LOCK_TIMEOUT)
			if locked then
				return nil -- cancel: leave the other server's save untouched
			end
			old = old or {}
			old.lock = { jobId = game.JobId, time = os.time() }
			return old
		end)
		if ok and not locked then
			local recovered=pcall(Exchange.recover,store,data)
			if not recovered then return false,nil end
			return true, data
		end
		warn("[Zoo] Load attempt", attempt, locked and "save is locked by another server" or data)
		if not ok and RunService:IsStudio() then
			return false, nil -- usually API access is off; don't make the tester wait through retries
		end
		task.wait(3)
	end
	return false, nil
end

local function releaseLock(player)
	pcall(store.UpdateAsync, store, saveKey(player), function(old)
		if type(old) ~= "table" or not old.lock or old.lock.jobId ~= game.JobId then
			return nil
		end
		old.lock = nil
		return old
	end)
end

local pendingSaves = 0
-- release = true when the player is leaving, so the next server can claim the save at once
local function snapshot(z)
	local data = Zoo.serialize({
		cash = z.cash.Value,
		keeper = z.keeper,
		pens = z.pens,
		eggs = z.eggs,
		likes = z.likes,
		rebirths = z.rebirths,
		animals = z.animals,
		storage = z.storage,
		decor = z.decor,
		discovered = z.discovered,
	})
	data.career=z.career
	data.plans=z.plans
	data.progress = Progress.copy(z.progress)
	data.pending = z.pending
	data.taught = z.taught
	data.crossed = z.crossed
	data.exhibitPaid = z.exhibitPaid
	data.featureId = z.featured and z.animals[z.featured].dna.id
	data.island = z.island
	data.lounge = z.lounge
	data.layout = z.layout
	data.materials = z.materials
	data.tiles = z.tiles
	return data
end

local function pair(z,w,a,b)
	local waitLeft=Zoo.breedWait(a,b,workspace:GetServerTimeNow())
	if waitLeft>0 then return false,"Cặp này hồi lai sau "..waitLeft.." giây" end
	if z.cash.Value<150 or w.cash.Value<150 then return false,"Mỗi người cần 150 vàng" end
	for _,owner in {z,w} do
		owner.cash.Value-=150
		local child=Career.child(owner,a,b)
		local _,fresh,placed=giveAnimal(owner,child)
		if fresh and child.gen>0 then owner.cash.Value+=Zoo.DISCOVERY_BONUS*child.gen end
		Field.credit(owner,"breed")
		revealChild(owner,a,b,child,fresh,placed,"Lai chung • "..child.name)
	end
	finishBreed(a,b)
	return true,"Đã lai chung"
end
Social.bind(actions,{store=store,snapshot=snapshot,find=zooOf,give=giveAnimal,add=addAnimal,remove=removeAnimal,pair=pair})

local function saveData(player,z,release)
	pendingSaves+=1
	while z.exchanging or z.saving do task.wait(.1) end
	if not z.canSave or z.released then pendingSaves-=1 return end
	z.saving=true
	local data=snapshot(z)
	for attempt = 1, 3 do
		local lost = false
		local ok, err = pcall(store.UpdateAsync, store, saveKey(player), function(old)
			lost = Zoo.lockedByOther(old, game.JobId, os.time(), LOCK_TIMEOUT)
			if lost then
				return nil
			end
			data.lock = not release and { jobId = game.JobId, time = os.time() } or nil
			return data
		end)
		if lost then
			-- another server owns this save now; writing would overwrite newer progress
			warn("[Zoo] Lost save lock for", player.Name, "- stopped saving on this server")
			z.canSave = false
			break
		end
		if ok then
			z.released=release
			break
		end
		warn("[Zoo] Save attempt", attempt, "failed for", player.Name, err)
		task.wait(2)
	end
	z.saving=nil
	pendingSaves -= 1
end

local function onPlayerAdded(player)
	local index
	for i = 1, #PLOT_CFRAMES do
		if not plotTaken[i] then
			index = i
			break
		end
	end
	if not index then
		player:Kick("Server hết đất làm sở thú, thử server khác nhé")
		return
	end
	plotTaken[index] = true

	local loaded, data = loadData(player)
	if not loaded and not RunService:IsStudio() then
		plotTaken[index] = nil
		-- never start with an empty zoo: a later save would wipe the real one
		player:Kick("Không tải được dữ liệu, vào lại sau nhé")
		return
	end
	if not loaded and game.GameId == 0 then
		print("[Zoo] Bản thử local, không lưu dữ liệu.")
	elseif not loaded then
		warn("[Zoo] Không tải được DataStore (bật Game Settings > Security > Enable Studio Access to API Services, hoặc save đang bị server khác giữ). Chơi không lưu.")
	end
	if not player.Parent then -- left while loading
		plotTaken[index] = nil
		if loaded then
			releaseLock(player)
		end
		return
	end
	local layout=Layout.copy(Zoo.PEN_SLOTS,type(data)=="table" and data.layout)
	local saved = Zoo.deserialize(data,layout)

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = saved.cash
	cash.Parent = stats
	local stars = Instance.new("IntValue")
	stars.Name = "⭐ Sức hút"
	stars.Parent = stats
	stats.Parent = player

	local plotCF = PLOT_CFRAMES[index]
	local center = plotCF.Position
	local z = {
		index = index,
		cf = plotCF,
		center = center,
		cash = cash,
		pens = saved.pens,
		layout = layout,
		materials = type(data)=="table" and Layout.integer(data.materials,0,9999) and data.materials or 0,
		keeper = saved.keeper,
		progress = Progress.copy(type(data)=="table" and data.progress),
		animals = {},
		decor = {},
		discovered = saved.discovered,
		eggs = saved.eggs,
		likes = saved.likes,
		rebirths = saved.rebirths,
		storage = saved.storage,
		liked = {}, -- [userId] = true: zoos this player already liked this session
		stars = stars,
		player = player,
		vips = {}, -- [vipId] = expiry (os.clock)
		nextVisit = 0,
		canSave = loaded,
		userId = player.UserId,
		displayName = player.DisplayName,
	}
	Career.start(z,type(data)=="table" and data or {})
	z.plans=type(data)=="table" and data.plans or {}
	buildPlot(player, z)
	for _,a in z.storage do Career.record(z,a) end
	Keeper.start(z, actions.CleanPoop, function(pos,msg) fxTo(player,"Text",pos + Vector3.yAxis*4,msg) end)
	for _, a in saved.animals do
		if freeSlot(z) then
			addAnimal(z, a)
		elseif #z.storage < Zoo.MAX_STORAGE then -- never lose an animal that doesn't fit
			a.slot = nil
			table.insert(z.storage, a)
		end
	end
	publishStorage(z)
	z.model:SetAttribute("Rebirths", z.rebirths)
	for _, entry in saved.decor do
		if count(z.decor) < Zoo.MAX_DECOR then
			placeDecor(z, entry)
		end
	end
	updateSign(z)
	Expansion.start(z)
	Events.attach(z)
	Construction.start(z,type(data)=="table" and data.tiles)
	for key in z.plans do z.model:SetAttribute("Plan"..key,true) end
	Safari.attach(z,giveAnimal)
	Care.start(z,type(data)=="table" and data or {})
	if z.featured then
		local star=z.animals[z.featured]
		star.exhibited=true
		refreshAnimal(star)
		z.showNext=true
	end
	World.attach(z,type(data)=="table" and data or {})
	Cup.attach(z)
	Career.publish(z)
	z.ready = true -- from here on, new things get spawn effects
	zoos[player] = z

	player:GetAttributeChangedSignal("Carrying"):Connect(function()
		if player:GetAttribute("Carrying") then Care.dismount(z) end
	end)
	local function toPlot(char)
		Care.dismount(z)
		if z.trip then Safari.finish(z) end
		z.onIsland=nil
		z.model:SetAttribute("Travel",nil)
		char:WaitForChild("HumanoidRootPart")
		task.wait() -- let the default spawn finish first
		local pos = plotCF:PointToWorldSpace(Vector3.new(0, 4, PLOT_SIZE / 2 - 21))
		local facing = pos + plotCF.LookVector
		if not z.crossed and z.model:GetAttribute("Tutorial") ~= "Done" then
			local pen = z.layout[math.min(2,z.pens)]
			local x, y = Layout.front(pen, 16)
			pos = plotPoint(z, x, 4, y)
			facing = plotPoint(z, pen.x, 4, pen.z)
		end
		char:PivotTo(CFrame.lookAt(pos, facing))
		-- in case this character spawned before StarterPlayer was changed
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = Zoo.PLAYER_SPEED
			humanoid.UseJumpPower = false
			humanoid.JumpHeight = Zoo.PLAYER_JUMP
		end
	end
	player.CharacterAdded:Connect(toPlot)
	if player.Character then
		task.spawn(toPlot, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayerAdded, p)
end
Players.PlayerRemoving:Connect(function(player)
	local z = zoos[player]
	if z then
		Heist.recall(z)
		Care.dismount(z)
		Social.leave(z)
		zoos[player] = nil
		saveData(player, z, true)
		z.model:Destroy()
		plotTaken[z.index] = nil
	end
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_SECONDS)
		for player, z in zoos do
			task.spawn(saveData, player, z)
		end
	end
end)

game:BindToClose(function()
	for _, z in zoos do Heist.recall(z) end
	for player, z in zoos do
		task.spawn(saveData, player, z, true)
	end
	while pendingSaves > 0 do
		task.wait(0.1)
	end
end)

-- Leaderboard: total appeal, refreshed every couple of seconds
task.spawn(function()
	while true do
		task.wait(2)
		for _, z in zoos do
			local total = math.floor(Zoo.totalAppeal(z.animals, z.decor))
			z.stars.Value = total
			z.model:SetAttribute("Stars", total)
			local protected = Zoo.isProtected(total)
			if protected ~= z.protected then
				z.protected = protected
				z.model:SetAttribute("Protected", protected)
				Heist.setProtected(z, protected)
				updateSign(z)
			end
		end
	end
end)

-- Day / night cycle
local function setPhase(phase, seconds)
	workspace:SetAttribute("Phase", phase)
	workspace:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + seconds)
	local day = phase == "Day"
	TweenService:Create(Lighting, TweenInfo.new(5), {
		ClockTime = day and 14 or 20.5,
		Ambient = day and Color3.fromRGB(118,111,110) or Color3.fromRGB(83,85,130),
		OutdoorAmbient = day and Color3.fromRGB(153,155,158) or Color3.fromRGB(103,115,162),
		Brightness = day and 2.4 or 1.3,
		ColorShift_Top = day and Color3.fromRGB(255,237,203) or Color3.fromRGB(156,194,255),
	}):Play()
end

-- waits until PhaseEnds, which SkipPhase can pull forward
local function waitPhaseEnd()
	local dusk = false
	while workspace:GetServerTimeNow() < workspace:GetAttribute("PhaseEnds") do
		if not dusk and not isNight() and workspace:GetAttribute("PhaseEnds") - workspace:GetServerTimeNow() < 18 then
			dusk = true
			TweenService:Create(Lighting,TweenInfo.new(13),{
				ClockTime = 17.9, ColorShift_Top = Color3.fromRGB(255,147,82),
			}):Play()
		end
		task.wait(0.2)
	end
end

task.spawn(function()
	while true do
		setPhase("Day", Zoo.DAY_SECONDS)
		waitPhaseEnd()
		setPhase("Night", Zoo.NIGHT_SECONDS)
		waitPhaseEnd()
	end
end)

-- Daytime: visitors pay a ticket, animals stroll and perform.
-- The server only decides where/when; clients animate it (see client/Effects.luau).
local function spawnVisitor(z, ticket)
	local uids = {}
	for uid,animal in z.animals do
		if animal.shown then table.insert(uids, uid) end
	end
	local star=z.featured and z.animals[z.featured]
	if star and not star.shown then star=nil end
	local a=star and z.showNext and star or z.animals[uids[math.random(#uids)]]
	z.showNext=a~=star
	local p = z.layout[a.slot]
	local gate = plotPoint(z, math.random(-6, 6), FLOOR_Y, PLOT_SIZE / 2 - 2)
	local x,offset=Layout.front(p,PEN_SIZE/2+3,math.random(-8,8))
	local target=plotPoint(z,x,FLOOR_Y,offset)
	local paving=z.tiles[Layout.cell(math.round(x/6)*6,math.round(offset/6)*6) or ""]
	if paving and paving.id=="Arcade" then ticket=math.ceil(ticket*1.2) end
	if Zoo.AnimalById[a.look.body].region == p.habitat-1 then ticket=math.ceil(ticket*1.2) end
	ticket = Progress.ticket(z.progress,a.slot,ticket)
	ticket = World.ticket(z,a,ticket)
	if z.career.perks.ticket then ticket=math.ceil(ticket*1.15) end
	if a.dna.mood==3 then ticket=math.ceil(ticket*1.08) end
	if (z.fed[a.slot] or 0)>os.clock() then ticket = math.floor(ticket*1.5) end
	if a==star then ticket=math.ceil(ticket*1.5) end
	Field.credit(z,"visits")
	z.cash.Value += ticket
	if a==star and not z.exhibitPaid then
		z.exhibitPaid=true
		Care.publish(z)
		fxTo(z.player,"ExhibitTicket",ticket)
	end
	local vipId
	if math.random() < Zoo.VIP_CHANCE*(z.lounge and 2 or 1) then
		vipId = newId()
		z.vips[vipId] = os.clock() + 30 -- a bit longer than the visit lasts on clients
	end
	local lounge = vipId and z.lounge and plotPoint(z,-59,FLOOR_Y,36) or nil
	fx("Visitor", gate, target, ticket, z.userId, vipId, penPos(z, a.slot), a.gen > 0 or a.rarity ~= nil, a.part, z.center.X,lounge,z.progress.owned.Shop and plotPoint(z,20,FLOOR_Y,24) or z.progress.owned.Cafe and plotPoint(z,-62,FLOOR_Y,24) or nil)
end

local function spawnPoop(z, a)
	if #z.model.Poop:GetChildren() >= Zoo.MAX_POOP then
		return
	end
	local pos = a.home.Position + Vector3.new(math.random(-20, 20) / 10, FLOOR_Y + 0.5, math.random(-20, 20) / 10)
	local poop = newPart({
		Name = newId(),
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(1.2, 1.2, 1.2),
		Position = pos,
		Color = Color3.fromRGB(95, 60, 30),
		CanCollide = false,
	})
	local top = newPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.8, 0.8, 0.8), Position = pos + Vector3.new(0, 0.6, 0), Color = poop.Color, CanCollide = false })
	top.Parent = poop
	billboard(poop, "💩", 2).Parent.Size = UDim2.fromOffset(36, 36)
	-- walking over it cleans it too (owner only), simpler than clicking for young players
	poop.Touched:Connect(function(hit)
		local who = Players:GetPlayerFromCharacter(hit.Parent)
		if who and zoos[who] == z and poop.Parent then
			local pos = poop.Position
			local _, msg = actions.CleanPoop(z, poop.Name)
			fx("Text", pos + Vector3.new(0, 3, 0), msg)
		end
	end)
	poop:SetAttribute("Slot",a.slot)
	poop.Parent = z.model.Poop
end

local function perform(a, trickId)
	a.part:SetAttribute("Trick", trickId)
	a.part:SetAttribute("TrickT0", workspace:GetServerTimeNow())
	a.busyUntil = os.clock() + Zoo.TRICK_SECONDS
end

local function wander(a)
	local angle = math.random() * math.pi * 2
	local dist = math.random() * a.reach
	local to = a.penCenter + Vector3.new(math.cos(angle) * dist, 0, math.sin(angle) * dist)
	local climb = a.perch and os.clock() >= a.climbAt
	if climb then
		to = a.penCenter + Vector3.new(0,0,-8)
	elseif a.perch and to.Z < a.penCenter.Z-6 then
		to += Vector3.new(0,0,5)
	end
	local step = to - a.home.Position
	if step.Magnitude < 1 then
		return
	end
	-- models face +Z, CFrame.lookAt points -Z at the target, so look away from it
	local goal = climb and CFrame.new(to)*CFrame.Angles(0,math.pi,0) or CFrame.lookAt(to, to - step)
	local seconds = step.Magnitude / Zoo.walkSpeed(a)
	a.part:SetAttribute("From", a.home)
	a.part:SetAttribute("To", goal)
	a.part:SetAttribute("Dur", seconds)
	a.part:SetAttribute("T0", workspace:GetServerTimeNow())
	a.home = goal
	a.busyUntil = os.clock() + seconds
	if climb then
		a.part:SetAttribute("ClimbT0",workspace:GetServerTimeNow()+seconds)
		a.busyUntil += 5
		a.climbAt = a.busyUntil + math.random(17,30)
	end
end

task.spawn(function()
	local nextShow = 0
	local daylight = 0
	while true do
		local dt = task.wait(0.5)
		local day = workspace:GetAttribute("Phase") == "Day"
		if day then daylight += dt end
		local showTime = day and os.clock() >= nextShow
		if showTime then
			nextShow = os.clock() + 4
		end
		for _, z in zoos do
			if next(z.animals) then
				local now=workspace:GetServerTimeNow()
				if now >= (z.rankAt or 0) then
					z.rankAt=now+5
					refreshDisplay(z)
				end
				local sunny=workspace:GetAttribute("ZooWeather")=="Nắng"
				for _,a in z.animals do
					if sunny and Zoo.growth(a.born,now)<1 then
						a.born-=dt*.5
						if now>=(a.nextGrowth or 0) then
							a.part:SetAttribute("Born",a.born)
							a.nextGrowth=now+2
						end
					end
					if a.berryUntil and now>=a.berryUntil then
						a.berryUntil=nil
						refreshAnimal(a)
					end
				end
				-- visitors come day and night; fewer at night
				local total = Zoo.totalAppeal(z.animals, z.decor) * Zoo.cleanliness(#z.model.Poop:GetChildren())
				if os.clock() >= z.nextVisit then
					z.nextVisit = os.clock() + Zoo.visitInterval(total) / ((day or z.progress.owned.Hotel) and 1 or Zoo.NIGHT_VISIT_RATE)
					spawnVisitor(z, math.floor(Zoo.ticket(total) * Zoo.rebirthMult(z.rebirths)))
				end
				-- animals sleep at night: no walking, tricks or poop
				if day then
					Expansion.play(z)
					for _, a in z.animals do
						if not a.shown then continue end
						a.nextPoop = a.nextPoop or daylight + math.random(Zoo.POOP_MIN, Zoo.POOP_MAX)
						if daylight >= a.nextPoop then
							a.nextPoop = daylight + math.random(Zoo.POOP_MIN, Zoo.POOP_MAX)
							spawnPoop(z, a)
						end
						if not a.part:GetAttribute("Rider") and os.clock() >= (a.busyUntil or 0) then
							if os.clock()>=a.nextMeal and not a.part:GetAttribute("Following") then
								a.part:SetAttribute("MealAt",workspace:GetServerTimeNow())
								a.busyUntil=os.clock()+3.6
								a.nextMeal=os.clock()+43
							elseif showTime and #a.tricks > 0 then
								perform(a, a.tricks[math.random(#a.tricks)])
							elseif os.clock() >= (a.nextWander or 0) then
								a.nextWander = os.clock() + math.random(3, 7)
								wander(a)
							end
						end
					end
				end
			end
		end
	end
end)
