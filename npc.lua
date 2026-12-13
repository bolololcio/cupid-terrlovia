npc = {}

-- {x, y, scale, fps, time, speed, facing, target}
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


function npc.spawn(tx)
  table.insert(npc.list, {
    x = tx * world.grid + world.grid / 2,
    y = world.surface[tx] * world.grid,
    scale = 4,
    fps = 4,
    time = 0,
    speed = 120,
    facing = 1,
    target = nil
  })
end


function npc.walkTo(n, x, y)
  n.target = {x = x, y = y}
end


function npc.load()
  loadSheet()
  npc.spawn(8)
  npc.spawn(10)
end


function npc.update(dt)
  for _, n in ipairs(npc.list) do
    n.time = n.time + dt

    if n.target then
      local dx = n.target.x - n.x
      local dy = n.target.y - n.y
      local dist = math.sqrt(dx * dx + dy * dy)
      local step = n.speed * dt


      if dx > 0 then
        n.facing = 1
      elseif dx < 0 then
        n.facing = -1
      end

      if dist <= step then

        n.x, n.y = n.target.x, n.target.y
        n.target = nil
      else
        n.x = n.x + dx / dist * step
        n.y = n.y + dy / dist * step
      end
    end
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
