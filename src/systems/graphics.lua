local Graphics = {}

Graphics.LOGICAL_W = 640
Graphics.LOGICAL_H = 360
Graphics.SCALE = 2

function Graphics.setup()
  love.graphics.setDefaultFilter("nearest", "nearest")
  love.graphics.setBackgroundColor(0.1, 0.12, 0.08)
end

function Graphics.begin()
  local winW, winH = love.graphics.getDimensions()
  Graphics.SCALE = math.max(1, math.floor(math.min(winW / Graphics.LOGICAL_W, winH / Graphics.LOGICAL_H)))
  local offsetX = math.floor((winW - Graphics.LOGICAL_W * Graphics.SCALE) / 2)
  local offsetY = math.floor((winH - Graphics.LOGICAL_H * Graphics.SCALE) / 2)
  love.graphics.push()
  love.graphics.translate(offsetX, offsetY)
  love.graphics.scale(Graphics.SCALE, Graphics.SCALE)
  return offsetX, offsetY
end

function Graphics.finish()
  love.graphics.pop()
end

function Graphics.screenToLogical(sx, sy)
  local winW, winH = love.graphics.getDimensions()
  local scale = math.max(1, math.floor(math.min(winW / Graphics.LOGICAL_W, winH / Graphics.LOGICAL_H)))
  local offsetX = math.floor((winW - Graphics.LOGICAL_W * scale) / 2)
  local offsetY = math.floor((winH - Graphics.LOGICAL_H * scale) / 2)
  return (sx - offsetX) / scale, (sy - offsetY) / scale
end

function Graphics.drawText(text, x, y, size, color, align)
  color = color or {1, 1, 1}
  love.graphics.setColor(color)
  if Graphics.font then
    love.graphics.setFont(Graphics.font)
  end
  love.graphics.printf(text, x, y, Graphics.LOGICAL_W - x, align or "left")
end

function Graphics.drawCenteredText(text, y, size, color)
  color = color or {1, 1, 1}
  love.graphics.setColor(color)
  if Graphics.font then
    love.graphics.setFont(Graphics.font)
  end
  local w = Graphics.font and Graphics.font:getWidth(text) or #text * 6
  love.graphics.print(text, (Graphics.LOGICAL_W - w) / 2, y)
end

function Graphics.drawPanel(x, y, w, h, color)
  color = color or {0.15, 0.18, 0.12, 0.9}
  love.graphics.setColor(color)
  love.graphics.rectangle("fill", x, y, w, h, 4, 4)
  love.graphics.setColor(0.3, 0.35, 0.25)
  love.graphics.rectangle("line", x, y, w, h, 4, 4)
end

function Graphics.drawButton(x, y, w, h, label, hovered)
  local bg = hovered and {0.35, 0.45, 0.28} or {0.25, 0.32, 0.2}
  love.graphics.setColor(bg)
  love.graphics.rectangle("fill", x, y, w, h, 3, 3)
  love.graphics.setColor(0.5, 0.6, 0.4)
  love.graphics.rectangle("line", x, y, w, h, 3, 3)
  love.graphics.setColor(1, 1, 1)
  local tw = Graphics.font and Graphics.font:getWidth(label) or #label * 6
  love.graphics.print(label, x + (w - tw) / 2, y + (h - 8) / 2)
end

function Graphics.isMouseOver(x, y, w, h)
  local mx, my = Graphics.screenToLogical(love.mouse.getPosition())
  return mx >= x and mx <= x + w and my >= y and my <= y + h
end

return Graphics
