local Player = require("player")
local Enemy = require("enemy")
local Utils = require("utils")

local Game = {}
Game.__index = Game

function Game.new(width, height)
    local self = setmetatable({}, Game)
    
    self.width = width
    self.height = height

    self.player = Player.new(width/2, height/2)
    self.enemies = {}
    
    self.score = 0
    self.lives = 3
    self.level = 1
    self.gameOver = false
    
    self.enemySpawnTimer = 0
    self.enemySpawnDelay = 1.0
    self.maxEnemies = 10
    
    self.keys = {
        up = false,
        left = false,
        right = false,
        space = false
    }
    
    return self
end

function Game:update(dt)
    if self.gameOver then return end
    self.player:update(dt, self.width, self.height)

    if self.keys.left then self.player:rotateLeft(dt) end
    if self.keys.right then self.player:rotateRight(dt) end
    if self.keys.up then self.player:accelerate(dt) end
    if self.keys.space then self.player:shoot() end
    
    self.enemySpawnTimer = self.enemySpawnTimer - dt
    if self.enemySpawnTimer <= 0 and #self.enemies < self.maxEnemies then
        self:spawnEnemy()
        self.enemySpawnTimer = self.enemySpawnDelay
    end
    
    for i = #self.enemies, 1, -1 do
        local enemy = self.enemies[i]
        enemy:update(dt, self.player.x, self.player.y, self.width, self.height)
        
        for j = #self.player.bullets, 1, -1 do
            local bullet = self.player.bullets[j]
            if enemy:checkCollisionWithBullet(bullet) then
                table.remove(self.player.bullets, j)
                table.remove(self.enemies, i)
                self.score = self.score + 100
                self:checkLevelUp()
                break
            end
        end
        
        -- Check player collision (if enemy still exists)
        if self.enemies[i] and enemy:checkCollisionWithPlayer(self.player) then
            self:playerHit(enemy, i)
        end
    end
end

function Game:draw()
    love.graphics.setColor(Utils.colors.background)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)
    
    for _, enemy in ipairs(self.enemies) do
        enemy:draw()
    end
    
    self.player:draw()

    self:drawUI()
    
    if self.gameOver then
        self:drawGameOver()
    end
end

function Game:drawUI()
    love.graphics.setColor(Utils.colors.text)
    love.graphics.print("Score: " .. self.score, 10, 10)
    love.graphics.print("Lives: " .. self.lives, 10, 30)
    love.graphics.print("Level: " .. self.level, 10, 50)
    love.graphics.print("Enemies: " .. #self.enemies .. "/" .. self.maxEnemies, 10, 70)
    love.graphics.print("Controls: Arrow keys to move/rotate, SPACE to shoot", 10, self.height - 30)
end

function Game:drawGameOver()
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)
    
    love.graphics.setColor(1, 0.3, 0.3)
    love.graphics.setFont(love.graphics.newFont(30))
    love.graphics.print("GAME OVER", self.width/2 - 100, self.height/2 - 50)
    
    love.graphics.setColor(Utils.colors.text)
    love.graphics.setFont(love.graphics.newFont(20))
    love.graphics.print("Final Score: " .. self.score, self.width/2 - 80, self.height/2)
    love.graphics.print("Press R to restart", self.width/2 - 80, self.height/2 + 40)
end

function Game:spawnEnemy()
    local side = math.random(1, 4)
    local x, y
    
    if side == 1 then
        x = math.random(0, self.width)
        y = -20
    elseif side == 2 then
        x = self.width + 20
        y = math.random(0, self.height)
    elseif side == 3 then
        x = math.random(0, self.width)
        y = self.height + 20
    else
        x = -20
        y = math.random(0, self.height)
    end
    
    local enemy = Enemy.new(x, y, self.level)
    table.insert(self.enemies, enemy)
end

function Game:playerHit(enemy, enemyIndex)
    self.lives = self.lives - 1
    self.player:takeDamage()
    table.remove(self.enemies, enemyIndex)
    
    if self.lives <= 0 then
        self.player.alive = false
        self.gameOver = true
    end
end

function Game:checkLevelUp()
    local newLevel = math.floor(self.score / 500) + 1
    if newLevel > self.level then
        self.level = newLevel
        self.enemySpawnDelay = math.max(0.3, self.enemySpawnDelay - 0.1)
        self.maxEnemies = math.min(20, self.maxEnemies + 2)
    end
end

function Game:reset()
    self.player:reset(self.width/2, self.height/2)
    self.enemies = {}
    self.score = 0
    self.lives = 3
    self.level = 1
    self.gameOver = false
    self.enemySpawnDelay = 1.0
    self.maxEnemies = 10
    self.enemySpawnTimer = 0
end

function Game:keypressed(key)
    if key == "up" then self.keys.up = true end
    if key == "left" then self.keys.left = true end
    if key == "right" then self.keys.right = true end
    if key == "space" then self.keys.space = true end
    
    if self.gameOver and key == "r" then
        self:reset()
    end
end

function Game:keyreleased(key)
    if key == "up" then self.keys.up = false end
    if key == "left" then self.keys.left = false end
    if key == "right" then self.keys.right = false end
    if key == "space" then self.keys.space = false end
end

return Game