inventory = {}

inventory.items = {}

inventory.order = {"dirt", "stone", "iron", "grass", "wood", "plank", "door"}


inventory.selected = 1

local function isKnown(kind)
  for _, k in ipairs(inventory.order) do
    if k == kind then
      return true
    end
  end
  return false
end

function inventory.count(kind)
  return inventory.items[kind] or 0
end

function inventory.add(kind, amount)
  if not isKnown(kind) then
    return false
  end
  inventory.items[kind] = inventory.count(kind) + (amount or 1)
  return true
end

function inventory.remove(kind, amount)
  amount = amount or 1
  if inventory.count(kind) < amount then
    return false
  end
  inventory.items[kind] = inventory.items[kind] - amount
  return true
end

function inventory.select(slot)
  if slot >= 1 and slot <= #inventory.order then
    inventory.selected = slot
  end
end

function inventory.selectedType()
  return inventory.order[inventory.selected]
end


function inventory.draw(textures)
  local slotSize = 56
  local gap = 6
  local total = #inventory.order * slotSize + (#inventory.order - 1) * gap
  local startX = (love.graphics.getWidth() - total) / 2
  local y = love.graphics.getHeight() - slotSize - 15

  for i, kind in ipairs(inventory.order) do
    local x = startX + (i - 1) * (slotSize + gap)
    local count = inventory.count(kind)


    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", x, y, slotSize, slotSize)


    local texture = textures[kind]
    if texture then
      local scale = (slotSize - 12) / texture:getWidth()
      if count > 0 then
        love.graphics.setColor(1, 1, 1)
      else
        love.graphics.setColor(1, 1, 1, 0.25)
      end
      love.graphics.draw(texture, x + 6, y + 6, 0, scale, scale)
    end

    if i == inventory.selected then
      love.graphics.setColor(1, 0.9, 0.2)
      love.graphics.setLineWidth(3)
    else
      love.graphics.setColor(1, 1, 1, 0.5)
      love.graphics.setLineWidth(1)
    end
    love.graphics.rectangle("line", x, y, slotSize, slotSize)
    love.graphics.setLineWidth(1)

    love.graphics.setColor(1, 1, 1)
    love.graphics.print(i, x + 4, y + 2)
    love.graphics.printf(count, x, y + slotSize - 18, slotSize - 4, "right")
  end

  love.graphics.setColor(1, 1, 1)
end

return inventory
