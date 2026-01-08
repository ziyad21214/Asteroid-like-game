local Game = require("game")

function love.load()
    love.window.setTitle("Unnamed Asteroids-like Game")
    width, height = love.graphics.getWidth(), love.graphics.getHeight()
    game = Game.new(width, height)
end

function love.update(dt)
    game:update(dt)
end

function love.draw()
    game:draw()
end

function love.keypressed(key)
    game:keypressed(key)
end

function love.keyreleased(key)
    game:keyreleased(key)
end

function love.resize(w, h)
    if game then
        game.width = w
        game.height = h
    end
end