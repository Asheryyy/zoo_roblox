local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Zoo = require(Shared:WaitForChild("Zoo"))
local DecorPart = require(Shared:WaitForChild("DecorPart"))
local remote = ReplicatedStorage:WaitForChild("ZooAction")
local Effects = require(script:WaitForChild("Effects"))
Effects.start()
require(script:WaitForChild("Activities")).start()

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local cash = player:WaitForChild("leaderstats"):WaitForChild("Cash")
local zooModel = workspace:WaitForChild("Zoos"):WaitForChild("Zoo_" .. player.UserId)
local animalsFolder = zooModel:WaitForChild("Animals")
local decorFolder = zooModel:WaitForChild("Decor")
local poopFolder = zooModel:WaitForChild("Poop")
local ground = zooModel:WaitForChild("Ground")

local Skin = require(script:WaitForChild("ZooSkin"))
local DARK, BLUE, GREEN = Skin.teal, Color3.fromRGB(203,238,250), Skin.mint
local PURPLE, RED, GOLD = Color3.fromRGB(220,193,255), Skin.coral, Skin.gold

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

-- UI ---------------------------------------------------------------------------

local gui = make("ScreenGui", { Name = "ZooUI", ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ui = Skin.mount(gui)
local panel, goal = ui.list, ui.goal

-- test-only button, the server also refuses it outside Studio
local skipButton
if RunService:IsStudio() then
	skipButton = make("TextButton", {
		Size = UDim2.fromOffset(80, 40),
		Position = UDim2.new(0.5, 216, 0, 10),
		BackgroundColor3 = Color3.fromRGB(170, 130, 40),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		Text = "⏩ TEST",
	}, gui)
	make("UICorner", {}, skipButton)
	local cashButton = make("TextButton", {
		Size = UDim2.fromOffset(80, 40),
		Position = UDim2.new(0.5, 300, 0, 10),
		BackgroundColor3 = Color3.fromRGB(50, 130, 80),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		Text = "💰 +$1000",
	}, gui)
	make("UICorner", {}, cashButton)
	cashButton.MouseButton1Click:Connect(function()
		remote:InvokeServer("TestCash")
	end)

	for i,b in {skipButton,cashButton} do
		b.Parent=ui.tools
		b.Position=UDim2.fromOffset((i-1)*87,0)
		b.Size=UDim2.fromOffset(82,34)
		Skin.round(b,10,2)
	end
end

local Activities=require(script:WaitForChild("Lessons"))
local tab = "Animals"
local tabButtons = {}
local selected = {} -- animal uids, at most 2
local tool = nil -- nil | { kind = "place", id, rot, ghost } | { kind = "remove" }
local order = 0
local render
local showToast=ui.notify

local reveal = require(script:WaitForChild("BreedReveal"))
ReplicatedStorage:WaitForChild("ZooFx").OnClientEvent:Connect(function(kind, ...)
	if kind == "BreedReveal" then
		local ok, err = pcall(reveal.show, gui, ...)
		if not ok then
			warn("[BreedReveal]", err)
			showToast(select(6, ...))
		end
	end
end)

local function call(action, ...)
	local ok, success, msg = pcall(remote.InvokeServer, remote, action, ...)
	if ok and success then
		if player.Character and (action=="BuyAnimal" or action=="Career" or action=="Exhibit" or action=="Ride") then
			Effects.reward(player.Character:GetPivot().Position)
		end
		if action=="Breed" then
			table.clear(selected)
			panel.CanvasPosition=Vector2.zero
			if zooModel:GetAttribute("Tutorial")=="Done" then ui.setOpen(false) end
		end
		local a,b=...
		Activities.finish(action=="Nickname" and select(3,...)==true and "Species" or action,action=="Design" and b or a)
	end
	if action ~= "Breed" or not (ok and success) then
		showToast(if ok then msg else "Lỗi kết nối",not (ok and success))
	end
	render()
end

local function item(class, text, color)
	order += 1
	local bg=color or BLUE
	local row=make(class, {
		Size=UDim2.new(1,0,0,44),
		AutomaticSize=Enum.AutomaticSize.Y,
		Text=text, LayoutOrder=order,
		BackgroundColor3=bg,
		TextColor3=bg==DARK and Skin.cream or Skin.ink,
		Font=Enum.Font.GothamBold,TextSize=16,TextWrapped=true,
	},panel)
	make("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),
		PaddingTop=UDim.new(0,7),PaddingBottom=UDim.new(0,7)},row)
	return Skin.round(row,13,class=="TextButton" and 2 or 1)
end

local function button(text, color, onClick, symbol)
	local row=item("TextButton",text,color)
	if symbol then Skin.banner(row,symbol,order) end
	row.Activated:Connect(onClick)
	return row
end

local function shop(items,buy,rowName)
	order=Skin.grid(panel,items,order,function(k)
		return k,k.label,"⭐ "..k.appeal,"$"..k.price,function() buy(k.id) end,tool and tool.id==k.id
	end,rowName)
end

local function note(text,symbol)
	local row=item("TextLabel",text,Skin.cream)
	Skin.banner(row,symbol,order)
end

local function header(text)
	item("TextLabel",text,DARK).Font=Enum.Font.GothamBlack
end

local function displayPet(data,shadow)
	local row=item("TextLabel","",shadow and Skin.gold or Skin.mint)
	row.Size=UDim2.new(1,0,0,172)
	row.AutomaticSize=Enum.AutomaticSize.None
	reveal.card(row,data,shadow)
end
local Notebook=require(script:WaitForChild("Notebook"))
Notebook.mount(zooModel,header,button,call,displayPet,function(top)
	if top then panel.CanvasPosition=Vector2.zero end
	render()
end)
workspace:GetAttributeChangedSignal("ZooLeaders"):Connect(function()
	if tab=="Book" then render() end
end)

local function trickLabels(csv)
	local names = {}
	for id in string.gmatch(csv or "", "[^,]+") do
		table.insert(names, Zoo.TrickById[id].label)
	end
	return table.concat(names, ", ")
end

local function discoveredList()
	local list = string.split(zooModel:GetAttribute("Discovered") or "", ",")
	if list[1] == "" then
		return {}
	end
	return list
end

-- Decor placement --------------------------------------------------------------

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Include
groundParams.FilterDescendantsInstances = { ground }
local function includeGarden(garden)
	if garden.Name=="Garden" and garden:IsA("BasePart") then
		groundParams.FilterDescendantsInstances={ground,garden}
	end
end
zooModel.DescendantAdded:Connect(includeGarden)
local garden=zooModel:FindFirstChild("Garden",true)
if garden then includeGarden(garden) end
local decorParams = RaycastParams.new()
decorParams.FilterType = Enum.RaycastFilterType.Include
decorParams.FilterDescendantsInstances = { decorFolder }

local function pointerRay(input)
	if input and input.UserInputType == Enum.UserInputType.Touch then
		return camera:ScreenPointToRay(input.Position.X, input.Position.Y)
	end
	local m = UserInputService:GetMouseLocation()
	return camera:ViewportPointToRay(m.X, m.Y)
end

-- grid-snapped offset from the plot center under the pointer
local function groundSpot(input)
	local ray = pointerRay(input)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, groundParams)
	if hit then
		-- plots are rotated to face the plaza: work in the plot's own frame
		local p = ground.CFrame:PointToObjectSpace(hit.Position)
		return math.round(p.X), math.round(p.Z)
	end
	return nil
end

local function floorCF(x, z, rot)
	return ground.CFrame * CFrame.new(x, ground.Size.Y / 2, z) * CFrame.Angles(0, rot * math.pi / 2, 0)
end

local Layout=require(game.ReplicatedStorage.Shared.Layout)
local layout
local function refreshLayout()
	layout=HttpService:JSONDecode(zooModel:GetAttribute("Layout") or "null") or Zoo.PEN_SLOTS
end
refreshLayout()
zooModel:GetAttributeChangedSignal("Layout"):Connect(refreshLayout)
local chosen=1
local function snap(input)
	local x,z=groundSpot(input)
	if x and tool.kind=="tile" then return math.round(x/6)*6,math.round(z/6)*6 end
	return x,z
end
local function setTool(newTool)
	if tool and tool.ghost then
		tool.ghost:Destroy()
	end
	tool = newTool
	if tool and tool.kind~="remove" then
		if tool.kind=="place" then
			tool.ghost=DecorPart.make(tool.id,CFrame.new())
		else
			local size=tool.kind=="move" and 28 or 6
			tool.ghost=Instance.new("Part")
			tool.ghost.Anchored=true
			tool.ghost.Size=Vector3.new(size,.5,tool.id=="Fence" and .6 or size)
			tool.ghost.Color=tool.id=="Erase" and GOLD or GREEN
		end
		tool.ghost.Transparency = 0.5
		tool.ghost.CanCollide = false
		tool.ghost.CanQuery = false
		tool.ghost.CastShadow = false
		tool.color = tool.ghost.Color
		tool.ghost.Parent = workspace
	end
	render()
end

RunService.RenderStepped:Connect(function()
	if not (tool and tool.ghost) then
		return
	end
	local x, z = snap()
	tool.ghost.Transparency = x and 0.5 or 1
	if x then
		local cf=floorCF(x,z,tool.rot)
		local ok=Zoo.canBuildHere(x,z,layout,tool.id) or tool.id=="Erase" or (tool.kind=="tile" and Layout.garden(x,z))
		if tool.kind=="move" then
			local preview=Layout.move(layout,chosen,x,z)
			ok=preview~=nil
			if preview then cf=floorCF(preview[chosen].x,preview[chosen].z,0) end
		end
		tool.ghost.CFrame=tool.kind=="place" and DecorPart.cframe(tool.id,cf) or cf*CFrame.new(0,.32,0)
		tool.ghost.Color=ok and tool.color or RED
	end
end)

local choreParams = RaycastParams.new()
choreParams.FilterType = Enum.RaycastFilterType.Include
choreParams.FilterDescendantsInstances = { poopFolder, Effects.visitorFolder }

-- click on poop to clean it, on a golden VIP visitor to collect a tip
local function choreClick(input)
	local ray = pointerRay(input)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, choreParams)
	if not hit then
		return
	end
	if hit.Instance:IsDescendantOf(poopFolder) then
		local poop = hit.Instance
		while poop.Parent ~= poopFolder do
			poop = poop.Parent
		end
		call("CleanPoop", poop.Name)
	elseif hit.Instance:GetAttribute("VipId") then
		local body = hit.Instance
		local ok, success, msg = pcall(remote.InvokeServer, remote, "ClaimVip", body:GetAttribute("VipId"))
		if ok and success then
			Effects.vipClaimed(body)
			Activities.finish("ClaimVip")
		end
		showToast(if ok then msg else "Lỗi kết nối",not (ok and success))
	end
end

local function drawTile(input)
	local x,z=snap(input)
	if not x or (tool.x==x and tool.z==z) then return end
	tool.x,tool.z=x,z
	local ok,success,msg=pcall(remote.InvokeServer,remote,"Tile",tool.id,x,z,tool.rot)
	if not ok or not success then showToast(msg or "Lỗi kết nối",true) end
end
UserInputService.InputEnded:Connect(function(input)
	if tool and tool.drag==input then tool.drag=nil end
end)
task.spawn(function()
	while task.wait(.085) do
		if tool and tool.drag then drawTile(tool.drag.UserInputType==Enum.UserInputType.Touch and tool.drag or nil) end
	end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if not tool then
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			choreClick(input)
		end
		return
	end
	if input.KeyCode == Enum.KeyCode.R and tool.rot then
		tool.rot = (tool.rot + 1) % 4
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.Escape then
		setTool(nil)
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if tool.kind=="move" then
			local x,z=snap(input)
			if x then call("Design",chosen,"Move",x,z) end
		elseif tool.kind=="tile" then
			tool.drag=input
			tool.x=nil
			drawTile(input)
		elseif tool.kind == "place" then
			local x, z = groundSpot(input)
			if x then
				call("BuyDecor", tool.id, x, z, tool.rot)
			end
		else
			local ray = pointerRay(input)
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, decorParams)
			if hit then
				call("SellDecor", hit.Instance.Name)
			end
		end
	end
end)

-- Tabs -------------------------------------------------------------------------

local function renderAnimals()
	local pens = zooModel:GetAttribute("Pens") or Zoo.START_PENS
	local count=item("TextLabel",string.format("🐾  %d/%d   •   👁  %d/%d", #animalsFolder:GetChildren(), pens*2,math.min(#animalsFolder:GetChildren(),Zoo.DISPLAY_LIMIT),Zoo.DISPLAY_LIMIT),Skin.cream)
	count.Size=UDim2.new(1,0,0,28)
	count.AutomaticSize=Enum.AutomaticSize.None
	count.UIPadding.PaddingTop=UDim.new()
	count.UIPadding.PaddingBottom=UDim.new()
	count.UIStroke.Enabled=false
	local expand=zooModel:GetAttribute("Tutorial")=="Expand"
	local function buyPen()
		button(string.format("🔓 Mở rộng chuồng +2  ($%d)", Zoo.penPrice(pens)), GOLD, function()
			call("BuyPen")
		end).Name="BuyPen"
	end
	if expand then buyPen() end
	shop(Zoo.ShopAnimals,function(id)
		call("BuyAnimal",id)
	end,"ShopRow")
	if not expand and pens < Zoo.MAX_ANIMALS then buyPen() end
	local rebirths = zooModel:GetAttribute("Rebirths") or 0
	header(string.format("🔁 Tái sinh: đang x%.1f tiền khách", Zoo.rebirthMult(rebirths)))
	header("Mất hết thú, tiền về $" .. Zoo.START_CASH .. ". Giữ chuồng, nội thất, trứng, sổ.")
	button(string.format("🔁 TÁI SINH ($%d) → x%.1f mãi mãi", Zoo.rebirthPrice(rebirths), Zoo.rebirthMult(rebirths + 1)), PURPLE, function()
		call("Rebirth")
	end)
end

local building=false
local planConfirm
local function renderDecor()
	button(building and "← Nội thất" or "Xây vườn • Sắp xếp chuồng",BLUE,function()
		building=not building
		setTool(nil)
	end,"Decor")
	if building then
		if tool then
			header(tool.kind=="move" and "Bấm đất để dời hoặc bấm chuồng khác để đổi chỗ" or Layout.names[tool.id].." • kéo để vẽ")
			button("Xong (Q)",RED,function() setTool(nil) end)
			if tool.kind=="tile" then button("Xoay (R)",BLUE,function() tool.rot=(tool.rot+1)%4 end) end
			return
		end
		local p=layout[chosen]
		button("Chuồng "..chosen.." • "..Layout.habitats[p.habitat or 1].." → Đổi số",GOLD,function()
			chosen=chosen%(zooModel:GetAttribute("Pens") or 4)+1
			render()
		end)
		button("Dời / đổi chỗ chuồng "..chosen,BLUE,function() setTool({kind="move",rot=0}) end)
		button("Xoay mặt chuồng 90°",BLUE,function() call("Design",chosen,"Rotate") end)
		button("Màu rào • "..Layout.colors[p.color or 1].." →",BLUE,function() call("Design",chosen,"Color") end)
		for _,id in {"Path","Arcade","Pond","Bridge","Fence","Erase","Palm","Waterfall","Fish","Peak","Lantern"} do
			if id=="Palm" then header("Nhiệt đới") elseif id=="Peak" then header("Vườn núi") end
			if id=="Arcade" then header("Đường đèn tại điểm khách dừng • +20% vé") end
			button(Layout.names[id].." • $"..Layout.tiles[id].."/ô",GREEN,function() setTool({kind="tile",id=id,rot=0}) end)
		end
		header("Bản thiết kế • chuồng, sinh cảnh và ô xây")
		for i=1,3 do
			local occupied=zooModel:GetAttribute("Plan"..i)
			for _,mode in (occupied and {"Save","Load"} or {"Save"}) do
				local key=mode..i
				local label=(mode=="Load" and "Áp dụng" or occupied and "Ghi đè" or "Lưu").." bản "..i
				button((planConfirm==key and "Xác nhận • " or "")..label,BLUE,function()
					if occupied and planConfirm~=key then planConfirm=key render() return end
					planConfirm=nil
					call("Plan",i,mode)
				end)
			end
		end
		header("Khu "..chosen.." • tối đa 2 thú")
		for _,m in animalsFolder:GetChildren() do
			if m:GetAttribute("Slot")~=chosen then
				button((m:GetAttribute("AnimalName") or "?").." • #"..tostring(m:GetAttribute("Slot")),BLUE,function() call("Design",chosen,"Resident",m.Name) end)
			end
		end
		header("Vật liệu "..(zooModel:GetAttribute("Materials") or 0).." • Đúng vùng +20% vé")
		for i,name in Layout.habitats do
			if i~=p.habitat then button(name..(i==1 and " • miễn phí" or " • $80 + 2 vật liệu"),GREEN,function() call("Design",chosen,"Habitat",i) end) end
		end
		return
	end
	header(string.format("Nội thất: %d/%d món", #decorFolder:GetChildren(), Zoo.MAX_DECOR))
	if tool and tool.kind == "place" then
		header("Bấm lên đất để đặt " .. Zoo.DecorById[tool.id].label .. " (đỏ = không đặt được)")
		button("↻ Xoay (R)", BLUE, function()
			tool.rot = (tool.rot + 1) % 4
		end)
		button("✖ Xong (Q)", RED, function()
			setTool(nil)
		end)
	elseif tool and tool.kind == "remove" then
		header("Bấm vào món muốn dọn (hoàn " .. math.floor(Zoo.DECOR_REFUND * 100) .. "%)")
		button("✖ Xong (Q)", RED, function()
			setTool(nil)
		end)
	end
	shop(Zoo.Decor,function(id)
		setTool({kind="place",id=id,rot=0})
	end)
	button("🧹 Dọn đồ", BLUE, function()
		setTool({ kind = "remove" })
	end)
end

local selectedStored -- index into the barn list
local function renderStorage()
	local ok, list = pcall(HttpService.JSONDecode, HttpService, zooModel:GetAttribute("Storage") or "[]")
	list = ok and list or {}
	header(string.format("📦 Kho: %d/%d con (không có sức hút, không bị trộm)", #list, Zoo.MAX_STORAGE))
	for i, a in list do
		local picked = selectedStored == i
		local icon = a.r and Zoo.RarityById[a.r] and Zoo.RarityById[a.r].icon or ""
		button(string.format("%s%s%s  ⭐%d", icon, a.m and "✨" or "", a.n, a.a), BLUE, function()
			selectedStored = not picked and i or nil
			render()
		end,picked and "✔" or "📦")
		if picked then
			button("🏠 Đưa ra chuồng", GREEN, function()
				selectedStored = nil
				call("Unstore", i)
			end)
			button("💰 Bán ($" .. Zoo.sellPrice(a.a) .. ")", RED, function()
				selectedStored = nil
				call("SellStored", i)
			end)
		end
	end
end

local function nextPair()
	if zooModel:GetAttribute("Tutorial")~="Done" then return end
	local seen={}
	for _,name in discoveredList() do seen[name]=true end
	local pets=animalsFolder:GetChildren()
	for _,a in pets do
		local body=a:GetAttribute("AnimalName")
		for _,b in pets do
			local head=b:GetAttribute("AnimalName")
			if body and head and body~=head and not seen[Zoo.crossName(body,head)] then
				return "🧬 Chưa có trong sổ • Thân "..body.." + đầu "..head
			end
		end
	end
end

local carePage
local cooldownLabels={}
local function remaining(at)
	return math.max(0,math.ceil((at or 0)-workspace:GetServerTimeNow()))
end
local function renderMine()
	local night = workspace:GetAttribute("Phase") == "Night"
	local firstCross=zooModel:GetAttribute("FirstCross")
	local featured=zooModel:GetAttribute("Featured")
	local step=zooModel:GetAttribute("Tutorial")
	local weather=workspace:GetAttribute("ZooWeather") or "Nắng"
	local climate=Zoo.Weather[weather]
	header(climate[1].." "..weather.." • "..climate[2]..(night and " • Đêm +10% đột biến" or ""))
	if firstCross then note("Lần lai khác loài đầu tiên miễn phí • Hồi lai "..Zoo.BREED_COOLDOWN.." giây","Mine") end
	local list = animalsFolder:GetChildren()
	table.sort(list, function(a, b)
		return tonumber(a.Name) < tonumber(b.Name)
	end)
	local alive = {}
	for _, p in list do
		alive[p.Name] = p
	end
	for i = #selected, 1, -1 do
		if not alive[selected[i]] then
			table.remove(selected, i)
		end
	end
	if ui.nextPair and #selected==0 then note(ui.nextPair,"🧬") end
	if #list == 0 then
		note("Chưa có con nào, qua tab Mua thú nhé","Mine")
	end

	if step=="Space" then
		note("Chuồng đầy • Chọn thú rồi cất vào kho để lấy chỗ cho con lai.","📦")
	end
	local function exhibit(p)
		if p:GetAttribute("Shown")==false then return end
		button("⭐ Trưng bày "..p:GetAttribute("AnimalName").." • +50% vé xem",GOLD,function()
			call("Exhibit",p.Name)
		end).Name="Exhibit"
	end
	local suggested=step=="Exhibit" and alive[zooModel:GetAttribute("TutorialTarget")]
	if suggested then exhibit(suggested) end
	if #selected==2 then
		local a,b=alive[selected[1]]:GetAttribute("AnimalName"),alive[selected[2]]:GetAttribute("AnimalName")
		local free=firstCross and a~=b
		local price=free and "Miễn phí" or "$"..(Notebook.perk("breed") and 100 or Zoo.BREED_COST)
		if step=="Breed" and a==b then
			header("Chọn thêm một loài khác để khám phá con lai")
		end
		local left=math.max(remaining(alive[selected[1]]:GetAttribute("BreedAt")),remaining(alive[selected[2]]:GetAttribute("BreedAt")))
		local row=button("💞 Lai tạo 2 con • "..price,PURPLE,function()
			call("Breed",selected[1],selected[2])
		end)
		row.Name="Breed"
		if left>0 then
			row.Text="Hồi lai • "..left.."s"
			row.Interactable=false
			row.BackgroundColor3=BLUE
		elseif not free and cash.Value < (Notebook.perk("breed") and 100 or Zoo.BREED_COST) then
			local cost=Notebook.perk("breed") and 100 or Zoo.BREED_COST
			row.Text="🎟️  $"..cash.Value.." / $"..cost
			row.BackgroundColor3=BLUE
			row.Interactable=false
			row:SetAttribute("WaitForCash",cost)
		end
	end
	order=Skin.grid(panel,list,order,function(p)
		local idx=table.find(selected,p.Name)
		local art=Zoo.AnimalById[p:GetAttribute("HeadId")] or {}
		local name=p:GetAttribute("SpeciesAlias") or p:GetAttribute("AnimalName") or "?"
		local tricks=trickLabels(p:GetAttribute("Tricks"))
		local detail=tricks~="" and tricks or "♥ "..(p:GetAttribute("Bond") or 0).."/100"
		if featured==p.Name then detail="★ Trưng bày" end
		local left=remaining(p:GetAttribute("BreedAt"))
		if left>0 then
			cooldownLabels[p]=true
			detail="Hồi lai "..left.."s"
		end
		if p:GetAttribute("Rainbow") then detail="🌈 "..detail end
		local role=idx and (idx==1 and "① Thân " or "② Đầu ") or ""
		return art,(p:GetAttribute("Mutant") and "✨" or "")..name,detail,role.."⭐"..(p:GetAttribute("Appeal") or 0),function()
			carePage=nil
			if idx then
				table.remove(selected, idx)
			else
				table.insert(selected, p.Name)
				if #selected > 2 then
					table.remove(selected, 1)
				end
			end
			render()
		end,idx,p.Name
	end)
	for pet in cooldownLabels do
		cooldownLabels[pet]=panel:FindFirstChild("Pet"..pet.Name,true).Detail
	end

	if #selected == 2 then
		local a, b = alive[selected[1]]:GetAttribute("AnimalName") or "?", alive[selected[2]]:GetAttribute("AnimalName") or "?"
		local first,second=alive[selected[1]],alive[selected[2]]
		local body=first:GetAttribute("BodyId")
		local head=(a==b and first or second):GetAttribute("HeadId")
		if body and head then
			header("Bóng dáng dự kiến • chạm để xoay")
			displayPet({look={body=body,head=head},color={130,140,150},gen=1},true)
		end
		local known=table.find(discoveredList(),Zoo.crossName(a,b))
		header(a==b and "Cùng loài • thêm một con" or "Thân "..a.." + đầu "..b..(known and " • Đã có trong sổ" or " • Loài mới!"))
	elseif #selected == 1 then
		local p = alive[selected[1]]
		if (p:GetAttribute("Gen") or 0)>0 and featured~=p.Name and suggested~=p then exhibit(p) end
		local born=p:GetAttribute("Born")
		local age=Zoo.growth(born,workspace:GetServerTimeNow())
		header((p:GetAttribute("Nickname") or p:GetAttribute("AnimalName")).." • "..(age<1 and "Thú con" or "Trưởng thành").." • ♥ "..(p:GetAttribute("Bond") or 0).."/100")
		button("Vuốt ve  +4 ♥",Skin.mint,function() call("Care",p.Name,"Pet") end)
		local slot=p:GetAttribute("Slot")
		local toy=zooModel:GetAttribute("Toy"..slot)
		local function toggle(page)
			carePage=carePage~=page and page or nil
			render()
		end
		local foodButton=button("🍎 Cho ăn",GOLD,function() toggle("Food") end)
		foodButton.Name="FoodMenu"
		if carePage=="Food" then
			for _,food in Zoo.Foods do
				local price=Notebook.perk("feed") and "miễn phí" or "$"..food.cost
				button(food.label.." • "..food.effect.." • "..price,BLUE,function()
					call("Care",p.Name,"Feed",food.id)
				end)
			end
		end
		button(toy and "Đổi đồ chơi • "..Zoo.Toys[toy] or "Đồ chơi • $150 cho cả chuồng • +8% vé",PURPLE,function() toggle("Toys") end)
		if carePage=="Toys" then
			header("Tới gần chuồng "..slot.." để đặt • Đổi món miễn phí • Chơi ban ngày")
			for _,id in {"Ball","Bounce","Pool","Swing","Scratch"} do
				if id==toy then item("TextLabel",Zoo.Toys[id].." ✓",GREEN)
				else button(Zoo.Toys[id],BLUE,function() call("Toy",p.Name,id) end) end
			end
		end
		button(p:GetAttribute("Following") and "Về chuồng" or "★ Yêu thích • đi theo mình",Skin.mint,function() call("Favorite",p.Name) end)
		if p:GetAttribute("Rideable") then
			button(player:GetAttribute("Mount")==p.Name and "Xuống thú" or "Cưỡi thú • tới gần chuồng",Skin.gold,function() call("Ride",p.Name) end)
		end
		Notebook.pet(p)
		local box=item("TextBox","",Skin.cream)
		box.PlaceholderText="Tên mới (tối đa 18 ký tự)"
		box.ClearTextOnFocus=false
		button("Lưu tên",Skin.gold,function() call("Nickname",p.Name,box.Text) end)
		if Notebook.bred(p:GetAttribute("AnimalName")) then
			button("Dùng tên trên cho cả loài trong vườn",Skin.mint,function() call("Nickname",p.Name,box.Text,true) end)
		end
		header("👆 Chọn thêm 1 con để LAI TẠO, hoặc dạy/bán " .. (p:GetAttribute("AnimalName") or "con này") .. ":")
		local known = string.split(p:GetAttribute("Tricks") or "", ",")
		for _, t in Zoo.Tricks do
			if not table.find(known, t.id) then
				button(string.format("🎓 Dạy %s ($%d, +⭐%d)", t.label, t.price, t.appeal), GREEN, function()
					call("Train", p.Name, t.id)
				end)
			end
		end
		button("📦 Cất vào kho", BLUE, function()
			table.clear(selected)
			call("Store", p.Name)
		end)
		button("💰 Bán ($" .. Zoo.sellPrice(p:GetAttribute("Appeal") or 0) .. ")", RED, function()
			table.clear(selected)
			call("Sell", p.Name)
		end)
	end
	renderStorage()
end

local function renderBook()
	if Notebook.open(panel, function()
		require(script.AnimalIndex)(gui, zooModel, discoveredList)
	end) then return end
	local hybrids = {}
	for _, name in discoveredList() do
		if not Zoo.isBaseSpecies(name) then
			table.insert(hybrids, name)
		end
	end
	table.sort(hybrids)
	header(string.format("🧬 Loài lai: %d • Thử đổi thứ tự bố mẹ", #hybrids))
	for _, name in hybrids do
		note(Notebook.species(name),"🧬")
	end
end

-- Egg opening overlay ---------------------------------------------------------------

local opening = false

local function openEgg(forcedRarity)
	if opening then
		return
	end
	opening = true
	local ok, success, msg, rarityId, animal = pcall(remote.InvokeServer, remote, "OpenEgg", forcedRarity)
	if not (ok and success) then
		showToast(if ok then msg else "Lỗi kết nối",not (ok and success))
		opening = false
		return
	end
	local shown, err = pcall(reveal.egg, gui, animal, rarityId)
	if not shown then warn("[Hatch]", err) end
	showToast(msg)

	opening = false
end

local function renderEggs()
	local eggs = zooModel:GetAttribute("Eggs") or 0
	header("🥚 Trứng bí ẩn: bạn có " .. eggs .. " quả")
	button("🐣 MỞ TRỨNG", GOLD, function()
		task.spawn(openEgg)
	end,"Eggs")
	button("🛒 Mua 1 trứng ($" .. Zoo.EGG_PRICE .. ")", GREEN, function()
		call("BuyEgg")
	end,"Coin")
	header("Tỉ lệ nở:")
	local rest = 1
	order=Skin.grid(panel,Zoo.RARITIES,order,function(r)
		local chance = r.id == "common" and rest or r.chance
		rest -= r.chance
		local percent = chance * 100
		local text = percent >= 0.1 and string.format("%.1f%%", percent) or ("1/" .. math.floor(1 / chance + 0.5))
		return r,r.label,"Tỉ lệ nở",text
	end)
	note("Dọn 💩 và bấm khách ⭐VIP để nhặt trứng miễn phí","Eggs")
	if RunService:IsStudio() then
		for _, id in { "epic", "legendary", "mythic" } do
			button("🎰 TEST: nở " .. Zoo.RarityById[id].label, RED, function()
				task.spawn(openEgg, id)
			end)
		end
	end
end

local zoosFolder = workspace:WaitForChild("Zoos")

local function renderVisit()
	if Notebook.social() then return end
	header("Vườn đẹp nhất • 1 phiếu mỗi vòng 5 phút")
	note("Giữ E vào thú nhà người khác để trộm, chạy về nhà. Ai chạm vào bạn là mất!","Mine")
	if zooModel:GetAttribute("Protected") ~= false then
		note("Sở thú của bạn dưới " .. Zoo.NEWBIE_STARS .. "⭐ nên không ai trộm được","🛡️")
	end
	note("Vuốt ve và cho ăn khi có sự kiện chăm thú để nhận trứng","Eggs")
	button("🏡 Về sở thú của mình", BLUE, function()
		call("Visit", player.UserId)
	end,"Visit")
	header("Sở thú trong server (bấm để tới xem):")
	local list = {}
	for _, m in zoosFolder:GetChildren() do
		if m ~= zooModel then
			table.insert(list, m)
		end
	end
	table.sort(list, function(a, b)
		return (a:GetAttribute("Stars") or 0) > (b:GetAttribute("Stars") or 0)
	end)
	if #list == 0 then
		note("Chưa có ai khác trong server","Visit")
	end
	for _, m in list do
		local userId = tonumber(string.sub(m.Name, 5)) -- "Zoo_<userId>"
		local owner = (m:GetAttribute("Protected") ~= false and "🐣 " or "") .. (m:GetAttribute("Owner") or "?")
		button(string.format("👀 %s   ⭐%d   ❤️%d", owner, m:GetAttribute("Stars") or 0, m:GetAttribute("Likes") or 0), GREEN, function()
			call("Visit", userId)
		end,"Visit")
		Notebook.friend(m)
		button("❤️ Thả tim cho " .. owner, PURPLE, function()
			call("Like", userId)
		end)
	end
end

local function updateGoal()
	local animals = animalsFolder:GetChildren()
	local hasTricks, hasHybrid = false, false
	for _, p in animals do
		hasTricks = hasTricks or (p:GetAttribute("Tricks") or "") ~= ""
	end
	for _, name in discoveredList() do
		hasHybrid = hasHybrid or not Zoo.isBaseSpecies(name)
	end
	local text
	local poops = #poopFolder:GetChildren()
	local carried = player:GetAttribute("Carrying")
	local holding=player:GetAttribute("HoldingPet")
	local tutorial=zooModel:GetAttribute("Tutorial")
	local target=zooModel:GetAttribute("TutorialTarget")
	if holding then
		text="🐾  →  🟢   Vào vòng xanh"
	elseif tutorial=="Shop" then
		text="🐒  +  🐧   →   🧬   →   ❓"
	elseif tutorial=="Space" then
		text="Thú → Cất bớt một con vào kho hoặc mở chuồng"
	elseif tutorial=="Partner" then
		text="✓  +  "..(target=="Monkey" and "🐒" or "🐧").."   →   🧬   →   ❓"
	elseif tutorial=="Breed" then
		text="🐾  +  🐾   →   🧬   →   ❓"
	elseif tutorial=="Exhibit" then
		text="🧬  →  ⭐   Trưng bày"
	elseif tutorial=="Ticket" then
		text="⏳  →  🎟️  +50%"
	elseif tutorial=="Expand" then
		text="🔓  Mở chuồng   $"..cash.Value.."/"..Zoo.penPrice(Zoo.START_PENS)
	elseif carried then
		text = "🎒 Đang cầm " .. carried .. " → chạy về sở thú của bạn! Đừng để ai chạm"
	elseif tutorial=="Done" then
		text="🐾  →  🧬  →  ⭐  →  🐾"
	elseif poops > 0 and #animals > 0 then
		text = string.format("🎯 Bấm dọn %d bãi 💩 (đang mất %d%% khách)", poops, math.floor((1 - Zoo.cleanliness(poops)) * 100 + 0.5))
	elseif #animals == 0 then
		text = "🐾  Mua thú đầu tiên      0/1"
	elseif #animals < 2 then
		text = "🎯 Ban ngày khách vào xem trả tiền vé. Mua thêm 1 con nữa"
	elseif not hasHybrid then
		text = "🎯 Chọn 2 con khác loài ở tab 🐾 để lai tạo"
	elseif not hasTricks then
		text = "🎯 Ban đêm dạy thú làm trò để hút khách hơn"
	elseif #decorFolder:GetChildren() == 0 then
		text = "🎯 Mua nội thất ở tab 🌳 để trang trí sở thú"
	elseif (zooModel:GetAttribute("Eggs") or 0) > 0 then
		text = "🎯 Bạn có trứng! Mở ở tab 🥚 thử vận may"
	else
		text = "🎯 Sưu tầm thêm loài lai trong 📖 Sổ"
	end
	ui.defaultGoal=text
	goal.Text=ui.tracked or text
end

function render()
	ui.current=tab
	ui.nextPair=nextPair()
	ui.title(tab)
	for _, c in panel:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	order = 0
	table.clear(cooldownLabels)
	for id, b in tabButtons do
		b.BackgroundColor3 = ui.open and id == tab and GOLD or Skin.cream
	end
	if tab=="Help" then
		Activities.menu(header,button,function() panel.CanvasPosition=Vector2.zero render() end,function() ui.setOpen(false) render() end)
	elseif tab == "Animals" then
		renderAnimals()
	elseif tab == "Decor" then
		renderDecor()
	elseif tab == "Mine" then
		renderMine()
	elseif tab == "Eggs" then
		renderEggs()
	elseif tab == "Visit" then
		renderVisit()
	else
		renderBook()
	end
	updateGoal()
end

-- re-render at most once per frame when the zoo changes
local queued = false
local function queueRender()
	if not queued then
		queued = true
		task.defer(function()
			queued = false
			render()
		end)
	end
end
-- walking/trick attributes change constantly; only these affect the panel
local PANEL_ATTRIBUTES = { BreedAt=true, FoodAt=true, BerryUntil=true, Rainbow=true, DNA=true, AnimalName = true, Appeal = true, Tricks = true, Mutant = true, Bond=true, Following=true, Nickname=true, Slot=true }
PANEL_ATTRIBUTES.DisplayRank, PANEL_ATTRIBUTES.Pinned = true, true
local function watch(p)
	p.AttributeChanged:Connect(function(name)
		if PANEL_ATTRIBUTES[name] then
			queueRender()
		end
	end)
	queueRender()
end
zooModel:GetAttributeChangedSignal("Layout"):Connect(queueRender)
zooModel:GetAttributeChangedSignal("Materials"):Connect(queueRender)
animalsFolder.ChildAdded:Connect(watch)
animalsFolder.ChildRemoved:Connect(queueRender)
for _, p in animalsFolder:GetChildren() do
	watch(p)
end
decorFolder.ChildAdded:Connect(queueRender)
decorFolder.ChildRemoved:Connect(queueRender)
poopFolder.ChildAdded:Connect(updateGoal)
poopFolder.ChildRemoved:Connect(updateGoal)
zooModel.AttributeChanged:Connect(function(name)
	if name=="Career" and tab~="Book" and tab~="Mine" then return end
	if name ~= "Stars" then
		queueRender()
	end
end)
-- other zoos joining/leaving or getting likes refresh the visit list
local function watchZoo(m)
	m.AttributeChanged:Connect(function(name)
		if tab == "Visit" and (name == "Likes" or name=="Votes" or name == "Owner") then
			queueRender()
		end
	end)
	queueRender()
end
zoosFolder.ChildAdded:Connect(watchZoo)
zoosFolder.ChildRemoved:Connect(queueRender)
for _, m in zoosFolder:GetChildren() do
	watchZoo(m)
end
workspace:GetAttributeChangedSignal("Phase"):Connect(queueRender)

ui.help.Activated:Connect(function()
	ui.setOpen(not ui.open or tab~="Help")
	tab="Help"
	panel.CanvasPosition=Vector2.zero
	if tool then setTool(nil) else render() end
end)
ui.close.Activated:Connect(function()
	ui.setOpen(false)
	if tool then setTool(nil) end
	render()
end)
for i,t in {{"Animals","Mua"},{"Decor","Trang trí"},{"Mine","Thú"},{"Eggs","Trứng"},{"Book","Sổ"},{"Visit","Thăm"}} do
	local b=Skin.tab(ui.bar,t[1],t[2],i)
	tabButtons[t[1]]=b
	b.Activated:Connect(function()
		ui.setOpen(not ui.open or tab~=t[1])
		tab=t[1]
		panel.CanvasPosition=Vector2.zero
		if tab ~= "Decor" and tool then
			setTool(nil) -- also renders
		else
			render()
		end
	end)
end

ui.setOpen(false)
function ui.openPets(book)
	tab=book and "Book" or "Mine"
	panel.CanvasPosition=Vector2.zero
	ui.setOpen(true)
	render()
end
render()
require(script:WaitForChild("Guide")).start(gui,ui,zooModel,call,selected)
player:GetAttributeChangedSignal("HoldingPet"):Connect(updateGoal)
workspace:GetAttributeChangedSignal("ZooWeather"):Connect(queueRender)

-- big shortcut so the visit tab is easy to find
local visitButton = make("TextButton", {
	Size = UDim2.fromOffset(200, 50),
	Position = UDim2.new(1, -210, 1, -160),
	BackgroundColor3 = PURPLE,
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	Text = "🏠 Đi tham quan",
}, gui)
make("UICorner", {}, visitButton)
local plazaButton = make("TextButton", {
	Size = UDim2.fromOffset(200, 50),
	Position = UDim2.new(1, -210, 1, -280),
	BackgroundColor3 = Color3.fromRGB(200, 150, 40),
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	Text = "🐾 Bắt thú",
}, gui)
make("UICorner", {}, plazaButton)
plazaButton.MouseButton1Click:Connect(function()
	call("GoPlaza")
end)

-- shield against thieves; its text shows the timer
local lockButton = make("TextButton", {
	Size = UDim2.fromOffset(200, 50),
	Position = UDim2.new(1, -210, 1, -220),
	BackgroundColor3 = BLUE,
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	Text = "🔒 Khóa cổng",
}, gui)
make("UICorner", {}, lockButton)
lockButton.MouseButton1Click:Connect(function()
	call("Lock")
end)
-- home shortcut (only works empty-handed; the server refuses while carrying)
local homeButton = make("TextButton", {
	Size = UDim2.fromOffset(200, 50),
	Position = UDim2.new(1, -210, 1, -340),
	BackgroundColor3 = Color3.fromRGB(60, 160, 80),
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	Text = "🏡 Về nhà",
}, gui)
make("UICorner", {}, homeButton)
homeButton.MouseButton1Click:Connect(function()
	call("Visit", player.UserId)
end)

-- while carrying loot: a glowing line from you to your own gate shows the way home
local gate = zooModel:WaitForChild("Gate")
local gateAttach = make("Attachment", {}, gate)
local homeBeam = make("Beam", {
	Attachment1 = gateAttach,
	Color = ColorSequence.new(Color3.fromRGB(80, 255, 120)),
	Width0 = 1.5,
	Width1 = 1.5,
	FaceCamera = true,
	LightEmission = 1,
	Transparency = NumberSequence.new(0.2),
	Enabled = false,
}, gate)
local homeSign = make("BillboardGui", {
	Size = UDim2.fromOffset(220, 60),
	StudsOffset = Vector3.new(0, 8, 0),
	AlwaysOnTop = true,
	MaxDistance = 2000,
	Enabled = false,
}, gate)
make("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(80, 255, 120),
	TextStrokeTransparency = 0,
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	Text = "🏡 NHÀ BẠN ĐÂY",
}, homeSign)
local function updateHomeGuide()
	local carrying = player:GetAttribute("Carrying") ~= nil
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	homeBeam.Attachment0 = root and root:FindFirstChild("RootAttachment")
	homeBeam.Enabled = carrying and homeBeam.Attachment0 ~= nil
	homeSign.Enabled = carrying
	homeButton.Visible = not carrying
end
player:GetAttributeChangedSignal("Carrying"):Connect(updateHomeGuide)
player.CharacterAdded:Connect(function(char)
	char:WaitForChild("HumanoidRootPart")
	updateHomeGuide()
end)
updateHomeGuide()
player:GetAttributeChangedSignal("Carrying"):Connect(updateGoal)

-- fight buttons (also keys F and G): slap the nearest player, drop a banana trap
local function fightButton(text, row, color, action)
	local b = make("TextButton", {
		Size = UDim2.fromOffset(170, 50),
		Position = UDim2.new(1, -390, 1, row),
		BackgroundColor3 = color,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		Text = text,
	}, gui)
	make("UICorner", {}, b)
	b.MouseButton1Click:Connect(function()
		call(action)
	end)
	return b
end
local slapButton = fightButton("👋 Tát [F]", -160, Color3.fromRGB(220, 80, 60), "Slap")
local trapButton = fightButton("🍌 Bẫy $" .. Zoo.BANANA_PRICE .. " [G]", -220, Color3.fromRGB(200, 170, 30), "Banana")
local down=make("TextButton",{Name="Dismount",Text="Xuống thú",Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Skin.ink,BackgroundColor3=Skin.gold,Size=UDim2.fromOffset(146,44),AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-96)},ui.root)
Skin.round(down,16,2)
down.Activated:Connect(function() call("Ride") end)
local function mountChanged()
	down.Visible=player:GetAttribute("Mount")~=nil
	if down.Visible then ui.setOpen(false) end
end
player:GetAttributeChangedSignal("Mount"):Connect(mountChanged)
mountChanged()
ui.Home,ui.Plaza,ui.Lock,ui.Slap=homeButton,plazaButton,lockButton,slapButton
local desktop = not UserInputService.TouchEnabled
local guard
local function showDefense(open)
	slapButton.Visible = open
	trapButton.Visible = open
	guard.Text = open and "Bảo vệ  −" or "Bảo vệ  +"
	guard.BackgroundColor3 = open and Skin.mint or Skin.cream
end
if desktop then
	homeButton.Text = "Về nhà"
	plazaButton.Text = "Bắt thú"
	visitButton.Text = "Đi tham quan"
	trapButton.Text = "Bẫy $" .. Zoo.BANANA_PRICE .. " [G]"
	guard = make("TextButton", {Name="Guard"}, ui.rail)
	ui.Guard = guard
	Skin.action(ui.rail,homeButton,1,Skin.mint,"Home")
	Skin.action(ui.rail,plazaButton,2,Skin.cream,"Plaza")
	Skin.action(ui.rail,visitButton,3,Skin.cream,"Visit")
	Skin.action(ui.rail,lockButton,4,BLUE,"Lock")
	Skin.action(ui.rail,guard,5,Skin.cream,"Guard")
	Skin.action(ui.rail,slapButton,6,Skin.cream,"Mine")
	Skin.action(ui.rail,trapButton,7,Skin.cream,"Trap")
	showDefense(false)
	guard.Activated:Connect(function() showDefense(not slapButton.Visible) end)
else
	for i,b in {homeButton,plazaButton,visitButton,lockButton,slapButton,trapButton} do
		Skin.action(ui.rail,b,i,({GREEN,GREEN,PURPLE,BLUE,RED,GOLD})[i])
	end
end
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		call("Slap")
	elseif input.KeyCode == Enum.KeyCode.G then
		call("Banana")
	end
end)

-- someone is stealing from my zoo: big banner with a teleport-home button
local robbedBanner = make("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 150),
	Size = UDim2.fromOffset(640, 70),
	BackgroundColor3 = Color3.fromRGB(200, 40, 40),
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBlack,
	TextScaled = true,
	Visible = false,
}, gui)
robbedBanner.Parent=ui.root
robbedBanner.ZIndex=7
Skin.round(robbedBanner,18,3)
local robbedId = 0
robbedBanner.MouseButton1Click:Connect(function()
	robbedBanner.Visible = false
	call("Visit", player.UserId)
end)
ReplicatedStorage:WaitForChild("ZooFx").OnClientEvent:Connect(function(kind, thief, animalName)
	if kind ~= "Robbed" then
		return
	end
	robbedId += 1
	local id = robbedId
	robbedBanner.Text = "🚨 " .. thief .. " đang trộm " .. animalName .. "! BẤM ĐỂ VỀ NHÀ GIỮ THÚ 🏃"
	robbedBanner.Visible = true
	if guard then showDefense(true) end
	for _ = 1, 16 do -- blink for 8 seconds
		if robbedId ~= id or not robbedBanner.Visible then
			return
		end
		robbedBanner.BackgroundColor3 = robbedBanner.BackgroundColor3.R > 0.7 and Color3.fromRGB(140, 20, 20) or Color3.fromRGB(230, 50, 50)
		task.wait(0.5)
	end
	if robbedId == id then
		robbedBanner.Visible = false
	end
end)

visitButton.MouseButton1Click:Connect(function()
	tab = "Visit"
	ui.setOpen(true)
	panel.CanvasPosition=Vector2.zero
	if tool then
		setTool(nil) -- also renders
	else
		render()
	end
end)

if skipButton then
	skipButton.MouseButton1Click:Connect(function()
		call("SkipPhase")
	end)
end

local function gain(label, amount, color)
	label.Parent.BackgroundColor3 = color
	TweenService:Create(label.Parent, TweenInfo.new(.6), { BackgroundColor3 = Skin.cream }):Play()
	if game:GetService("GuiService").ReducedMotionEnabled then return end
	local popup = label:Clone()
	popup.Name = "Gain"
	popup.Text = "+" .. amount
	popup.TextColor3 = color
	popup.TextStrokeTransparency = .1
	popup.TextStrokeColor3 = Skin.ink
	popup.Position = UDim2.fromScale(0, .8)
	popup.Size = UDim2.fromScale(1, .75)
	popup.Parent = label.Parent
	TweenService:Create(popup, TweenInfo.new(.85), {
		Position = UDim2.fromScale(0, 1.6), TextTransparency = 1, TextStrokeTransparency = 1,
	}):Play()
	game:GetService("Debris"):AddItem(popup, .9)
end

local lastEggs = zooModel:GetAttribute("Eggs") or 0
zooModel:GetAttributeChangedSignal("Eggs"):Connect(function()
	local eggs = zooModel:GetAttribute("Eggs")
	if eggs > lastEggs then gain(ui.eggs, eggs - lastEggs, GOLD) end
	lastEggs = eggs
end)

local lastCash = cash.Value
cash.Changed:Connect(function(value)
	if zooModel:GetAttribute("Tutorial")=="Expand" then updateGoal() end
	if value > lastCash then
		gain(ui.cash, "$" .. (value - lastCash), GREEN)
	end
	lastCash = value
end)

while true do
	local night = workspace:GetAttribute("Phase") == "Night"
	local left = math.max(0, math.floor((workspace:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow()))
	local t = workspace:GetServerTimeNow()
	local lockedLeft = (zooModel:GetAttribute("LockedUntil") or 0) - t
	local readyLeft = (zooModel:GetAttribute("LockReadyAt") or 0) - t
	if lockedLeft > 0 then
		lockButton.Text = string.format(desktop and "Đã khóa %ds" or "🛡️ Đang khóa %ds", math.ceil(lockedLeft))
		lockButton.BackgroundColor3 = GREEN
	elseif readyLeft > 0 then
		lockButton.Text = string.format(desktop and "Chờ %ds" or "🔒 Chờ %ds", math.ceil(readyLeft))
		lockButton.BackgroundColor3 = Skin.cream
	else
		lockButton.Text = (desktop and "Khóa cổng " or "🔒 Khóa cổng ") .. Zoo.LOCK_SECONDS .. "s"
		lockButton.BackgroundColor3 = BLUE
	end
	local slapLeft = (player:GetAttribute("SlapReadyAt") or 0) - t
	slapButton.Text = slapLeft > 0 and string.format(desktop and "Tát %ds" or "👋 %ds", math.ceil(slapLeft)) or (desktop and "Tát [F]" or "👋 Tát [F]")
	local weather=workspace:GetAttribute("ZooWeather") or "Nắng"
	ui.cash.Text="$"..cash.Value
	ui.eggs.Text=tostring(zooModel:GetAttribute("Eggs") or 0)
	ui.timeIcon.Text=night and "🌙" or "☀️"
	ui.clock.Text=string.format("%d:%02d",left//60,left%60)
	ui.weather.Text=weather
	ui.weatherIcon.Text=Zoo.Weather[weather][1]
	if ui.open and tab=="Mine" then
		for pet,label in cooldownLabels do
			local left=remaining(pet:GetAttribute("BreedAt"))
			if left==0 then queueRender() else label.Text=label.Text:gsub("%d+s",left.."s") end
		end
		local food=panel:FindFirstChild("FoodMenu")
		local pet=food and animalsFolder:FindFirstChild(selected[1] or "")
		if pet then
			local waitLeft=remaining(pet:GetAttribute("FoodAt"))
			local berry=remaining(pet:GetAttribute("BerryUntil"))
			food.Text="🍎 Cho ăn"..(waitLeft>0 and " • chờ "..waitLeft.."s" or "")..(berry>0 and " • 🍓 +25⭐ "..berry.."s" or "")
		end
		local breed=panel:FindFirstChild("Breed")
		if breed and breed:GetAttribute("WaitForCash") then
			local cost=breed:GetAttribute("WaitForCash")
			if cash.Value>=cost then queueRender() else breed.Text="🎟️  $"..cash.Value.." / $"..cost end
		elseif breed and not breed.Interactable then
			local left=0
			for _,id in selected do
				local pet=animalsFolder:FindFirstChild(id)
				if pet then left=math.max(left,remaining(pet:GetAttribute("BreedAt"))) end
			end
			breed.Text="Hồi lai • "..left.."s"
		end
	end
	task.wait(0.25)
end
