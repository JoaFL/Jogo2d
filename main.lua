_G.Enums = require("src.data.Enums")
local Player = require("src.game.classes.Player")
local Scene = require("src.core.classes.Scene")
local SceneManager = require("src.game.classes.SceneManager")

local player, scene
local enemies, score, lives, spawnTimer, gameOver
local width, height = 800, 600

local function startGame()
	player = Player.new(width / 2, height / 2)
	scene = Scene.new()

	enemies = {}
	score = 0
	lives = 3
	spawnTimer = 0
	gameOver = false

	scene:addObject(player)
	SceneManager:setCurrent(scene)
end

function love.load()
	love.math.setRandomSeed(os.time())
	width, height = love.graphics.getDimensions()
	startGame()
end

function love.update(dt)
	if gameOver then
		return
	end

	SceneManager:update(dt)

	local position = player.transform.position
	position.x = math.max(0, math.min(width - 32, position.x))
	position.y = math.max(0, math.min(height - 32, position.y))

	spawnTimer = spawnTimer - dt
	if spawnTimer <= 0 then
		local edge = love.math.random(4)
		local x, y

		if edge == 1 then
			x, y = 0, love.math.random(height)
		elseif edge == 2 then
			x, y = width, love.math.random(height)
		elseif edge == 3 then
			x, y = love.math.random(width), 0
		else
			x, y = love.math.random(width), height
		end

		enemies[#enemies + 1] = { x = x, y = y }
		spawnTimer = math.max(0.35, 1 - score * 0.01)
	end

	for i = #enemies, 1, -1 do
		local enemy = enemies[i]
		local dx = position.x + 16 - enemy.x
		local dy = position.y + 16 - enemy.y
		local distance = math.sqrt(dx * dx + dy * dy)

		if distance > 0 then
			enemy.x = enemy.x + dx / distance * 55 * dt
			enemy.y = enemy.y + dy / distance * 55 * dt
		end

		local hit = false
		for j = #scene.gameObjects, 1, -1 do
			local shot = scene.gameObjects[j]
			local shotPosition = shot.transform.position

			if shot:isA(Enums.Classes.Projectile)
				and math.abs(shotPosition.x + 4 - enemy.x) < 14
				and math.abs(shotPosition.y + 4 - enemy.y) < 14
			then
				scene:removeObject(shot.uniqueId)
				score = score + 1
				hit = true
				break
			end
		end

		if hit then
			table.remove(enemies, i)
		elseif distance < 25 then
			table.remove(enemies, i)
			lives = math.max(0, lives - 1)
			gameOver = lives == 0

			if gameOver then
				break
			end
		end
	end
end

function love.keypressed(key)
	if gameOver and key == "r" then
		startGame()
	end
end

function love.draw()
	SceneManager:draw()
	love.graphics.setColor(1, 0.25, 0.3)

	for _, enemy in ipairs(enemies) do
		love.graphics.circle("fill", enemy.x, enemy.y, 10)
	end

	love.graphics.setColor(1, 1, 1)
	love.graphics.print(string.format("Score: %d   Lives: %d", score, lives), 12, 12)
	love.graphics.print("Mover: WASD/Setas, Tiro: E", 12, height - 24)

	if gameOver then
		local message = string.format("Fim de jogo \nPontuação %d \nAperte R para recomeçar", score)
		love.graphics.printf(message, 0, height / 2 - 30, width, "center")
	end
end
