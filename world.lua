world = {}
world.grid = 64
world.tiles = {}

function world.load()
  math.randomseed(os.time())
  local level = math.random(7,9)
  for i = 0, 128 do
    if math.random(0, 1) == 1 then
      level = level + math.random(-1, 1)
    end
    if level > 10 then
      level = level - 1
    end
    table.insert(world.tiles, {i, level, "grass"})
    if math.random(1, 10) == 1 then
      local height = math.random(1, 4)
      for k = 0, height do
        table.insert(world.tiles, {i, level - 1 - k, "tree"})
      end
    end
    for j = 1, 10 do
      table.insert(world.tiles, {i, level + j, "dirt"})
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
