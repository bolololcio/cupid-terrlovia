world = require("world")
camera = require("camera")

function love.load()
  world.load()
  -- Runs once when the game starts.
  x, y = 400, 300
  speed = 200
  camera.follow(x, y)
end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.
  if love.keyboard.isDown("a") then x = x - speed * dt end
  if love.keyboard.isDown("d") then x = x + speed * dt end
  if love.keyboard.isDown("w") then y = y - speed * dt end
  if love.keyboard.isDown("s") then y = y + speed * dt end

  camera.follow(x, y)
end

function love.draw()
  camera.attach()
  world.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.setColor(0.91, 0.29, 0.6)
  love.graphics.circle("fill", x, y, 24)

  camera.detach()

  love.graphics.setColor(1, 1, 1)
  --love.graphics.print("Use the arrow keys to move", 10, 10)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end


