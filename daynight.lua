daynight = {}

daynight.dayLength = 512
daynight.time = 0.35

local keyframes = {
  {0.00, {0.03, 0.04, 0.15}, 0.55},  -- noc
  {0.22, {0.03, 0.04, 0.15}, 0.55},  -- noc tuż przed świtem
  {0.30, {0.95, 0.55, 0.35}, 0.20},  -- wschód
  {0.40, {0.25, 0.55, 1.00}, 0.00},  -- dzień
  {0.65, {0.25, 0.55, 1.00}, 0.00},  -- dzień
  {0.75, {0.95, 0.45, 0.30}, 0.20},  -- zachód
  {0.83, {0.03, 0.04, 0.15}, 0.55},  -- noc
  {1.00, {0.03, 0.04, 0.15}, 0.55}   -- noc (zapętla się do północy)
}

local function lerp(a, b, t)
  return a + (b - a) * t
end

local function currentLook()
  local t = daynight.time

  for i = 1, #keyframes - 1 do
    local a, b = keyframes[i], keyframes[i + 1]
    if t >= a[1] and t <= b[1] then
      local k = (t - a[1]) / (b[1] - a[1])
      local r = lerp(a[2][1], b[2][1], k)
      local g = lerp(a[2][2], b[2][2], k)
      local bl = lerp(a[2][3], b[2][3], k)
      local dark = lerp(a[3], b[3], k)
      return r, g, bl, dark
    end
  end
  local last = keyframes[#keyframes]
  return last[2][1], last[2][2], last[2][3], last[3]
end

function daynight.update(dt)
  daynight.time = (daynight.time + dt / daynight.dayLength) % 1

  local r, g, b = currentLook()
  love.graphics.setBackgroundColor(r, g, b)
end

function daynight.drawOverlay()
  local _, _, _, dark = currentLook()
  if dark > 0 then
    love.graphics.setColor(0.02, 0.03, 0.12, dark)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
  end
  love.graphics.setColor(1, 1, 1)
end


function daynight.getClock()
  local totalMinutes = math.floor(daynight.time * 24 * 60)
  return string.format("%02d:%02d", math.floor(totalMinutes / 60), totalMinutes % 60)
end

return daynight
