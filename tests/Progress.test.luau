local P=require("../src/shared/Progress")
local day=P.day(17*3600)
assert(day==1 and P.day(17*3600-1)==0)
local t=P.copy(nil)
assert(P.ticket(t,1,100)==100 and t.levels[8]==1)
assert(P.advance(t,day,"photos","Lion")==0)
P.advance(t,day,"photos","Lion")
assert(t.counts.photos==1)
for i=2,5 do
	local earned=P.advance(t,day,"photos","Pet"..i)
	assert(earned==(i==5 and 300 or 0))
end
assert(P.advance(t,day,"photos","Pet6")==0)
for _,j in P.jobs do
	local p=P.copy({})
	local sum=0
	for n=1,j[3]+10 do sum+=P.advance(p,day,j[1],tostring(n)) end
	assert(sum==j[4] and p.counts[j[1]]==j[3])
	assert(P.advance(P.copy(p),day,j[1],"extra")==0)
end
t.owned.Hotel=true
t.owned.Cafe=true
t.toys[1]=true
t.levels[1]=10
t.wins=3
local save=P.copy(t)
assert(save.day==day and save.counts.photos==5 and save.wins==3)
assert(P.ticket(save,1,100)==221 and P.ticket(save,2,100)==105)
assert(P.penCost(9)==8100 and P.penCost(10)==nil)
P.reset(save,day+1)
assert(save.counts.photos==0 and not next(save.photos))
assert(t.counts.photos==5 and t.photos.Lion)
assert(save.owned.Hotel and save.wins==3 and save.toys[1])
assert(P.copy({levels={-5,90},owned={Foo=true}}).levels[2]==10)
assert(save.toyKinds[1]=="Ball")
save.toyKinds[1]="Pool"
assert(P.copy(save).toyKinds[1]=="Pool")
for _,event in P.events do
	assert(event[1]~="Stars" and event[1]~="VIP" and event[1]~="Fire")
end
assert(#P.events>0 and #P.catalog==8)
print("Progress tests ok")
