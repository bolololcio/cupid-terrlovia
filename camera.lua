camera = {}
camera.x = 0
camera.y = 0

function camera.follow(target_x, target_y)
  camera.x = target_x
  camera.y = target_y
end

function camera.attach()
  love.graphics.push()
  local w, h = love.graphics.getWidth(), love.graphics.getHeight()
  love.graphics.translate(math.floor(w / 2 - camera.x), math.floor(h / 2 - camera.y))
end

function camera.detach()
  love.graphics.pop()
end

return camera
