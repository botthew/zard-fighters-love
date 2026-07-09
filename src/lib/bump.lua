-- bump.lua v3.1.0 (MIT) - simplified vendored copy
local bump = {}

local function newWorld(cellSize)
  cellSize = cellSize or 64
  local world = {
    cellSize = cellSize,
    rects = {},
    cells = {},
    _count = 0,
  }

  local function getCellCoords(world, x, y)
    return math.floor(x / world.cellSize), math.floor(y / world.cellSize)
  end

  local function addRectToCell(world, cellX, cellY, item)
    world.cells[cellX] = world.cells[cellX] or {}
    world.cells[cellX][cellY] = world.cells[cellX][cellY] or {}
    world.cells[cellX][cellY][item] = true
  end

  local function removeRectFromCell(world, cellX, cellY, item)
    if world.cells[cellX] and world.cells[cellX][cellY] then
      world.cells[cellX][cellY][item] = nil
    end
  end

  local function getCellsTouchedByRect(world, x, y, w, h)
    local cells = {}
    local c1x, c1y = getCellCoords(world, x, y)
    local c2x, c2y = getCellCoords(world, x + w, y + h)
    for cx = c1x, c2x do
      for cy = c1y, c2y do
        table.insert(cells, {cx, cy})
      end
    end
    return cells
  end

  function world:add(item, x, y, w, h)
    self.rects[item] = {x = x, y = y, w = w, h = h}
    for _, cell in ipairs(getCellsTouchedByRect(self, x, y, w, h)) do
      addRectToCell(self, cell[1], cell[2], item)
    end
    self._count = self._count + 1
    return item
  end

  function world:remove(item)
    local rect = self.rects[item]
    if not rect then return end
    for _, cell in ipairs(getCellsTouchedByRect(self, rect.x, rect.y, rect.w, rect.h)) do
      removeRectFromCell(self, cell[1], cell[2], item)
    end
    self.rects[item] = nil
    self._count = self._count - 1
  end

  function world:update(item, x, y, w, h)
    self:remove(item)
    self:add(item, x, y, w, h)
  end

  function world:getRect(item)
    local rect = self.rects[item]
    if rect then return rect.x, rect.y, rect.w, rect.h end
  end

  function world:move(item, goalX, goalY, filter)
    local rect = self.rects[item]
    if not rect then return goalX, goalY, {} end

    local actualX, actualY = goalX, goalY
    local cols = {}

    local function checkAxis(axis)
      local x, y, w, h = rect.x, rect.y, rect.w, rect.h
      if axis == "x" then x = actualX end
      if axis == "y" then y = actualY end

      for _, cell in ipairs(getCellsTouchedByRect(self, x, y, w, h)) do
        local cellItems = self.cells[cell[1]] and self.cells[cell[1]][cell[2]]
        if cellItems then
          for other, _ in pairs(cellItems) do
            if other ~= item then
              local orect = self.rects[other]
              if orect then
                local pass = true
                if filter then pass = filter(item, other) end
                if pass then
                  local overlap = false
                  if axis == "x" then
                    if actualX < orect.x + orect.w and actualX + w > orect.x and
                       rect.y < orect.y + orect.h and rect.y + h > orect.y then
                      overlap = true
                      if actualX < orect.x then
                        actualX = orect.x - w
                      else
                        actualX = orect.x + orect.w
                      end
                    end
                  else
                    if rect.x < orect.x + orect.w and rect.x + w > orect.x and
                       actualY < orect.y + orect.h and actualY + h > orect.y then
                      overlap = true
                      if actualY < orect.y then
                        actualY = orect.y - h
                      else
                        actualY = orect.y + orect.h
                      end
                    end
                  end
                  if overlap then
                    cols[other] = {item, other, actualX, actualY, actualX, actualY}
                  end
                end
              end
            end
          end
        end
      end
    end

    checkAxis("x")
    checkAxis("y")

    self:update(item, actualX, actualY, rect.w, rect.h)

    local colList = {}
    for _, col in pairs(cols) do
      table.insert(colList, col)
    end
    return actualX, actualY, colList
  end

  function world:queryRect(x, y, w, h, filter)
    local items = {}
    for _, cell in ipairs(getCellsTouchedByRect(self, x, y, w, h)) do
      local cellItems = self.cells[cell[1]] and self.cells[cell[1]][cell[2]]
      if cellItems then
        for other, _ in pairs(cellItems) do
          local orect = self.rects[other]
          if orect then
            if x < orect.x + orect.w and x + w > orect.x and
               y < orect.y + orect.h and y + h > orect.y then
              if not filter or filter(other) then
                items[other] = true
              end
            end
          end
        end
      end
    end
    local result = {}
    for item, _ in pairs(items) do
      table.insert(result, item)
    end
    return result
  end

  return world
end

function bump.newWorld(cellSize)
  return newWorld(cellSize)
end

return bump
