world = {}
world.grid = 64
world.size = 128
world.tiles = {}
world.solid = {}
world.surface = {}

world.colors = {
  grass = {.35, .7, .35},
  dirt  = {.36, .25, .2},
  tree  = {1, 0, 0}
}

world.durability = {
  grass = 0.2,
  dirt = 0.3,
  stone = 0.6,
  iron = 1,
  diamond = 3,
  crafting = 10000
}

world.reserved = {
  [3] = true,
  [8] = true
}

local function dropItem(kind, amount)
  return function(tile)
    local g = world.grid
    local cx = tile[1] * g + g / 2
    local cy = tile[2] * g + g / 2
    drops.spawn(kind, amount or 1, cx, cy)
  end
end

world.onBreak = {
  grass = dropItem("grass"),
  dirt = dropItem("dirt"),
  wood = dropItem("wood"),
  stone = dropItem("stone"),
  iron = dropItem("iron"),
  plank = dropItem("plank"),

  door = dropItem("door"),
  door_open = dropItem("door"),

  diamond = function(tile)
    add_coin(1)
  end,

  crafting = function(tile) end
}

function world.breakTile(tile)
  local handler = world.onBreak[tile[3]]
  if handler then
    handler(tile)
  else
    dropItem(tile[3])(tile)
  end
end

function setTextures()
  love.graphics.setDefaultFilter("nearest", "nearest")
  world.textures = {
    grass = love.graphics.newImage("sprites/grass.png"),
    dirt = love.graphics.newImage("sprites/dirt.png"),
    wood = love.graphics.newImage("sprites/wood.png"),
    stone = love.graphics.newImage("sprites/stone.png"),
    iron = love.graphics.newImage("sprites/iron_ore.png"),
    crafting = love.graphics.newImage("sprites/crafting.png"),
    plank = love.graphics.newImage("sprites/plank.png"),
    door = love.graphics.newImage("sprites/door.png"),
    diamond = love.graphics.newImage("sprites/diamond_ore.png")
  }
end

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
  setTextures()
  math.randomseed(os.time())
  local level = math.random(7, 9)
  for i = -world.size, world.size do
    if math.random(0, 1) == 1 then
      level = level + math.random(-1, 1)
    end
    if level > 10 then
      level = level - 1
    end
    table.insert(world.tiles, {i, level, "grass", false})
    setSolid(i, level)
    world.surface[i] = level

    local hasTree = false
    if not world.reserved[i] and math.random(1, 10) == 1 then
      hasTree = true
      local height = math.random(1, 4)
      for k = 0, height do
        table.insert(world.tiles, {i, level - 1 - k, "wood", false})
      end
    end

    if not world.reserved[i] and math.random(1, 35) == 1 then
      if entity and entity.spawn then
        entity.spawn("cow", i, false, true, false, -1, 4)
      end
    end

    local dirtDepth = math.random(3, 5)

    for j = 1, dirtDepth do
      table.insert(world.tiles, {i, level + j, "dirt", false})
      setSolid(i, level + j)
    end

    for l = dirtDepth + 1, 20 do
      table.insert(world.tiles, {i, level + l, "stone", false})
      setSolid(i, level + l)
    end
  end

  spawn_ore("iron", 80, 6)
  spawn_ore("diamond", 150, 3)

  table.insert(world.tiles, {3, world.surface[3] - 1, "crafting", true})
end

function spawn_ore(name, chance, vein_size)
  for _, tile in ipairs(world.tiles) do
    if tile[3] == "stone" then
      if math.random(1, chance) == 1 then
        tile[3] = name

        local x, y = tile[1], tile[2]

        for m = 1, math.random(1, vein_size) do
          local dir = math.random(1, 4)
          if dir == 1 then
            x = x + 1
          elseif dir == 2 then
            x = x - 1
          elseif dir == 3 then
            y = y + 1
          else
            y = y - 1
          end

          for _, other in ipairs(world.tiles) do
            if other[1] == x and other[2] == y and other[3] == "stone" then
              other[3] = name
            end
          end
        end
      end
    end
  end
end

function world.draw()
  local g = world.grid
  for i, tile in ipairs(world.tiles) do
    local x = tile[1] * g
    local y = tile[2] * g
    local texture = world.textures[tile[3]]

    if texture then
      local sx = g / texture:getWidth()
      local sy = g / texture:getHeight()
      love.graphics.setColor(1, 1, 1)
      love.graphics.draw(texture, x, y, 0, sx, sy)
    else
      local c = world.colors[tile[3]] or {1, 0, 1}
      love.graphics.setColor(c)
      love.graphics.rectangle("fill", x, y, g, g)
    end
  end
end

return world
