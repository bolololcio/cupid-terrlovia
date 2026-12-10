world = {}
world.grid = 64
world.tiles = {}
world.solid = {}
world.surface = {}

local function setSolid(tx, ty)
  if not world.solid[tx] then
    world.solid[tx] = {}
  end
  world.solid[tx][ty] = true
end

function world.isSolid(tx, ty)
  local col = world.solid[tx]
  return col ~= nil and col[ty] == true
end

function world.load()
  math.randomseed(os.time())
  local level = math.random(7, 9)
  for i = 0, 32 do
    if math.random(0, 1) == 1 then
      level = level + math.random(-1, 1)
    end
    if level > 10 then
      level = level - 1
    end
    table.insert(world.tiles, {i, level, "grass"})
    setSolid(i, level)
    world.surface[i] = level
    if math.random(1, 10) == 1 then
      local height = math.random(1, 4)
      for k = 0, height do
        table.insert(world.tiles, {i, level - 1 - k, "tree"})
      end
    end
    for j = 1, 10 do
      table.insert(world.tiles, {i, level + j, "dirt"})
      setSolid(i, level + j)
    end
  end
end

function world.draw()
  for i, tile in ipairs(world.tiles) do
    if world.tiles[i][3] == "grass" then
      love.graphics.setColor(.35, .7, .35)
    elseif world.tiles[i][3] == "dirt" then
      love.graphics.setColor(.36, .25, .2)
    elseif world.tiles[i][3] == "tree" then
      love.graphics.setColor(1, 0, 0)
    end
    love.graphics.rectangle("fill", world.tiles[i][1] * world.grid, world.tiles[i][2] * world.grid, world.grid, world.grid)
  end
end

return world
