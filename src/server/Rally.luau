-- Shared care challenge. No map pickups or travel required.
local F = require(script.Parent.Field)
local Rally = {}
local contribute

function Rally.care(z)
	if contribute then contribute(z) end
end

function Rally.run(zoos,seconds)
	local ends=os.clock()+seconds
	local count,players=0,0
	local contributors={}
	for _,z in zoos do
		if z.ready and next(z.animals) then players+=1 end
	end
	if players==0 then return end
	local goal=3*players
	contribute=function(z)
		if count>=goal or os.clock()>=ends then return end
		contributors[z]=true
		count+=1
	end
	while count<goal and os.clock()<ends do
		workspace:SetAttribute("Rally","Chăm thú cùng nhau • "..count.."/"..goal.." • "..math.ceil(ends-os.clock()).."s")
		task.wait(1)
	end
	contribute=nil
	workspace:SetAttribute("Rally",nil)
	if count<goal then return end
	for z in contributors do
		if zoos[z.player]==z then
			z.cash.Value+=350
			z.materials=math.min(9999,z.materials+2)
			z.model:SetAttribute("Materials",z.materials)
			z.progress.dust+=2
			z.eggs+=1
			z.model:SetAttribute("Eggs",z.eggs)
			F.credit(z,"events")
			F.fxTo(z.player,"GuideDone","ServerRally")
			F.tell(z,"Chăm thú • +350 vàng, 2 vật liệu, 2 sao và 1 trứng")
		end
	end
end

function Rally.start(zoos)
	task.spawn(function()
		task.wait(115)
		while true do
			Rally.run(zoos,75)
			task.wait(105)
		end
	end)
end
return Rally
