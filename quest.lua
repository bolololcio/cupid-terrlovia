quest = {}

quest.list = {}
quest.nearNPC = nil
quest.interact_r = 110
quest.notice = nil

function quest.new(n, def)
	local q = {
		npc = n,
		item = def.item,
		amount = def.amount or 1,
		reward = def.reward or 0,
		state = "available",
	}
	table.insert(quest.list, q)
	return q
end

function quest.current(n)
	for _, q in ipairs(quest.list) do
		if q.npc == n and q.state ~= "done" then
			return q
		end
	end
	return nil
end

function quest.progress(q)
	return math.min(inventory.count(q.item), q.amount)
end

function quest.canComplete(q)
	return q.state == "active" and inventory.count(q.item) >= q.amount
end

local function notify(text)
	quest.notice = {text = text, time = 3}
end

function quest.interact()
	local n = quest.nearNPC
	if not n then return end

	local q = quest.current(n)

	if not q then
		notify("Nothing there yet")
	elseif q.state == "available" then
		q.state = "active"
		notify("New quest: bring " .. q.amount .. "x " .. q.item)
	elseif quest.canComplete(q) then
		inventory.remove(q.item, q.amount)
		q.state = "done"
		if q.reward > 0 then
			add_coin(q.reward)
		end
		notify("Quest complete! +" .. q.reward .. " diamonds")
	else
		local missing = q.amount - inventory.count(q.item)
		notify("NPC: You still need " .. missing .. "x " .. q.item)
	end
end

function quest.update(dt)
	if quest.notice then
		quest.notice.time = quest.notice.time - dt
		if quest.notice.time <= 0 then
			quest.notice = nil
		end
	end

	quest.nearNPC = nil
	local best = quest.interact_r * quest.interact_r
	for _, n in ipairs(npc.list) do
		local dx = player.x - n.x
		local dy = player.y - (n.y - n.r)
		local d = dx * dx + dy * dy
		if d <= best then
			best = d
			quest.nearNPC = n
		end
	end
end

local function worldToScreen(x, y)
	local w, h = love.graphics.getWidth(), love.graphics.getHeight()
	return x + math.floor(w / 2 - camera.x), y + math.floor(h / 2 - camera.y)
end

function quest.draw()
	for _, n in ipairs(npc.list) do
		local q = quest.current(n)
		if q then
			local sx, sy = worldToScreen(n.x, n.y - 96)
			if q.state == "available" then
				love.graphics.setColor(1, 0.9, 0.2)
				love.graphics.print("!", sx - 5, sy, 0, 2, 2)
			elseif quest.canComplete(q) then
				love.graphics.setColor(0.3, 1, 0.3)
				love.graphics.print("?", sx - 6, sy, 0, 2, 2)
			else
				love.graphics.setColor(1, 1, 1, 0.7)
				love.graphics.print("?", sx - 6, sy, 0, 2, 2)
			end
		end
	end

	local y = 140
	for _, q in ipairs(quest.list) do
		if q.state == "active" then
			local have = quest.progress(q)

			love.graphics.print("Bring " .. q.amount .. "x " .. q.item, 14, y)
			if have >= q.amount then

				love.graphics.print("Return to the NPC (" .. have .. "/" .. q.amount .. ")", 14, y + 18)
			else

				love.graphics.print(have .. "/" .. q.amount, 14, y + 18)
			end
			y = y + 52
		end
	end

	if quest.nearNPC then
		local q = quest.current(quest.nearNPC)
		local text = "[E] Talk"
		if q and q.state == "available" then
			text = "[E] Accept quest"
		elseif q and quest.canComplete(q) then
			text = "[E] Turn in quest"
		end
		love.graphics.setColor(1, 1, 1)
		love.graphics.print(text, 400, 120)
	end

	if quest.notice then
		local a = math.min(1, quest.notice.time)
		local w, h = love.graphics.getWidth(), love.graphics.getHeight()

		love.graphics.setColor(1, 1, 1, a)
		love.graphics.printf(quest.notice.text, w / 2 - 210, h - 103, 420, "center")
	end

	love.graphics.setColor(1, 1, 1)
end

return quest
