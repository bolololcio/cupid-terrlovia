crafting = {}

crafting.recipes = {
  {input = "wood", output = "plank", amount = 4}
}

function crafting.craftAll()
  local crafted = false

  for _, recipe in ipairs(crafting.recipes) do
    local have = inventory.count(recipe.input)

    if have > 0 then
      inventory.remove(recipe.input, have)
      inventory.add(recipe.output, have * recipe.amount)
      crafted = true
    end
  end

  return crafted
end

return crafting
