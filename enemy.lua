local Utils = require("utils")

local Enemy = {}
Enemy.__index = Enemy

function Enemy.new(x, y, level)
    local self = setmetatable({}, Enemy)
    
    self.x = x
    self.y = y
    self.size = math.random(20, 35)
    self.vx = 0
    self.vy = 0
    self.speed = 80 + (level - 1) * 10
    self.rotation = 0
    self.rotationSpeed = (math.random() - 0.5) * 3
    self.active = true
    
    return self
end

function Enemy:update(dt, targetX, targetY, width, height)
    local dx = targetX - self.x
    local dy = targetY - self.y
    local dist = math.sqrt(dx*dx + dy*dy)
    
    if dist > 0 then
        self.vx = self.vx + (dx/dist) * self.speed * dt * 0.5
        self.vy = self.vy + (dy/dist) * self.speed * dt * 0.5
    end
    
    local speed = math.sqrt(self.vx*self.vx + self.vy*self.vy)
    if speed > self.speed then
        self.vx = (self.vx / speed) * self.speed
        self.vy = (self.vy / speed) * self.speed
    end
    
    self.x = self.x + self.vx * dt
    self.y = self.y + self.vy * dt
    Utils.screenWrap(self, width, height)
    self.rotation = self.rotation + self.rotationSpeed * dt
end

function Enemy:draw()
    love.graphics.setColor(Utils.colors.enemy)
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.rotate(self.rotation)
    love.graphics.rectangle("fill", -self.size/2, -self.size/2, self.size, self.size)
    love.graphics.setColor(Utils.colors.enemyOutline)
    love.graphics.rectangle("line", -self.size/2, -self.size/2, self.size, self.size)
    love.graphics.pop()
end

function Enemy:checkCollisionWithBullet(bullet)
    return Utils.checkCollision(self, bullet)
end

function Enemy:checkCollisionWithPlayer(player)
    if player.invulnerable > 0 then
        return false
    end
    return Utils.checkCollision(self, player)
end

return Enemy