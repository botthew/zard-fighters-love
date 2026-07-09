local Input = {}

Input.keys = {}
Input.mouse = {x = 0, y = 0, pressed = {}}

function Input.update()
  Input.mouse.x, Input.mouse.y = love.mouse.getPosition()
end

function Input.keypressed(key)
  Input.keys[key] = true
end

function Input.keyreleased(key)
  Input.keys[key] = false
end

function Input.mousepressed(x, y, button)
  Input.mouse.pressed[button] = true
  Input.mouse.x, Input.mouse.y = x, y
end

function Input.mousereleased(x, y, button)
  Input.mouse.pressed[button] = false
end

function Input.isDown(key)
  return Input.keys[key] == true
end

function Input.isMouseDown(button)
  return Input.mouse.pressed[button] == true
end

function Input.getMovement()
  local dx, dy = 0, 0
  if Input.isDown("w") or Input.isDown("up") then dy = dy - 1 end
  if Input.isDown("s") or Input.isDown("down") then dy = dy + 1 end
  if Input.isDown("a") or Input.isDown("left") then dx = dx - 1 end
  if Input.isDown("d") or Input.isDown("right") then dx = dx + 1 end
  if dx ~= 0 and dy ~= 0 then
    dx = dx * 0.707
    dy = dy * 0.707
  end
  return dx, dy
end

function Input.getAimAngle(wx, wy)
  local mx, my = Input.mouse.x, Input.mouse.y
  return math.atan2(my - wy, mx - wx)
end

function Input.wasPressed(key)
  if Input.keys[key] == "pressed" then
    Input.keys[key] = true
    return true
  end
  return false
end

function Input.clearFrame()
  for k, v in pairs(Input.keys) do
    if v == "pressed" then Input.keys[k] = true end
  end
end

return Input
