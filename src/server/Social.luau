local Http = game:GetService("HttpService")
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local L = require(game.ReplicatedStorage.Shared.Layout)
local F = require(script.Parent.Field)
local Safari = require(script.Parent.Safari)
local Exchange = require(script.Parent.Exchange)
local Social = {}
local modes = { Trade = "Trao đổi", Gift = "Tặng thú", Pair = "Lai chung", Trip = "Thám hiểm rừng" }
local function available(z)
	return z
		and z.ready
		and not (z.pending or z.mount or z.trip or z.riding or z.onIsland or z.racing or z.signed or z.exchanging or z.saving or z.player:GetAttribute(
			"Carrying"
		))
		and F.root(z.player) ~= nil
end
local function clear(q)
	for _, z in { q.from, q.to } do
		if z.offer == q then
			z.offer = nil
			z.model:SetAttribute("Offer", nil)
		end
	end
end
function Social.leave(z)
	if z.offer then
		clear(z.offer)
	end
	if z.trip then
		Safari.finish(z)
	end
end
local function describe(a)
	if not a then
		return "—"
	end
	return string.format(
		"%s • F%d • ⭐%d • %s #%s",
		a.name,
		a.gen,
		Zoo.appealOf(a),
		a.mutation or "",
		a.dna.id:sub(1, 6)
	)
end
local function display(q)
	for _, z in { q.from, q.to } do
		local other = z == q.from and q.to or q.from
		z.model:SetAttribute(
			"Offer",
			Http:JSONEncode({
				id = q.id,
				title = modes[q.mode] .. " • @" .. other.player.Name,
				first = q.from.player.Name .. " → " .. describe(q.a),
				second = q.to.player.Name .. " → " .. describe(q.b),
				mine = q.turn == z,
				final = q.turn == q.from,
				mode = q.mode,
			})
		)
	end
	F.tell(q.turn, "Có đề nghị • mở Thăm để xem và xác nhận")
end
function Social.bind(actions, ctx)
	local function valid(q)
		local z, w = q.from, q.to
		if not available(z) or not available(w) or F.zoos[z.player] ~= z or F.zoos[w.player] ~= w then
			return false
		end
		if q.mode ~= "Trip" and (not q.a or z.animals[q.left] ~= q.a) then
			return false
		end
		if (q.mode == "Pair" or q.mode == "Trade") and (not q.b or w.animals[q.right] ~= q.b) then
			return false
		end
		if q.mode == "Gift" and not L.free(w.animals, w.pens) then
			return false
		end
		if q.mode == "Trip" or q.mode == "Pair" then
			for _, owner in { z, w } do
				if not L.free(owner.animals, owner.pens) and #owner.storage >= Zoo.MAX_STORAGE then
					return false
				end
			end
		end
		return true
	end
	function actions.Offer(z, target, mode, left, right)
		local w = ctx.find(target)
		if not w or w == z or not modes[mode] or z.offer or w.offer or (z.nextOffer or 0) > os.clock() then
			return false, "Đang bận hoặc đang có lời mời"
		end
		local q = { from = z, to = w, mode = mode, left = left, right = right, id = Http:GenerateGUID(false), turn = w }
		if mode ~= "Trip" then
			q.a = z.animals[left]
		end
		if mode == "Pair" or mode == "Trade" then
			q.b = w.animals[right]
		end
		if not valid(q) then
			return false, "Kiểm tra thú, chỗ trống và trạng thái hai người"
		end
		q.summary = describe(q.a) .. describe(q.b)
		z.offer = q
		w.offer = q
		z.nextOffer = os.clock() + 5
		display(q)
		task.delay(60, function()
			clear(q)
		end)
		return true, "Đã gửi • hết hạn sau 60 giây"
	end
	function actions.Reply(actor, id, accept)
		local q = actor.offer
		if not q or id ~= q.id then
			return false, "Lời mời hết hạn"
		end
		if accept ~= true then
			clear(q)
			return true, "Đã hủy"
		end
		if q.turn ~= actor then
			return false, "Đợi người kia xác nhận"
		end
		if not valid(q) or q.summary ~= describe(q.a) .. describe(q.b) then
			clear(q)
			return false, "Thú hoặc trạng thái đã thay đổi"
		end
		local z, w = q.from, q.to
		if actor == w then
			q.turn = z
			display(q)
			return true, "Chờ xác nhận cuối"
		end
		clear(q)
		if q.mode == "Trip" then
			Safari.pair(z, w, ctx.give)
			return true, "Cùng lần theo dấu chân • chủ nhóm đặt mồi"
		elseif q.mode == "Pair" then
			local success, msg = ctx.pair(z, w, q.a, q.b)
			if success then
				F.fxTo(z.player,"GuideDone","Pair")
				F.fxTo(w.player,"GuideDone","Pair")
			end
			return success, msg
		end
		z.exchanging = true
		w.exchanging = true
		local ok, result = pcall(Exchange.commit, ctx.store, ctx.snapshot, z, w, q.a, q.b)
		if ok and result then
			ok, result = pcall(function()
				ctx.remove(z, q.left)
				if q.b then
					ctx.remove(w, q.right)
				end
				local function transfer(owner, a, i)
					local copy = Zoo.packAnimal(a)
					copy.pinned = false
					copy.slot = i
					ctx.add(owner, copy)
				end
				if q.b then
					transfer(z, q.b, q.a.slot)
				end
				transfer(w, q.a, q.b and q.b.slot)
				return true
			end)
			if not ok then
				warn("[Exchange] transfer failed", result)
				for _, owner in { z, w } do
					owner.canSave = false
					owner.player:Kick("Hãy vào lại để đồng bộ thú")
				end
			end
		end
		z.exchanging = nil
		w.exchanging = nil
		if not ok or not result then
			F.tell(w, "Giao dịch đã dừng")
			return false, "Không xác nhận được bản lưu"
		end
		F.tell(w, "Đã nhận " .. q.a.name)
		F.fxTo(z.player,"GuideDone","Trade")
		F.fxTo(w.player,"GuideDone","Trade")
		return true, "Giao dịch hoàn tất"
	end
	function actions.Vote(z, id)
		local w = ctx.find(id)
		if not w or z == w or z.voted then
			return false, "Mỗi vòng chỉ bình chọn một lần cho vườn khác"
		end
		z.voted = true
		w.model:SetAttribute("Votes", (w.model:GetAttribute("Votes") or 0) + 1)
		return true, "Đã bình chọn cho " .. w.displayName
	end
	task.spawn(function()
		while true do
			workspace:SetAttribute("VoteEnd", workspace:GetServerTimeNow() + 300)
			task.wait(300)
			local high = 0
			local winners = {}
			for _, z in F.zoos do
				local votes = z.model:GetAttribute("Votes") or 0
				if votes > high then
					high = votes
					winners = {}
				end
				if votes == high and high > 0 then
					table.insert(winners, z.displayName)
				end
				z.voted = nil
				z.model:SetAttribute("Votes", 0)
			end
			if high > 0 then
				for _, z in F.zoos do
					F.tell(
						z,
						"Vườn đẹp nhất • " .. table.concat(winners, ", ") .. " • " .. high .. " phiếu"
					)
				end
			end
		end
	end)
end
return Social
