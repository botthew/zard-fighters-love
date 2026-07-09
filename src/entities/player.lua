local Player = {}
Player.__index = Player

function Player.new(x, y, saveData, staffData)
  local self = setmetatable({}, Player)
  self.x = x
  self.y = y
  self.w = 16
  self.h = 16
  self.speed = 140
  self.dashSpeed = 320
  self.maxHp = 100
  self.hp = 100
  self.saveData = saveData
  self.staffData = staffData
  self.aimAngle = 0
  self.facingRight = true
  self.dashCooldown = 0
  self.dashDuration = 0
  self.dashDir = {x = 0, y = 0}
  self.attackCooldown = 0
  self.spellCooldowns = {0, 0}
  self.slowed = 0
  self.invincible = 0
  self.animState = "idle"
  self.animTimer = 0
  self.statusEffects = {}
  return self
end

function Player:update(dt, input, world)
  self.dashCooldown = math.max(0, self.dashCooldown - dt)
  self.attackCooldown = math.max(0, self.attackCooldown - dt)
  self.invincible = math.max(0, self.invincible - dt)
  self.slowed = math.max(0, self.slowed - dt)
  for i = 1, 2 do
    self.spellCooldowns[i] = math.max(0, self.spellCooldowns[i] - dt)
  end

  if self.dashDuration > 0 then
    self.dashDuration = self.dashDuration - dt
    local nx = self.x + self.dashDir.x * self.dashSpeed * dt
    local ny = self.y + self.dashDir.y * self.dashSpeed * dt
    if world then
      self.x, self.y = world:move(self, nx, ny)
    else
      self.x, self.y = nx, ny
    end
    self.animState = "dodge"
    return
  end

  local dx, dy = input.getMovement()
  local speedMult = self.slowed > 0 and 0.5 or 1
  if dx ~= 0 or dy ~= 0 then
    local nx = self.x + dx * self.speed * speedMult * dt
    local ny = self.y + dy * self.speed * speedMult * dt
    if world then
      self.x, self.y = world:move(self, nx, ny)
    else
      self.x, self.y = nx, ny
    end
    self.facingRight = dx >= 0
    self.animState = "walk"
  else
    self.animState = "idle"
  end

  self.aimAngle = input.getAimAngle(self.x, self.y)
end

function Player:dash(dx, dy)
  if self.dashCooldown > 0 then return false end
  if dx == 0 and dy == 0 then
    dx = math.cos(self.aimAngle)
    dy = math.sin(self.aimAngle)
  end
  local len = math.sqrt(dx*dx + dy*dy)
  if len > 0 then dx, dy = dx/len, dy/len end
  self.dashDir = {x = dx, y = dy}
  self.dashDuration = 0.2
  self.dashCooldown = 1.0
  self.invincible = 0.2
  return true
end

function Player:takeDamage(amount)
  if self.invincible > 0 then return end
  self.hp = math.max(0, self.hp - amount)
  self.invincible = 0.5
end

function Player:heal(amount)
  self.hp = math.min(self.maxHp, self.hp + amount)
end

function Player:isAlive()
  return self.hp > 0
end

function Player:getHitbox()
  return self.x - self.w/2, self.y - self.h/2, self.w, self.h
end

return Player
