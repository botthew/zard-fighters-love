-- anim8 v2.3.1 (MIT) - simplified vendored copy
local anim8 = {}

local function _refresh(self)
  self.frames = {}
  for _, frame in ipairs(self._frames) do
    if type(frame) == "number" then
      table.insert(self.frames, self._framesGrid[frame])
    else
      table.insert(self.frames, frame)
    end
  end
end

local function _newFrame(self, x, y, width, height)
  return love.graphics.newQuad(x, y, width, height, self._imageWidth, self._imageHeight)
end

function anim8.newGrid(frameWidth, frameHeight, imageWidth, imageHeight, left, top, border)
  left = left or 0
  top = top or 0
  border = border or 0
  local grid = {}
  grid._imageWidth = imageWidth
  grid._imageHeight = imageHeight
  grid.frameWidth = frameWidth
  grid.frameHeight = frameHeight

  function grid:getFrames(...)
    local result = {}
    local args = {...}
    if type(args[1]) == "number" then
      for _, index in ipairs(args) do
        local col = (index - 1) % self._cols + 1
        local row = math.floor((index - 1) / self._cols) + 1
        local x = left + (col - 1) * (frameWidth + border)
        local y = top + (row - 1) * (frameHeight + border)
        table.insert(result, _newFrame(self, x, y, frameWidth, frameHeight))
      end
    else
      for _, rowDef in ipairs(args) do
        for col = 1, #rowDef do
          local char = rowDef:sub(col, col)
          if char ~= " " then
            local x = left + (col - 1) * (frameWidth + border)
            local y = top + (#result > 0 and 0 or 0)
          end
        end
      end
    end
    return result
  end

  grid._cols = math.floor((imageWidth - left + border) / (frameWidth + border))
  grid._rows = math.floor((imageHeight - top + border) / (frameHeight + border))

  function grid(index, row)
    if row then
      local x = left + (index - 1) * (frameWidth + border)
      local y = top + (row - 1) * (frameHeight + border)
      return _newFrame(grid, x, y, frameWidth, frameHeight)
    end
    local col = (index - 1) % grid._cols + 1
    local r = math.floor((index - 1) / grid._cols) + 1
    local x = left + (col - 1) * (frameWidth + border)
    local y = top + (r - 1) * (frameHeight + border)
    return _newFrame(grid, x, y, frameWidth, frameHeight)
  end

  return grid
end

function anim8.newAnimation(frames, duration, onLoop)
  local animation = {
    frames = frames,
    _frames = frames,
    durations = {},
    duration = 0,
    position = 1,
    status = "playing",
    flippedH = false,
    flippedV = false,
    onLoop = onLoop,
  }

  if type(duration) == "number" then
    for i = 1, #frames do
      animation.durations[i] = duration
    end
    animation.duration = duration * #frames
  else
    animation.durations = duration
    for i = 1, #frames do
      animation.duration = animation.duration + (duration[i] or duration[1] or 0.1)
    end
  end

  function animation:clone()
    return anim8.newAnimation(self.frames, self.durations, self.onLoop)
  end

  function animation:update(dt)
    if self.status ~= "playing" then return end
    local frameDuration = self.durations[self.position] or 0.1
    self.timer = (self.timer or 0) + dt
    while self.timer >= frameDuration do
      self.timer = self.timer - frameDuration
      self.position = self.position + 1
      if self.position > #self.frames then
        if self.onLoop then self.onLoop() end
        if self.status == "playing" then
          self.position = 1
        else
          self.position = #self.frames
          break
        end
      end
    end
  end

  function animation:draw(image, x, y, r, sx, sy, ox, oy, kx, ky)
    local frame = self.frames[self.position]
    if not frame then return end
    sx = sx or 1
    sy = sy or 1
    if self.flippedH then sx = -math.abs(sx) end
    if self.flippedV then sy = -math.abs(sy) end
    love.graphics.draw(image, frame, x, y, r, sx, sy, ox, oy, kx, ky)
  end

  function animation:gotoFrame(frame)
    self.position = frame
    self.timer = 0
  end

  function animation:pause()
    self.status = "paused"
  end

  function animation:resume()
    self.status = "playing"
  end

  function animation:reset()
    self.position = 1
    self.timer = 0
    self.status = "playing"
  end

  return animation
end

function anim8.createAnimation(grid, frameTags, image)
  local frames = {}
  local durations = {}
  for _, tag in ipairs(frameTags) do
    for i = tag.from, tag.to do
      table.insert(frames, grid(i))
      table.insert(durations, (tag.duration or 100) / 1000)
    end
  end
  return anim8.newAnimation(frames, durations)
end

return anim8
