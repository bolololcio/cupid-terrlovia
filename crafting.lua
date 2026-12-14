crafting = {}

crafting.open = false
crafting.selected = 1


crafting.recipes = {
  {input = "wood", inputAmount = 1, output = "plank", outputAmount = 4},
  {input = "iron", inputAmount = 2, output = "stone", outputAmount = 32},
  {input = "plank", inputAmount = 6, output = "door", outputAmount = 2}

}

local function canCraft(recipe)
  return inventory.count(recipe.input) >= recipe.inputAmount
end


function crafting.update(nearTile)
  crafting.open = nearTile ~= nil and nearTile[3] == "crafting"
end


function crafting.move(direction)
  local count = #crafting.recipes
  crafting.selected = (crafting.selected - 1 + direction) % count + 1
end


function crafting.craftSelected()
  local recipe = crafting.recipes[crafting.selected]
  if not recipe or not canCraft(recipe) then
    return false
  end

  inventory.remove(recipe.input, recipe.inputAmount)
  inventory.add(recipe.output, recipe.outputAmount)
  return true
end


local function drawItem(textures, kind, x, y, size)
  local texture = textures[kind]
  if texture then
    local scale = size / texture:getWidth()
    love.graphics.draw(texture, x, y, 0, scale, scale)
  else
    love.graphics.print(kind, x, y + size / 2 - 7)
  end
end


function crafting.draw(textures)
  if not crafting.open then
    return
  end

  local rowH = 40
  local px = love.graphics.getWidth() - 220
  local py = 100

  for i, recipe in ipairs(crafting.recipes) do
    local y = py + (i - 1) * rowH


    local alpha = canCraft(recipe) and 1 or 0.4
    love.graphics.setColor(1, 1, 1, alpha)

    -- selection marker
    if i == crafting.selected then
      love.graphics.print(">", px, y + 10)
    end

    drawItem(textures, recipe.input, px + 20, y + 4, 32)
    love.graphics.print("x" .. recipe.inputAmount, px + 58, y + 10)
    love.graphics.print("->", px + 100, y + 10)
    drawItem(textures, recipe.output, px + 125, y + 4, 32)
    love.graphics.print("x" .. recipe.outputAmount, px + 163, y + 10)
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("UP/DOWN - select   E - craft", px, py + #crafting.recipes * rowH + 5)
end

return crafting
