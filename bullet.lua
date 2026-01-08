local Bullet = {}
Bullet.__index = Bullet

function Bullet.new(x, y, angle, speed)
    local self = setmetatable({}, Bullet)
    
    self.x = x
    self.y = y
    self.radius = 3
    self.speed = speed
    self.vx = math.cos(angle) * speed
    self.vy = math.sin(angle) * speed
    self.active = true
    
    return self
end

function Bullet:update(dt)
    self.x = self.x + self.vx * dt
    self.y = self.y + self.vy * dt
end

function Bullet:draw()
    love.graphics.circle("fill", self.x, self.y, self.radius)
end

function Bullet:isOffScreen(width, height)
    return self.x < -10 or self.x > width + 10 or self.y < -10 or self.y > height + 10
end

return Bullet