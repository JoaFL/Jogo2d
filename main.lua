_G.Enums = require("src.data.Enums")
local Player = require("src.game.classes.Player")
local Scene = require("src.core.classes.Scene")
local SceneManager = require("src.game.classes.SceneManager")
local AnimatedSprite = require("src.rendering.components.AnimatedSprite")
local Frame          = require("src.rendering.classes.Frame")
local Animation      = require("src.rendering.classes.Animation")

local ENEMY_SIZE = 32

local player, scene
local enemies, score, lives, spawnTimer, gameOver
local enemySprite, enemyAnim ---@cast enemySprite love.Image
---@cast enemyAnim Animation
local width, height = 800, 600
local grass, trees

local function startGame()
	player = Player.new(width / 2, height / 2)
	scene = Scene.new()

	enemies = {}
	score = 0
	lives = 3
	spawnTimer = 0
	gameOver = false
	grass = love.graphics.newImage("assets/Background/Grass.png")
	trees = love.graphics.newImage("assets/Background/Trees.png")

	scene:addObject(player)
	SceneManager:setCurrent(scene)
end

function love.load()
	love.math.setRandomSeed(os.time())
	width, height = love.graphics.getDimensions()
	enemySprite = love.graphics.newImage("assets/Enemies/Bear_16x16.png")

	local frames = {}
	for i = 0, 3 do
		local quad = love.graphics.newQuad(64 + i * 16, 32, 16, 16, enemySprite:getWidth(), enemySprite:getHeight())
		frames[#frames + 1] = Frame.new(enemySprite, quad)
	end
	enemyAnim = Animation.new(frames, 0.12, true)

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

		local anim = AnimatedSprite.new({walk = enemyAnim})
		anim:play("walk")
		enemies[#enemies + 1] = { x = x, y = y, anim = anim, facingLeft = false, color = {[1] = love.math.random(0, 1), [2] = love.math.random(0, 1), [3] = love.math.random(0, 1)}}
		spawnTimer = math.max(0.35, 1 - score * 0.01)
	end

	for i = #enemies, 1, -1 do
		local enemy = enemies[i] ---@cast enemy {x: number, y: number, anim: AnimatedSprite, facingLeft: boolean}
		local dx = position.x + 16 - enemy.x
		local dy = position.y + 16 - enemy.y
		local distance = math.sqrt(dx * dx + dy * dy)
		enemy.anim:update(dt)

		if distance > 0 then
			if dx ~= 0 then
				enemy.facingLeft = dx < 0
			end

			enemy.x = enemy.x + dx / distance * 55 * dt
			enemy.y = enemy.y + dy / distance * 55 * dt
		end

		local hit = false
		for j = #scene.gameObjects, 1, -1 do
			local shot = scene.gameObjects[j]
			local shotPosition = shot.transform.position

			if shot:isA(Enums.Classes.Projectile)
				and shotPosition.x < enemy.x + ENEMY_SIZE
				and shotPosition.x + shot.width > enemy.x
				and shotPosition.y < enemy.y + ENEMY_SIZE
				and shotPosition.y + shot.height > enemy.y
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
	love.graphics.draw(grass, 0, 0)
	SceneManager:draw()

	for _, enemy in ipairs(enemies) do
		---@cast enemy {x: number, y: number, anim: AnimatedSprite, facingLeft: boolean, color: {number}}
		local flipOffset = enemy.facingLeft and 32 or 0
		local scaleX = enemy.facingLeft and -2 or 2
		
		love.graphics.setColor(enemy.color[1], enemy.color[2], enemy.color[3])
		enemy.anim:draw(enemy.x + flipOffset, enemy.y, 0, scaleX, 2)
		--love.graphics.circle("fill", enemy.x, enemy.y, 10)
	end

	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(trees, -10, 0, 0, 0.9, 1.3)
	love.graphics.print(string.format("Pontos: %d   Vidas: %d", score, lives), 12, 12)
	love.graphics.print("Mover: WASD/Setas, Tiro: E", 12, height - 24)

	if gameOver then
		local message = string.format("Fim de jogo \nPontuação %d \nAperte R para recomeçar", score)
		love.graphics.printf(message, 0, height / 2 - 30, width, "center")
	end
end
