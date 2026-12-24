-- Both profiles refer to the same decision until their next successful save.
local Http = game:GetService("HttpService")
local Zoo = require(game.ReplicatedStorage.Shared.Zoo)
local Exchange = {}
local function decide(store, key, commit)
	return store:UpdateAsync(key, function(previous)
		if previous ~= nil then
			return previous
		end
		return commit and "yes" or "no"
	end)
end
function Exchange.recover(store, data)
	local tx = data.exchange
	if not tx then
		return
	end
	if decide(store, tx.key, false) == "yes" then
		if tx.out then
			local found = false
			for i, a in data.animals do
				if a.dna.id == tx.out then
					table.remove(data.animals, i)
					found = true
					break
				end
			end
			assert(found, "Missing reserved animal")
		end
		if tx.incoming then
			table.insert(data.animals, tx.incoming)
		end
	end
	data.exchange = nil
end
function Exchange.commit(store, snapshot, z, w, a, b)
	if not store then
		return true
	end
	if not z.canSave or not w.canSave then
		return false
	end
	local key = "x_" .. Http:GenerateGUID(false)
	local function stage(owner, outgoing, incoming)
		local data = snapshot(owner)
		local copy = incoming and Zoo.packAnimal(incoming)
		if copy then
			copy.pinned = false
			copy.slot = outgoing and outgoing.slot
		end
		data.exchange = { key = key, out = outgoing and outgoing.dna.id, incoming = copy }
		local saved = store:UpdateAsync("player_" .. owner.userId, function(old)
			if not old or not old.lock or old.lock.jobId ~= game.JobId then
				return nil
			end
			data.lock = { jobId = game.JobId, time = os.time() }
			return data
		end)
		assert(saved, "Save lock lost")
	end
	local ok, err = pcall(function()
		stage(z, a, b)
		stage(w, b, a)
	end)
	if not ok then
		warn("[Exchange]", err)
		return false
	end
	for attempt = 1, 3 do
		local success, result = pcall(decide, store, key, true)
		if success then
			return result == "yes"
		end
		task.wait(1)
	end
	-- Preserve both prepared profiles on ambiguous writes. Login resolves the decision.
	for _, owner in { z, w } do
		owner.canSave = false
		owner.player:Kick("Đang đồng bộ giao dịch, hãy vào lại sau vài phút")
	end
	return false
end
return Exchange
