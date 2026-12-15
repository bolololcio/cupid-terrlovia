npc = {}

npc.list = {}

local sheet = {image = nil, quads = {}, frames = 4, frameW = 16, frameH = 16}

local function loadSheet()
  sheet.image = love.graphics.newImage("sprites/npc.png")
  sheet.image:setFilter("nearest", "nearest")
  for i = 0, sheet.frames - 1 do
    sheet.quads[i + 1] = love.graphics.newQuad(
      i * sheet.frameW, 0,
      sheet.frameW, sheet.frameH,
      sheet.image
    )
  end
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

function npc.spawn(tx, followPlayer)
  local x = tx * world.grid + world.grid / 2
  local y = world.surface[tx] * world.grid

  table.insert(npc.list, {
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
    follow = followPlayer
  })
end

function npc.walkTo(n, x, y)
  n.target = {x = x}
end

function npc.load()
  loadSheet()
  --npc.spawn(8, true)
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

  local dir = 0
  if n.target then
    local dx = n.target.x - n.x
    if math.abs(dx) <= n.arriveDist then
      n.prevTarget = n.target
      n.target = nil
    else
      dir = dx > 0 and 1 or -1
    end
  end

  if dir ~= 0 then
    n.facing = dir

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

  n.vx = dir * n.speed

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

  if n.vx ~= 0 then
    n.time = n.time + dt
  else
    n.time = 0
  end
end

function npc.update(dt)
  local physDt = math.min(dt, 1 / 30)

  for _, n in ipairs(npc.list) do
    updateOne(n, physDt)
  end
end

function npc.draw()
  love.graphics.setColor(1, 1, 1)
  for _, n in ipairs(npc.list) do
    local frame = math.floor(n.time * n.fps) % sheet.frames + 1
    love.graphics.draw(
      sheet.image,
      sheet.quads[frame],
      n.x, n.y,
      0,
      n.scale * n.facing, n.scale,
      sheet.frameW / 2, sheet.frameH
    )
  end
end

return npc
