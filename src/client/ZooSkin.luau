local TweenService=game:GetService("TweenService")
local GuiService=game:GetService("GuiService")
local function animate(object,duration,properties)
	local tween=TweenService:Create(object,TweenInfo.new(GuiService.ReducedMotionEnabled and 0 or duration,Enum.EasingStyle.Quad),properties)
	tween:Play()
	return tween
end

local rgb, px, uv = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale
local ink, cream, yellow = rgb(14,44,45), rgb(255,249,226), rgb(255,211,39)
local teal, mint, coral = rgb(0,105,93), rgb(113,239,193), rgb(255,111,85)
local Skin = {ink=ink,cream=cream,gold=yellow,teal=teal,mint=mint,coral=coral}
local function round(p,r,stroke)
	local corner = p:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",p)
	corner.CornerRadius=UDim.new(0,r)
	if stroke then
		local edge=Instance.new("UIStroke",p)
		edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		edge.Color=ink
		edge.Thickness=stroke
		edge.LineJoinMode=Enum.LineJoinMode.Round
		if p:IsA("GuiButton") then
			p:GetPropertyChangedSignal("GuiState"):Connect(function()
				local hover=p.GuiState==Enum.GuiState.Hover
				local press=p.GuiState==Enum.GuiState.Press
				animate(edge,press and .05 or .12,{
					Color=press and yellow or hover and teal or ink,
					Thickness=stroke+(press and 2 or hover and 1 or 0),
				})
			end)
		end
	end
	return p
end
Skin.round=round

local function box(parent,name,x,y,w,h,color,r,edge,kind)
	local p=Instance.new(kind or "Frame")
	p.Name=name
	p.Position=px(x,y)
	p.Size=px(w,h)
	p.BorderSizePixel=0
	p.BackgroundTransparency=color and 0 or 1
	p.BackgroundColor3=color or cream
	if r then round(p,r,edge) end
	p.Parent=parent
	return p
end

local function label(parent,name,text,x,y,w,h,size,color)
	local p=box(parent,name,x,y,w,h,nil,nil,nil,"TextLabel")
	p.Font=Enum.Font.GothamBlack
	p.TextColor3=color or ink
	p.Text=text
	p.TextScaled=true
	local limit=Instance.new("UITextSizeConstraint",p)
	limit.MaxTextSize=size
	return p
end

-- Icons occupy a 36 x 36 design grid.
local function icon(parent,id,x,y)
	local f=box(parent,"Icon",x,y,36,36)
	local function shape(a,b,w,h,c,r,angle,edge)
		local p=box(f,"Shape",a,b,w,h,c,r or 20,edge or 0)
		p.Rotation=angle or 0
	end
	if id=="Home" then
		shape(6,13,24,20,cream,4,0,2)
		shape(14,21,8,12,teal,2,0,2)
		shape(1,7,21,8,coral,4,-37,2)
		shape(14,7,21,8,coral,4,37,2)
	elseif id=="Plaza" then
		shape(2,2,32,32,cream,16,0,2)
		shape(14,6,8,24,teal,4,30,2)
		shape(17,6,8,13,coral,4,30)
		shape(15,15,6,6,yellow)
	elseif id=="Lock" then
		shape(8,2,20,24,cream,10,0,2)
		shape(4,14,28,20,yellow,5,0,2)
		shape(15,19,6,10,ink)
	elseif id=="Guard" then
		shape(5,6,26,26,teal,8,45,2)
		shape(3,3,30,17,teal,6,0,2)
		shape(6,10,24,13,teal,4)
		shape(10,14,10,5,cream,3,45)
		shape(15,12,14,5,cream,3,-50)
	elseif id=="Trap" then
		shape(4,4,28,28,yellow,14,0,2)
		shape(1,0,24,23,cream)
		shape(23,2,7,7,ink,2,20)
	elseif id=="Mine" or id=="Coin" then
		if id=="Coin" then shape(0,0,36,36,yellow,18,0,2) end
		local c=id=="Mine" and yellow or rgb(198,112,10)
		local line=id=="Mine" and 2 or 0
		shape(8,16,20,15,c,9,0,line)
		for i,a in {0,9,19,28} do
			shape(a,(i==1 or i==4) and 9 or 2,8,11,c,6,(i-2.5)*15,line)
		end
	elseif id=="Animals" then
		shape(10,1,16,20,yellow,9,0,2)
		shape(13,5,10,13,cream)
		shape(3,11,30,23,yellow,5,0,2)
		shape(7,15,4,12,cream)
	elseif id=="Eggs" then
		shape(5,1,26,34,rgb(255,255,247),16,0,2)
		shape(12,6,8,8,mint)
		shape(20,17,9,9,mint)
		shape(9,21,6,6,mint)
	elseif id=="Decor" then
		shape(14,17,9,18,rgb(174,96,39),3,0,2)
		shape(1,8,34,19,rgb(61,183,67),10,0,2)
		shape(8,0,20,22,rgb(117,219,54),10,0,2)
		shape(6,12,22,11,rgb(117,219,54))
	elseif id=="Book" then
		shape(4,3,28,31,rgb(48,182,255),5,0,2)
		shape(8,26,23,6,cream,3,0,1)
		shape(9,6,3,17,rgb(149,230,255))
		shape(15,9,12,4,cream)
	elseif id=="Visit" then
		shape(2,10,32,23,mint,4,-6,2)
		shape(13,2,17,17,coral,8,45,2)
		shape(18,7,7,7,cream)
	else
		label(f,"Glyph",id,0,0,36,36,30)
	end
	return f
end

local titles={Help="Hướng dẫn",Animals="Mua thú",Decor="Trang trí",Mine="Thú của bạn",Eggs="Trứng",Book="Sổ thú",Visit="Tham quan"}
function Skin.mount(screen)
	local root=box(screen,"HUD",0,0,1,1)
	local scale=Instance.new("UIScale",root)
	local bar=box(root,"Navigation",0,0,626,78,cream,23,3)
	bar.AnchorPoint=Vector2.new(.5,1)
	bar.Position=UDim2.new(.5,0,1,-9)
	local panel=box(root,"Menu",15,73,478,500,cream,22,3)
	local cap=box(panel,"Header",0,0,478,62,teal,20)
	box(cap,"Base",0,35,478,27,teal)
	local emblem=icon(cap,"Mine",19,12)
	local title=label(cap,"Title","",68,4,338,52,32,cream)
	title.TextXAlignment=Enum.TextXAlignment.Left
	local close=box(cap,"Close",421,9,44,44,coral,13,2,"TextButton")
	close.Text="×"
	close.TextSize=37
	close.Font=Enum.Font.GothamBlack
	close.TextColor3=cream
	local list=box(panel,"Content",10,68,458,400,nil,nil,nil,"ScrollingFrame")
	list.Size=UDim2.new(1,-20,1,-80)
	list.AutomaticCanvasSize=Enum.AutomaticSize.Y
	list.CanvasSize=px(0,0)
	list.ScrollBarThickness=5
	list.ScrollBarImageColor3=teal
	local layout=Instance.new("UIListLayout",list)
	layout.SortOrder=Enum.SortOrder.LayoutOrder
	layout.Padding=UDim.new(0,9)
	local pad=Instance.new("UIPadding",list)
	pad.PaddingLeft=UDim.new(0,4)
	pad.PaddingRight=UDim.new(0,10)
	pad.PaddingTop=UDim.new(0,4)
	pad.PaddingBottom=UDim.new(0,6)
	local function chip(id,x,w,symbol)
		local outer=box(root,id,x,12,w,44,cream,22,2.5)
		local art=icon(outer,symbol,4,4)
		return label(outer,"Value","",43,3,w-52,38,21),art
	end
	local cash=chip("Cash",15,149,"Coin")
	local eggs=chip("EggCount",175,92,"Eggs")
	local clock,timeIcon=chip("Time",278,123,"☀️")
	local weather,weatherIcon=chip("Weather",412,118,"☀️")
	local help=box(root,"Help",0,0,126,44,yellow,20,2,"TextButton")
	help.Text="Hướng dẫn"
	help.TextColor3=ink
	help.TextSize=19
	help.Font=Enum.Font.GothamBlack
	local goal=box(root,"Mission",552,12,400,44,cream,22,2,"TextLabel")
	goal.TextScaled=true
	goal.Font=Enum.Font.GothamBlack
	goal.TextColor3=ink
	Instance.new("UITextSizeConstraint",goal).MaxTextSize=19
	local margin=Instance.new("UIPadding",goal)
	margin.PaddingLeft=UDim.new(0,14)
	margin.PaddingRight=UDim.new(0,14)
	local toast=goal:Clone()
	toast.Name="Toast"
	toast.Font=Enum.Font.GothamBold
	toast.BackgroundColor3=teal
	toast.TextColor3=cream
	toast.TextWrapped=true
	toast.Visible=false
	toast.ZIndex=6
	toast.Parent=root
	local rail=box(root,"Actions",0,0,152,344)
	rail.AnchorPoint=Vector2.new(1,0)
	rail.Position=UDim2.new(1,-14,0,75)
	local debugTray=box(root,"StudioTools",0,0,346,36)
	debugTray.AnchorPoint=Vector2.new(1,1)
	debugTray.Position=UDim2.new(1,-12,1,-100)
	debugTray.Visible=false
	local toggle=box(root,"Studio",0,0,70,29,ink,9,nil,"TextButton")
	toggle.AnchorPoint=Vector2.new(1,0)
	toggle.Position=UDim2.new(1,-14,0,18)
	toggle.Text="Studio"
	toggle.TextColor3=cream
	toggle.Font=Enum.Font.GothamBold
	toggle.Visible=game:GetService("RunService"):IsStudio()
	toggle.Activated:Connect(function() debugTray.Visible=not debugTray.Visible end)
	local home,slide
	local function resize()
		local size=screen.AbsoluteSize
		if size.X<1 or size.Y<1 then return end
		local portrait=size.X<size.Y
		local touch=game:GetService("UserInputService").TouchEnabled and not portrait
		local factor=if portrait then math.min(size.X/654,1) else math.min(size.X/1090,size.Y/(touch and 570 or 624),1.32)
		scale.Scale=factor
		local w,h=size.X/factor,size.Y/factor
		root.Size=px(w,h)
		local top=portrait and 124 or 72
		goal.Position=px(portrait and 15 or 550,portrait and 68 or 12)
		local width=portrait and w-30 or math.min(710,w-650)
		goal.Size=px(width-136,44)
		help.Position=goal.Position+px(width-126,0)
		-- Leave the lower left corner free for Roblox's virtual thumbstick.
		home=px(touch and math.min(226,w-675) or 15,top)
		if slide then slide:Cancel() end
		panel.Position=home
		panel.Size=px(478,math.min(664,h-top-101))
		rail.Position=UDim2.new(1,-10,0,top)
		rail.Size=px(portrait and 134 or touch and 152 or 202, touch and 344 or 368)
		toast.Size=goal.Size
		toast.Position=goal.Position
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	local ui={help=help,open=true,root=root,bar=bar,panel=panel,list=list,close=close,cash=cash,eggs=eggs,clock=clock,
		timeIcon=timeIcon.Glyph,weather=weather,weatherIcon=weatherIcon.Glyph,goal=goal,tools=debugTray,rail=rail}
	function ui.setOpen(open)
		if ui.open==open then return end
		ui.open=open
		panel.Interactable=open
		local hidden=px(-490,home.Y.Offset)
		if not panel.Visible then panel.Position=hidden end
		panel.Visible=true
		slide=animate(panel,open and .2 or .15,{Position=open and home or hidden})
		if not open then
			slide.Completed:Once(function()
				if not ui.open then panel.Visible=false end
			end)
		end
	end

	local toastId=0
	function ui.notify(text,failed)
		if not text or text=="" then return end
		toastId+=1
		local id=toastId
		toast.Text=(failed and "!  " or "✓  ")..text
		toast.UIStroke.Color=failed and coral or yellow
		goal.Visible=false
		toast.Visible=true
		toast.AnchorPoint=Vector2.new(0,.3)
		animate(toast,.16,{AnchorPoint=Vector2.zero})
		task.delay(4,function()
			if id~=toastId then return end
			animate(toast,.12,{AnchorPoint=Vector2.new(0,.3)}).Completed:Once(function()
				if id==toastId then
					toast.Visible=false
					goal.Visible=true
				end
			end)
		end)
	end

	local titleId
	function ui.title(id)
		if titleId == id then return end
		titleId = id
		title.Text=titles[id]
		emblem:Destroy()
		emblem=icon(cap,id=="Help" and "❓" or id,19,12)
	end
	return ui
end

function Skin.tab(bar,id,text,index)
	local b=box(bar,id,8+(index-1)*103,7,95,64,cream,16,2,"TextButton")
	b.Text=""
	icon(b,id,29,3)
	label(b,"Caption",text,2,40,91,22,16)
	return b
end

function Skin.action(rail,b,index,color,symbol)
	b.Parent=rail
	b.Position=px(0,(index-1)*54)
	b.Size=UDim2.new(1,0,0,44)
	b.BackgroundColor3=color
	b.TextColor3=ink
	b.Font=Enum.Font.GothamBlack
	b.TextScaled=true
	Instance.new("UITextSizeConstraint",b).MaxTextSize=17
	local pad=Instance.new("UIPadding",b)
	pad.PaddingLeft=UDim.new(0,symbol and 39 or 6)
	pad.PaddingRight=UDim.new(0,6)
	if symbol then
		local art=icon(b,symbol,-32,8)
		Instance.new("UIScale",art).Scale=.76
	end
	round(b,15,2)
end

local palette={rgb(216,249,194),rgb(203,245,251),rgb(255,239,179),rgb(255,210,187),rgb(233,220,255),rgb(211,238,255)}
-- Flat animal badges. All details use the same 100 by 100 local grid.
local function portrait(parent,k)
	local art=box(parent,"Portrait",1,0,100,100)
	local id=k.id
	local tan=rgb(255,207,137)
	local snow=rgb(255,254,246)
	local brown=rgb(125,64,37)
	local navy=rgb(37,46,92)
	local orange=rgb(255,132,18)
	local function draw(x,y,w,h,c,r,angle,edge)
		local p=box(art,"Detail",x,y,w,h,c,r or 50,edge)
		p.Rotation=angle or 0
	end
	local function eyes(y,d)
		for _,side in {-1,1} do
			local x=50+side*d
			draw(x-5,y-6,10,13,ink)
			draw(x-3,y-4,4,4,snow)
		end
	end
	local function ears(c,inner)
		for _,x in {10,66} do
			draw(x,18,24,25,c,14,0,1.6)
			draw(x+5,23,14,15,inner)
		end
	end
	local function muzzle(c,y)
		draw(29,y,42,21,c,10)
		for _,x in {39,56} do draw(x,y+7,5,6,ink) end
	end
	if id=="Bench" then
		for _,x in {21,70} do draw(x,35,9,45,brown,3,0,2) end
		for _,y in {21,38,56} do draw(11,y,78,14,tan,4,0,2) end
	elseif id=="Bush" then
		for i=1,3 do draw(i*22-16,i==2 and 15 or 33,44,45,i==2 and rgb(152,220,54) or rgb(66,179,77),21,0,2) end
		for _,x in {24,48,71} do draw(x,x==48 and 32 or 51,10,10,coral,6,0,1) end
	elseif id=="Lamp" then
		draw(45,38,10,44,teal,4,0,2)
		draw(32,75,36,10,teal,5,0,2)
		draw(30,19,40,36,yellow,11,0,2)
		draw(37,26,8,19,snow)
		draw(25,12,50,12,teal,6,0,2)
	elseif id=="Fountain" then
		local water=rgb(65,188,255)
		draw(42,40,16,37,snow,4,0,2)
		for i=-1,1 do draw(44+i*20,12+math.abs(i)*9,12,26,water,6,-i*40,1.5) end
		draw(21,41,58,15,water,8,0,2)
		draw(9,66,82,18,snow,9,0,2)
		draw(13,66,74,8,water)
	elseif id=="Monkey" then
		ears(brown,tan)
		draw(19,15,62,63,brown,29,0,2)
		for _,x in {26,43} do draw(x,32,32,36,tan) end
		draw(32,51,36,21,tan)
		for i=-1,1 do draw(45+i*4,10+i*6,10,16,yellow,2,i==0 and 90 or 32) end
		eyes(46,13)
		draw(45,58,10,5,brown)
	elseif id=="Penguin" then
		draw(17,17,66,63,navy,29,0,2)
		for i=-1,1 do
			draw(45+i*11,5+math.abs(i)*5,10,22,rgb(94,229,255),3,i*32,1.4)
			draw(48+i*11,8+math.abs(i)*5,4,7,snow,1,i*32)
		end
		for _,x in {24,45} do draw(x,36,31,36,snow) end
		eyes(48,14)
		draw(43,52,14,14,orange,3,45,1)
	elseif id=="Lion" then
		for i=1,12 do
			local a=i*math.pi/6
			draw(39+math.sin(a)*30,34+math.cos(a)*29,23,24,
				i%2==0 and rgb(236,72,21) or rgb(181,41,20),5,45-i*30,1.5)
		end
		draw(13,11,74,72,rgb(215,55,24))
		ears(yellow,orange)
		draw(21,20,58,56,yellow,23,0,1.6)
		draw(32,50,36,20,tan)
		eyes(44,14)
		draw(43,50,14,8,brown,4)
	elseif id=="Zebra" or id=="Giraffe" then
		local striped=id=="Zebra"
		local coat=striped and snow or yellow
		for _,s in {-1,1} do
			draw(42+s*25,17,16,26,coat,9,-s*48,1.6)
			if not striped then
				draw(47+s*12,8,6,21,orange)
				draw(44+s*12,4,12,12,brown)
			end
		end
		draw(23,19,54,60,coat,22,0,2)
		for i=-1,1 do
			draw(46+i*11,18+math.abs(i)*4,8,striped and 19 or 10,striped and ink or brown,3,i*24)
		end
		eyes(47,15)
		muzzle(striped and rgb(134,143,161) or tan,57)
	elseif id=="Hippo" or id=="Rhino" then
		local c=rgb(table.unpack(k.color))
		ears(c,tan)
		draw(16,22,68,54,c,25,0,2)
		draw(15,48,70,33,id=="Hippo" and rgb(232,153,189) or rgb(180,189,205),15,0,2)
		eyes(40,17)
		for _,x in {32,60} do draw(x,58,7,7,ink) end
		if id=="Rhino" then draw(44,32,12,24,snow,6,0,1)
		else for _,x in {26,66} do draw(x,73,8,10,snow,3) end end
	elseif id=="Elephant" or id=="Mammoth" then
		local wool=id=="Mammoth"
		local coat=wool and brown or rgb(127,159,206)
		for _,x in {4,61} do
			draw(x,21,35,51,coat,18,0,2)
			draw(x+6,28,23,36,wool and ink or rgb(239,157,178))
		end
		draw(21,14,58,58,coat,25,0,2)
		for _,s in {-1,1} do
			draw(44+s*16,54,12,wool and 30 or 19,snow,6,s*28,1)
		end
		if wool then
			for i=-2,2 do draw(44+i*10,13,13,22,rgb(86,41,25),6,i*15) end
		end
		eyes(43,15)
		draw(41,51,18,33,coat,7,0,1.5)
		for j=1,3 do draw(45,52+7*j,10,2,ink) end
	else
		local glyphs={Tiger="🐯",Parrot="🦜",Fennec="🦊",PolarBear="🐻‍❄️",Turtle="🐢",
			LavaDragon="🐲",Raptor="🦖",Unicorn="🦄",Dragon="🐉",Phoenix="🔥",GoldenDragon="🐲"}
		label(art,"Glyph",glyphs[id] or k.icon or "🐾",9,6,82,82,60)
	end
end

function Skin.firstBuy(root,kind)
	local b=box(root,"QuickBuy",0,0,288,88,cream,24,3,"TextButton")
	b.Text=""
	b.AnchorPoint=Vector2.new(.5,1)
	b.Position=UDim2.new(.5,0,1,-105)
	local art=box(b,"Pet",6,4,86,80,mint,20)
	require(script.Parent.BreedReveal).card(art,require(game.ReplicatedStorage.Shared.Zoo).newAnimal(kind),false)
	art.Turn:Destroy()
	label(b,"Species",kind.label,99,6,180,28,21)
	local price=box(b,"Price",100,38,178,41,yellow,14,1.5)
	label(price,"Buy","🛒  $"..kind.price,4,1,170,39,24)
	return b
end

function Skin.rewardCard(panel,key,title,hint,tint,claim)
	local card=box(panel,key,0,0,444,0,rgb(255,254,247),14)
	card.LayoutOrder=#panel:GetChildren()
	local y=0
	if title then
		local top=box(card,"Heading",0,0,444,40,tint,14)
		box(top,"Base",0,24,444,16,tint)
		local symbols={Weekly="🎯",Milestone="🏆",Collection="📘",Perk="✨"}
		label(top,"Icon",symbols[key],10,4,32,32,21)
		label(top,"Title",title,49,4,238,32,19).TextXAlignment=Enum.TextXAlignment.Left
		label(top,"Hint",hint,289,6,140,28,15).TextXAlignment=Enum.TextXAlignment.Right
		y=40
	else
		card.BackgroundColor3=tint
	end
	return function(id,text,ready,done,n,goal)
		local h=goal and 60 or key=="Daily" and 56 or 48
		local row=box(card,id or "CheckIn",0,y,444,h)
		if y>40 then box(row,"Divider",16,0,412,1,rgb(222,229,219)) end
		local x=16
		if key=="Daily" then
			label(row,"Calendar","📅",10,8,36,40,25)
			x=52
		end
		local name=label(row,"Task",text,x,goal and 5 or 0,(goal and 240 or 328)-x,goal and 29 or h,16)
		name.TextXAlignment=Enum.TextXAlignment.Left
		name.Font=Enum.Font.GothamBold
		if goal then
			label(row,"Count",math.min(n,goal).."/"..goal,240,5,85,29,15,teal).TextXAlignment=Enum.TextXAlignment.Right
			local track=box(row,"Track",16,37,309,9,rgb(220,232,227),5)
			if n>0 then
				box(track,"Fill",0,0,309*math.min(n/goal,1),9,teal,5)
			end
		end
		if done then
			label(row,"Done","✓ Đã nhận",333,0,103,h,15,teal)
		elseif ready then
			local b=box(row,"Claim",338,(h-36)/2,94,36,yellow,11,1.5,"TextButton")
			b.Text=key=="Perk" and "Chọn" or "Nhận"
			b.Font,b.TextSize,b.TextColor3=Enum.Font.GothamBlack,16,ink
			b.Activated:Connect(function() claim(id) end)
		else
			label(row,"Locked","🔒",338,0,94,h,16)
		end
		y+=h
		card.Size=px(444,y)
	end
end

function Skin.banner(row,symbol,index)
	row.Size=UDim2.new(1,0,0,60)
	row.BackgroundColor3=palette[(index-1)%#palette+1]
	row.Font=Enum.Font.GothamBlack
	row.TextXAlignment=Enum.TextXAlignment.Left
	row.UIPadding.PaddingLeft=UDim.new(0,68)
	row.UIPadding.PaddingRight=UDim.new(0,row:IsA("TextButton") and 60 or 12)
	local badge=box(row,"Badge",-58,0,46,46,cream,15,1.5)
	icon(badge,symbol,5,5)
	if not row:IsA("TextButton") then return end
	local arrow=box(row,"Arrow",0,0,36,34,yellow,13,2)
	arrow.Position=UDim2.new(1,10,.5,-17)
	label(arrow,"Next","›",0,-2,36,34,28)
end

function Skin.grid(panel,items,order,describe,rowName)
	local row
	for i,k in items do
		local art,name,detail,tag,click,active,uid=describe(k,i)
		if i%2==1 then
			order+=1
			row=box(panel,rowName or "CardRow",0,0,444,96)
			row.LayoutOrder=order
		end
		local bg=active and mint or palette[(i-1)%#palette+1]
		local card=box(row,art.id or "Card",((i-1)%2)*227,0,217,96,bg,17,active and 3 or 2,click and "TextButton" or "Frame")
		if uid then card.Name="Pet"..uid end
		if click then
			card.Text=""
			card.Activated:Connect(click)
		end
		portrait(card,art)
		label(card,"NameLabel",name,95,5,115,27,18)
		label(card,"Detail",detail,95,32,115,19,14,teal)
		local badge=box(card,"Badge",99,55,108,33,active and teal or yellow,14,2)
		label(badge,"Value",tag,4,1,100,31,18,active and cream or ink)
	end
	return order
end

return Skin
