world = require("world")
camera = require("camera")
inventory = require("inventory")
crafting = require("crafting")
daynight = require("daynight")
npc = require("npc")
door = require("door")
entity = require("entity")
quest = require("quest")
drops = require("drops")

gravity = 1500
mining = {tx = nil, ty = nil, time = 0, needed = 0}

local function collides(px, py, r)
	local g = world.grid
	local left   = math.floor((px - r) / g)
	local right  = math.floor((px + r - 0.001) / g)
	local top    = math.floor((py - r) / g)
	local bottom = math.floor((py + r - 0.001) / g)
	for tx = left, right do
		for ty = top, bottom do
			if world.isSolid(tx, ty) then
				return true
			end
		end
	end
	return false
end

local function spawnPlayer()
	local col = 6
	player.x = col * world.grid + world.grid / 2
	player.y = world.surface[col] * world.grid - player.r
	player.vx, player.vy = 0, 0
	player.onGround = false
end

local function resetMining()
	mining.tx, mining.ty = nil, nil
	mining.time = 0
	mining.needed = 0
end

local function mouseToTile(x, y)
	local w, h = love.graphics.getWidth(), love.graphics.getHeight()
	local wx = x - math.floor(w / 2 - camera.x)
	local wy = y - math.floor(h / 2 - camera.y)
	return math.floor(wx / world.grid), math.floor(wy / world.grid)
end

local function findTile(tx, ty)
	for i = #world.tiles, 1, -1 do
		local tile = world.tiles[i]
		if tile[1] == tx and tile[2] == ty then
			return i, tile
		end
	end
	return nil, nil
end

local function inRange(tx, ty)
	local g = world.grid
	local dx = player.x - (tx * g + g / 2)
	local dy = player.y - (ty * g + g / 2)
	return dx * dx + dy * dy <= player.range * player.range
end

local function hasLineOfSight(tx, ty)
	local g = world.grid
	local x0, y0 = player.x, player.y
	local x1, y1 = tx * g + g / 2, ty * g + g / 2
	local dx, dy = x1 - x0, y1 - y0
	local dist = math.sqrt(dx * dx + dy * dy)
	local steps = math.max(1, math.ceil(dist / 8))
	for i = 1, steps do
		local t = i / steps
		local cx = math.floor((x0 + dx * t) / g)
		local cy = math.floor((y0 + dy * t) / g)
		if (cx ~= tx or cy ~= ty) and world.isSolid(cx, cy) then
			return false
		end
	end
	return true
end

local function updateInteractable()
	local g = world.grid
	player.nearInteractable = nil
	for _, tile in ipairs(world.tiles) do
		if tile[4] == true then
			local ix = tile[1] * g + g / 2
			local iy = tile[2] * g + g / 2
			local dx = player.x - ix
			local dy = player.y - iy
			if dx ^ 2 + dy ^ 2 <= player.interact_r * player.interact_r then
				player.nearInteractable = tile
				break
			end
		end
	end
end

local function tileOverlapsPlayer(tx, ty)
	local g = world.grid
	local r = player.r
	local tileLeft, tileTop = tx * g, ty * g
	return player.x + r > tileLeft and player.x - r < tileLeft + g
		and player.y + r > tileTop and player.y - r < tileTop + g
end

local function dropSelectedItem()
	local kind = inventory.selectedType()
	if not kind or inventory.count(kind) <= 0 then
		return
	end

	if not inventory.remove(kind, 1) then
		return
	end

	local dir = player.facing or 1
	local spawnX = player.x + dir * (player.r + 12)
	local spawnY = player.y - 6
	local vx = dir * love.math.random(180, 260)
	local vy = -220

	-- zabezpieczenie, żeby nie wyrzucić itemu w środek ściany
	if collides(spawnX, spawnY, 14) then
		spawnX = player.x
		vx = 0
	end

	drops.spawn(kind, 1, spawnX, spawnY, vx, vy)
end

function love.load()
  entity.load()
	world.load()
	npc.load()
	door.load()
	resetMining()
	drops.list = {}
	entity.spawn("zombie", 20, false, true, true)
	npc.spawn(8, false)
	quest.new(npc.list[1], {item = "wood", amount = 10, reward = 5})
	quest.new(npc.list[1], {item = "stone", amount = 20, reward = 8})
	quest.new(npc.list[1], {item = "iron", amount = 5, reward = 15})
	jump_sfx = love.audio.newSource("sfx/jump.mp3", "static")
	diamond_icon = love.graphics.newImage("sprites/diamond_icon.png")
	heart_icon = love.graphics.newImage("sprites/heart.png")
	love.graphics.setBackgroundColor(.25, .55, 1)
	uiFont = love.graphics.newFont(14)
	coinFont = love.graphics.newFont(50)
	gameOverFont = love.graphics.newFont(60) -- raz, nie w kazdej klatce
	player = {
		x = 0, y = 0,
		r = 24,
		vx = 0, vy = 0,
		speed = 250,
		jumpSpeed = 650,
		onGround = false,
		facing = 1,
		scale = 4,
		interact_r = 100,
		nearInteractable = nil,
		range = 200,
		coins = 5,
		health = 10,
		dead = false,
		kbx = 0,
		hurtTimer = 0
	}
	player.sprite = {
		image = love.graphics.newImage("sprites/player.png"),
		quads = {},
		frameW = 16,
		frameH = 16,
		frames = 4,
		fps = 4,
		time = 0
	}
	player.sprite.image:setFilter("nearest", "nearest")
	for i = 0, player.sprite.frames - 1 do
		player.sprite.quads[i + 1] = love.graphics.newQuad(
			i * player.sprite.frameW, 0,
			player.sprite.frameW, player.sprite.frameH,
			player.sprite.image
		)
	end
	spawnPlayer()
	camera.follow(player.x, player.y)
	daynight.update(0)
end

function love.update(dt)
	if player.dead then return end
	if player.health <= 0 then
		player.dead = true
		player.kbx = 0
		player.hurtTimer = 0
		return
	end

	local realDt = dt
	dt = math.min(dt, 1 / 30)
	daynight.update(realDt)
	npc.update(realDt)
	entity.update(realDt)
	drops.update(realDt)

	local g = world.grid
	local r = player.r
	local moveInput = 0
	if love.keyboard.isDown("a") then moveInput = moveInput - 1 end
	if love.keyboard.isDown("d") then moveInput = moveInput + 1 end
	if moveInput ~= 0 then
		player.facing = moveInput
	end
	player.vx = moveInput * player.speed
	player.vx = player.vx + (player.kbx or 0)
	player.kbx = (player.kbx or 0) * math.max(0, 1 - 8 * dt)
	if math.abs(player.kbx) < 5 then player.kbx = 0 end
	player.hurtTimer = math.max(0, (player.hurtTimer or 0) - dt)
	if player.vx ~= 0 then
		player.sprite.time = player.sprite.time + dt
	else
		player.sprite.time = 0
	end
	local newX = player.x + player.vx * dt
	if collides(newX, player.y, player.r) then
		if player.vx > 0 then
			newX = math.floor((newX + r) / g) * g - r
		elseif player.vx < 0 then
			newX = (math.floor((newX - r) / g) + 1) * g + r
		end
	end
	player.x = newX
	player.vy = player.vy + gravity * dt
	local newY = player.y + player.vy * dt
	player.onGround = false
	if collides(player.x, newY, player.r) then
		if player.vy > 0 then
			newY = math.floor((newY + r) / g) * g - r
			player.onGround = true
		else
			newY = (math.floor((newY - r) / g) + 1) * g + r
		end
		player.vy = 0
	end
	player.y = newY
	if player.y > 5000 then
		spawnPlayer()
	end
	updateInteractable()
	crafting.update(player.nearInteractable)
	door.update(player.nearInteractable)
	quest.update(realDt)
	if love.mouse.isDown(1) then
		local mx, my = love.mouse.getPosition()
		local tx, ty = mouseToTile(mx, my)
		local index, tile = findTile(tx, ty)
		if tile and inRange(tx, ty) and hasLineOfSight(tx, ty) then
			if mining.tx ~= tx or mining.ty ~= ty then
				mining.tx, mining.ty = tx, ty
				mining.time = 0
				mining.needed = world.durability[tile[3]] or 0.5
			end
			mining.time = mining.time + realDt
			if mining.time >= mining.needed then
				world.breakTile(tile)
				table.remove(world.tiles, index)
				if world.solid[tx] then
					world.solid[tx][ty] = nil
				end
				resetMining()
			end
		else
			resetMining()
		end
	else
		resetMining()
	end
	camera.follow(player.x, player.y)
end

function love.draw()
	love.graphics.setFont(uiFont)
	camera.attach()
	world.draw()
	npc.draw()
	entity.draw()
	drops.draw(world.textures)
	if mining.tx then
		local progress = math.min(mining.time / mining.needed, 1)
		love.graphics.setColor(0, 0, 0, progress * 0.6)
		love.graphics.rectangle("fill", mining.tx * world.grid, mining.ty * world.grid, world.grid, world.grid)
	end
	local s = player.sprite
	local frame = math.floor(s.time * s.fps) % s.frames + 1
	if (player.hurtTimer or 0) > 0 then
		love.graphics.setColor(1, 0.3, 0.3)
	else
		love.graphics.setColor(1, 1, 1)
	end
	love.graphics.draw(
		s.image,
		s.quads[frame],
		player.x, player.y - 8,
		0,
		player.scale, player.scale,
		s.frameW / 2, s.frameH / 2
	)
	camera.detach()
	love.graphics.setColor(1, 1, 1)
	love.graphics.print(math.floor(player.x / world.grid), 10, 10)
	love.graphics.print(math.floor(player.y / world.grid), 10, 35)
	love.graphics.print(tostring(player.nearInteractable ~= nil), 10, 60)
	love.graphics.print(daynight.getClock(), 10, 85)
	love.graphics.print(tostring(player.nearInteractable), 10, 105)
	inventory.draw(world.textures)
	crafting.draw(world.textures)
	door.draw()
	quest.draw()
	love.graphics.setFont(coinFont)
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(diamond_icon, love.graphics.getWidth() - 150, 50, 0, 4)
	love.graphics.print(player.coins, love.graphics.getWidth() - 70, 60)

	for i = 1, player.health do
		love.graphics.draw(heart_icon, i * 50 + 100, 470, 0, 3)
	end

	if player.dead then
		local w, h = love.graphics.getWidth(), love.graphics.getHeight()
		love.graphics.setColor(0, 0, 0, 0.6)
		love.graphics.rectangle("fill", 0, 0, w, h)
		love.graphics.setFont(gameOverFont)
		love.graphics.setColor(1, 0.25, 0.25)
		love.graphics.printf("GAME OVER", 0, h / 2 - 70, w, "center")
		love.graphics.setFont(uiFont)
		love.graphics.setColor(1, 1, 1)
		love.graphics.printf("Press R to restart", 0, h / 2 + 10, w, "center")
	end
end

function love.keypressed(key)
	if key == "escape" then
		love.event.quit()
	end
	if key == "r" then
		love.event.quit("restart")
		return
	end
	if player.dead then return end
	if key == "w" and player.onGround then
		player.vy = -player.jumpSpeed
		player.onGround = false
		jump_sfx:play()
	end
	if key == "g" then
		dropSelectedItem()
	end
	--if key == "f" then
	--	local n = npc.list[1]
	--	if n then
	--		n.follow = not n.follow
	--		if not n.follow then
	--			n.target = nil
	--		end
	--	end
	--end
	if crafting.open then
		if key == "up" then
			crafting.move(-1)
		elseif key == "down" then
			crafting.move(1)
		elseif key == "e" then
			crafting.craftSelected()
		end
	else
		if key == "e" and quest.nearNPC then
			quest.interact()
		elseif key == "e" and door.near then
			door.toggle(door.tile)
		end
	end
	local slot = tonumber(key)
	if slot then
		inventory.select(slot)
	end
end

function love.mousepressed(x, y, button, istouch, presses)
	if player.dead then return end
	local tx, ty = mouseToTile(x, y)
	if button == 2 then
		local kind = inventory.selectedType()
		if kind
			and inventory.count(kind) > 0
			and inRange(tx, ty)
			and not world.isSolid(tx, ty)
			and not findTile(tx, ty)
			and not tileOverlapsPlayer(tx, ty) then
			if kind == "door" then
				inventory.remove(kind)
				table.insert(world.tiles, {tx, ty, kind, true})
			else
				inventory.remove(kind)
				table.insert(world.tiles, {tx, ty, kind, false})
			end
			if not world.solid[tx] then
				world.solid[tx] = {}
			end
			world.solid[tx][ty] = true
		end
	end
end

function add_coin(num)
	player.coins = player.coins + num
end
