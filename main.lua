world = require("world")
camera = require("camera")

gravity = 1500



local function collides(px, py)
  local g = world.grid
  local r = player.r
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

function love.load()
  world.load()
  love.graphics.setBackgroundColor(.25, .55, 1)

  player = {
    x = 0, y = 0,
    r = 24,
    vx = 0, vy = 0,
    speed = 250,
    jumpSpeed = 650,
    onGround = false,
    scale = 4,
    sprite = love.graphics.newImage("sprites/player.png")
  }

  spawnPlayer()
  camera.follow(player.x, player.y)
end

function love.update(dt)

  dt = math.min(dt, 1 / 30)

  local g = world.grid
  local r = player.r


  player.vx = 0
  if love.keyboard.isDown("a") then player.vx = player.vx - player.speed end
  if love.keyboard.isDown("d") then player.vx = player.vx + player.speed end

  local newX = player.x + player.vx * dt
  if collides(newX, player.y) then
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
  if collides(player.x, newY) then
    if player.vy > 0 then
      newY = math.floor((newY + r) / g) * g - r
      player.onGround = true
    else
      newY = (math.floor((newY - r) / g) + 1) * g + r
    end
    player.vy = 0
  end
  player.y = newY


  if player.y > 2000 then
    spawnPlayer()
  end

  camera.follow(player.x, player.y)
end

function love.draw()

  camera.attach()
    world.draw()
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(
      player.sprite,
      player.x, player.y - 8,
      0,
      player.scale, player.scale,
      player.sprite:getWidth() / 2, player.sprite:getHeight() / 2
    )
  camera.detach()

  love.graphics.setColor(1, 1, 1)

end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
  if key == "w" and player.onGround then
    player.vy = -player.jumpSpeed
    player.onGround = false
  end
end


local function mouseToTile(x, y)
  local w, h = love.graphics.getWidth(), love.graphics.getHeight()
  local wx = x - math.floor(w / 2 - camera.x)
  local wy = y - math.floor(h / 2 - camera.y)
  return math.floor(wx / world.grid), math.floor(wy / world.grid)
end

local function tileOverlapsPlayer(tx, ty)
  local g = world.grid
  local r = player.r
  local tileLeft, tileTop = tx * g, ty * g
  return player.x + r > tileLeft and player.x - r < tileLeft + g
     and player.y + r > tileTop  and player.y - r < tileTop + g
end

function love.mousepressed(x, y, button, istouch, presses)
  local tx, ty = mouseToTile(x, y)

  if button == 1 then
    if not world.isSolid(tx, ty) and not tileOverlapsPlayer(tx, ty) then
      table.insert(world.tiles, {tx, ty, "dirt"})

      if not world.solid[tx] then
        world.solid[tx] = {}
      end
      world.solid[tx][ty] = true
    end

  elseif button == 2 then
    for i = #world.tiles, 1, -1 do
      local tile = world.tiles[i]
      if tile[1] == tx and tile[2] == ty then
        table.remove(world.tiles, i)
      end
    end


    if world.solid[tx] then
      world.solid[tx][ty] = nil
    end
  end
end
