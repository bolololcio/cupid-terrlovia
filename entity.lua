entity = {}

entity.list = {}

local sheets = {}

local function rand(a, b)
	return a + math.random() * (b - a)
end

local function getSheet(name)
	if sheets[name] then
		return sheets[name]
	end
	local s = {image = nil, quads = {}, frames = 4, frameW = 16, frameH = 16}
	s.image = love.graphics.newImage("sprites/" .. name .. ".png")
	s.image:setFilter("nearest", "nearest")
	for i = 0, s.frames - 1 do
		s.quads[i + 1] = love.graphics.newQuad(
			i * s.frameW, 0,
			s.frameW, s.frameH,
			s.image
		)
	end
	sheets[name] = s
	return s
end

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

function entity.spawn(name, tx, followPlayer, wander, hostile)
	getSheet(name)
	local x = tx * world.grid + world.grid / 2
	local y = world.surface[tx] * world.grid

	table.insert(entity.list, {
		name = name,
		x = x, y = y,
		spawnX = x, spawnY = y,
		vx = 0, vy = 0,
		r = 24,
		speed = 120,
		jumpSpeed = 650,
		maxStep = 2,
		arriveDist = 12,
		onGround = false,
		scale = 4,
		fps = 4,
		time = 0,
		facing = 1,
		target = nil,
		prevTarget = nil,
		follow = followPlayer,
		wander = wander or false,
		wanderTimer = rand(1, 4),
		wanderSpeed = 50,
		hostile = hostile or false,
		aggroRange = 400,
		attackRange = 55,
		attackDamage = 1,
		attackCooldown = 1,
		attackTimer = 0
	})
end

function entity.walkTo(n, x, y)
	n.target = {x = x}
end

function entity.load()
	entity.list = {}
end

local function obstacleHeight(n, dir)
	local g = world.grid
	local col = math.floor((n.x + dir * (n.r + 2)) / g)
	local row = math.floor((n.y - 1) / g)

	local h = 0
	while h <= n.maxStep + 1 and world.isSolid(col, row - h) do
		h = h + 1
	end

	if h > 0 and world.isSolid(col, row - h - 1) then
		return 99
	end

	return h
end

local function updateOne(n, dt)
	local g = world.grid
	local r = n.r

	-- wander: co jakis czas losowo rusza w ktoras strone
	if n.wander then
		n.wanderTimer = n.wanderTimer - dt
		if n.wanderTimer <= 0 then
			if n.target and n.target.wander then
				-- koniec spaceru -> postoj
				n.prevTarget = n.target
				n.target = nil
				n.wanderTimer = rand(2, 6)
			elseif not n.target then
				-- start spaceru: losowa strona i dystans
				local dir = math.random() < 0.5 and -1 or 1
				n.target = {x = n.x + dir * rand(2, 6) * g, wander = true}
				n.wanderTimer = rand(2, 5)
			else
				-- ma inny cel (follow / hostile) -> sprawdz za chwile
				n.wanderTimer = 0.5
			end
		end
	end

	if n.follow and player then
		local dx = player.x - n.x
		local dist = math.abs(dx)

		if dist > 250 then
			local targetX = player.x
			if dx > 0 then
				targetX = player.x - 100
			else
				targetX = player.x + 100
			end
			n.target = {x = targetX}
		elseif dist < 80 then
			n.target = nil
		end
	end

	-- hostile: goni gracza, gdy jest blisko
	if n.hostile and player then
		if math.abs(player.x - n.x) < n.aggroRange then
			n.target = {x = player.x}
		end
	end

	local dir = 0
	local moveSpeed = n.speed
	if n.target then
		local dx = n.target.x - n.x
		if math.abs(dx) <= n.arriveDist then
			n.prevTarget = n.target
			n.target = nil
		else
			dir = dx > 0 and 1 or -1
			if n.target.wander then
				moveSpeed = n.wanderSpeed
			end
		end
	end

	if dir ~= 0 then
		n.facing = dir * -1

		if n.onGround then
			local h = obstacleHeight(n, dir)
			if h > 0 then
				if h <= n.maxStep then
					n.vy = -n.jumpSpeed
					n.onGround = false
				else
					n.prevTarget = n.target
					n.target = nil
					dir = 0
				end
			end
		end
	end

	n.vx = dir * moveSpeed

	local cy = n.y - r
	local newX = n.x + n.vx * dt
	if collides(newX, cy, r) then
		if n.vx > 0 then
			newX = math.floor((newX + r) / g) * g - r
		elseif n.vx < 0 then
			newX = (math.floor((newX - r) / g) + 1) * g + r
		end
	end
	n.x = newX

	n.vy = n.vy + gravity * dt
	local newCy = cy + n.vy * dt
	n.onGround = false
	if collides(n.x, newCy, r) then
		if n.vy > 0 then
			newCy = math.floor((newCy + r) / g) * g - r
			n.onGround = true
		else
			newCy = (math.floor((newCy - r) / g) + 1) * g + r
		end
		n.vy = 0
	end
	n.y = newCy + r

	if n.y > 5000 then
		n.x, n.y = n.spawnX, n.spawnY
		n.vx, n.vy = 0, 0
		n.prevTarget = n.target
		n.target = nil
	end

	-- hostile: atak z bliska
	if n.hostile and player then
		n.attackTimer = math.max(0, n.attackTimer - dt)
		local dx = player.x - n.x
		local dy = player.y - (n.y - n.r)
		if n.attackTimer <= 0
			and math.abs(dx) < n.attackRange
			and math.abs(dy) < n.attackRange then
			n.attackTimer = n.attackCooldown
			player.health = player.health - n.attackDamage
			player.hurtTimer = 0.25 -- czerwony blysk na GRACZU
			-- knockback: impuls predkosci, main.lua go plynnie wygasza
			player.kbx = (dx >= 0 and 1 or -1) * 350
			player.vy = -280
			player.onGround = false
		end
	end

	if n.vx ~= 0 then
		n.time = n.time + dt
	else
		n.time = 0
	end
end

function entity.update(dt)
	local physDt = math.min(dt, 1 / 30)

	for _, n in ipairs(entity.list) do
		updateOne(n, physDt)
	end
end

function entity.draw()
	love.graphics.setColor(1, 1, 1)
	for _, n in ipairs(entity.list) do
		local s = getSheet(n.name)
		local frame = math.floor(n.time * n.fps) % s.frames + 1
		love.graphics.draw(
			s.image,
			s.quads[frame],
			n.x, n.y,
			0,
			n.scale * n.facing, n.scale,
			s.frameW / 2, s.frameH
		)
	end
end

return entity
