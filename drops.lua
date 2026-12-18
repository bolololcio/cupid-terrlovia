drops = {}

drops.list = {}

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

function drops.spawn(kind, amount, x, y, vx, vy)
  if not kind or (amount or 1) <= 0 then
    return
  end

  table.insert(drops.list, {
    kind = kind,
    amount = amount or 1,
    x = x,
    y = y,
    vx = vx or love.math.random(-90, 90),
    vy = vy or -260,
    r = 14,
    size = 28,
    age = 0,
    pickupDelay = 0.25,
    magnetDist = 110,
    magnetSpeed = 340
  })
end

function drops.update(dt)
  local physDt = math.min(dt, 1 / 30)
  local g = world.grid

  for i = #drops.list, 1, -1 do
    local d = drops.list[i]
    d.age = d.age + physDt

    if player and d.age >= d.pickupDelay then
      local dx = player.x - d.x
      local dy = player.y - d.y
      local dist = math.sqrt(dx * dx + dy * dy)

      if dist < d.magnetDist and dist > 1 then
        local pull = d.magnetSpeed * (1 - dist / d.magnetDist) + 120
        d.vx = d.vx + (dx / dist) * pull * physDt
        d.vy = d.vy + (dy / dist) * pull * physDt
      end

      if dist <= player.r + d.r + 6 then
        if inventory.add(d.kind, d.amount) then
          table.remove(drops.list, i)
        end
      end
    end

    if drops.list[i] then
      d.vx = d.vx * math.pow(0.15, physDt)
      local newX = d.x + d.vx * physDt
      if collides(newX, d.y, d.r) then
        d.vx = -d.vx * 0.3
      else
        d.x = newX
      end

      d.vy = d.vy + gravity * physDt
      local newY = d.y + d.vy * physDt
      if collides(d.x, newY, d.r) then
        if d.vy > 0 then
          newY = math.floor((newY + d.r) / g) * g - d.r
          d.vy = -d.vy * 0.25
          if math.abs(d.vy) < 40 then
            d.vy = 0
          end
        else
          newY = (math.floor((newY - d.r) / g) + 1) * g + d.r
          d.vy = 0
        end
      end
      d.y = newY
    end
  end
end

function drops.draw(textures)
  for _, d in ipairs(drops.list) do
    local bob = math.sin(d.age * 5) * 4
    local tex = textures[d.kind]

    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.ellipse("fill", d.x, d.y + d.r + 2, 10, 4)

    love.graphics.setColor(1, 1, 1)
    if tex then
      local scale = d.size / tex:getWidth()
      love.graphics.draw(tex, d.x, d.y + bob, 0, scale, scale, tex:getWidth() / 2, tex:getHeight() / 2)
    else
      love.graphics.rectangle("fill", d.x - d.size / 2, d.y - d.size / 2 + bob, d.size, d.size)
    end

    if d.amount > 1 then
      love.graphics.print("x" .. d.amount, d.x + 6, d.y + 4 + bob)
    end
  end
end

return drops
