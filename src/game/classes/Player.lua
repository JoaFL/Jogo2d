local GameObject = require("src.core.classes.GameObject")
local PlayerController = require("src.game.components.PlayerController")
local PlayerRenderer = require("src.game.components.PlayerRenderer")
local Vector2 = require("src.math.Vector2")
local AnimatedSprite = require("src.rendering.components.AnimatedSprite")
local Animation = require("src.rendering.classes.Animation")
local Frame = require("src.rendering.classes.Frame")

local WALK_SPRITE = love.graphics.newImage("assets/Player/Walk/walk.png")
local IDLE = love.graphics.newImage("assets/Player/Idle/Idle.png")

local walkLeftFrames, walkRightFrames, walkUpFrames, walkDownFrames, idleFrames = {}, {}, {}, {}, {}
for i = 0, 7 do
	walkLeftFrames[#walkLeftFrames + 1] = Frame.new(
		WALK_SPRITE,
		love.graphics.newQuad(i * 48, 64, 48, 64, WALK_SPRITE:getWidth(), WALK_SPRITE:getHeight())
	)
	walkRightFrames[#walkRightFrames + 1] = Frame.new(
		WALK_SPRITE,
		love.graphics.newQuad(i * 48, 320, 48, 64, WALK_SPRITE:getWidth(), WALK_SPRITE:getHeight())
	)
	walkUpFrames[#walkUpFrames + 1] = Frame.new(
		WALK_SPRITE,
		love.graphics.newQuad(i * 48, 192, 48, 64, WALK_SPRITE:getWidth(), WALK_SPRITE:getHeight())
	)
	walkDownFrames[#walkDownFrames + 1] = Frame.new(
		WALK_SPRITE,
		love.graphics.newQuad(i * 48, 0, 48, 64, WALK_SPRITE:getWidth(), WALK_SPRITE:getHeight())
	)
	idleFrames[#idleFrames + 1] = Frame.new(
		IDLE,
		love.graphics.newQuad(i * 48, 0, 48, 64, IDLE:getWidth(), IDLE:getHeight())
	)
end

local animations = {
	walkLeft = Animation.new(walkLeftFrames, 0.1, true),
	walkRight = Animation.new(walkRightFrames, 0.1, true),
	walkUp = Animation.new(walkUpFrames, 0.1, true),
	walkDown = Animation.new(walkDownFrames, 0.1, true),
	idleFront = Animation.new(idleFrames, 0.16, true),
}

---@class Player : GameObject
---@field controller PlayerController
---@field renderer PlayerRenderer
---@field animatedSprite AnimatedSprite
local Player = GameObject:extends()
Player._className = Enums.Classes.Player

---@param x number?
---@param y number?
---@param speed number?
---@return Player
function Player.new(x, y, speed)
	local self = GameObject.new(Player)
	---@cast self Player

	self.transform.position = Vector2.new(x or 0, y or 0)
	self.transform.scale = Vector2.new(1.5, 1.5)
	self.animatedSprite = self:addComponent(AnimatedSprite.new(animations))
	self.controller = self:addComponent(PlayerController.new(speed))
	self.renderer = self:addComponent(PlayerRenderer.new())
	self.currentAnimation = nil

	self.animatedSprite:init()

	return self
end

---@param dt number
function Player:update(dt)
	if not self.active then
		return
	end

	local moveX, moveY = 0, 0
	if self.controller.active then
		self.controller:update(dt)
		moveX = (love.keyboard.isDown("right", "d") and 1 or 0)
			- (love.keyboard.isDown("left", "a") and 1 or 0)
		moveY = (love.keyboard.isDown("down", "s") and 1 or 0)
			- (love.keyboard.isDown("up", "w") and 1 or 0)
	end

	local animationName = "idleFront"
	if moveX < 0 then
		animationName = "walkLeft"
	elseif moveX > 0 then
		animationName = "walkRight"
	elseif moveY < 0 then
		animationName = "walkUp"
	elseif moveY > 0 then
		animationName = "walkDown"
	end

	if animationName ~= self.currentAnimation then
		self.animatedSprite:play(animationName)
		self.currentAnimation = animationName
	end

	self.animatedSprite:update(dt)
end

function Player:draw()
	if self.visible and self.renderer.active then
		local position = self.transform.position
		local spriteWidth = 48 * self.transform.scale.x
		local spriteHeight = 64 * self.transform.scale.y
		local x = position.x + (self.renderer.width - spriteWidth) / 2
		local y = position.y + (self.renderer.height - spriteHeight) / 2
		self.animatedSprite:draw(x, y)
	end
end

return Player
