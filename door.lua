door = {}

door.near = false
door.tile = nil


function door.load()
  world.textures.door_open = love.graphics.newImage("sprites/door_open.png")
  world.durability.door_open = world.durability.door
end

local function isDoor(tile)
  return tile ~= nil and (tile[3] == "door" or tile[3] == "door_open")
end

local function overlapsPlayer(tile)
  local g = world.grid
  local r = player.r
  local tileLeft, tileTop = tile[1] * g, tile[2] * g
  return player.x + r > tileLeft and player.x - r < tileLeft + g
     and player.y + r > tileTop  and player.y - r < tileTop + g
end

function door.update(nearTile)
  door.tile = isDoor(nearTile) and nearTile or nil
  door.near = door.tile ~= nil
end

function door.toggle(tile)
  local tx, ty = tile[1], tile[2]

  if not world.solid[tx] then
    world.solid[tx] = {}
  end

  if tile[3] == "door" then
    tile[3] = "door_open"
    world.solid[tx][ty] = false
    return true
  end

  if overlapsPlayer(tile) then
    return false
  end

  tile[3] = "door"
  world.solid[tx][ty] = true
  return true
end

function door.draw()
  if not door.near then
    return
  end

  local action = (door.tile[3] == "door") and "open" or "close"
  love.graphics.print("[E] " .. action, 400, 100)
end

return door
