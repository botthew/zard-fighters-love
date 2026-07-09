local SceneManager = {}
SceneManager.__index = SceneManager

function SceneManager.new()
  local self = setmetatable({}, SceneManager)
  self.scenes = {}
  self.current = nil
  self.currentName = nil
  return self
end

function SceneManager:register(name, scene)
  self.scenes[name] = scene
end

function SceneManager:switch(name, ...)
  if self.current and self.current.exit then
    self.current:exit()
  end
  self.currentName = name
  self.current = self.scenes[name]
  if self.current and self.current.enter then
    self.current:enter(...)
  end
end

function SceneManager:update(dt)
  if self.current and self.current.update then
    self.current:update(dt)
  end
end

function SceneManager:draw()
  if self.current and self.current.draw then
    self.current:draw()
  end
end

function SceneManager:keypressed(key)
  if self.current and self.current.keypressed then
    self.current:keypressed(key)
  end
end

function SceneManager:keyreleased(key)
  if self.current and self.current.keyreleased then
    self.current:keyreleased(key)
  end
end

function SceneManager:mousepressed(x, y, button)
  if self.current and self.current.mousepressed then
    self.current:mousepressed(x, y, button)
  end
end

function SceneManager:mousereleased(x, y, button)
  if self.current and self.current.mousereleased then
    self.current:mousereleased(x, y, button)
  end
end

function SceneManager:textinput(text)
  if self.current and self.current.textinput then
    self.current:textinput(text)
  end
end

return SceneManager
