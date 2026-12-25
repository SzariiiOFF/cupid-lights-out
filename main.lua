-- Window Size --
local WIDTH, HEIGHT = 800, 600
-- Window Size --

local cupid = require("cupid")

local images = {}
local animations = {}

-- Player Variables --
local player = { x = 384, y = 284, w = 32, h = 32, speed = 200 }
local level = 0
local gameOver = false
local flipSprite = false
-- Player Variables --

-- Lights Variables --
local lightsOut = false
local secondsToWait = 5
local seconds = 5
local lightsOutSeconds = 0.5
-- Lights Variables --

local paused = false

-- Enemy Variables --
local enemyNewPos = {}
local enemiesNumber = 0
local enemiesToSpawn = 2
local positionSet = false -- This make it so enemies only change possition after the lights went back on from being off
local fireEnemyNewPos = {}
-- Enemy Variables --

-- Decorations --
local grassPositions = {}
-- Decorations --

-- Player Flame --
local flames = {}
local flameLifeTime = 2.5
local spawnFrequency = 0.15
local spawnTime = 0
local flameSize = 0
-- Player Flame --

-- Audio --
local musicSource -- Music Audio Source
local lightAudioSource -- Light SFX Audio Source

local stopMusic = false
local stopSFX = false
-- Audio --

-- Outer Walls Variable --
local walls =
{
  {x = 0, y = 0, w = WIDTH, h = 40},
  {x = 0, y = HEIGHT - 40, w = WIDTH, h = 40},
  {x = 0, y = 0, w = 40, h = HEIGHT},
  {x = WIDTH - 40, y = 0, w = 40, h = HEIGHT},
}
-- Outer Walls Variable --

-- Start Function -- It runs once when the game is played
function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest") -- Sets filter to "nearest" for better pixel scaling so the immage does not look blurry
  images.player = love.graphics.newImage("sprites/player.png")
  images.grass = love.graphics.newImage("sprites/grass.png")
  animations.fire = newAnimation(love.graphics.newImage("sprites/FireSprite.png"), 32, 32, 0.5)

  -- Audio --
  musicSource = love.audio.newSource("music/song.wav", "static")
  musicSource:setLooping(true)
  musicSource:setVolume(0.5)
  lightAudioSource = love.audio.newSource("sfx/lightFlicking.wav", "stream")
  -- Audio --

  GameStart()
end
-- Start Function --

function GameStart()
  math.randomseed(os.time()) -- Sets a new seed when game is played based on system time

  for i = 1, 75 do
    randomX = math.random(40, WIDTH - 80)
    randomY = math.random(40, HEIGHT - 80)
    grassPositions[i] = {x = randomX, y = randomY, w = 32, h = 32}
  end
end

-- Animation Functions --
function newAnimation(image, width, height, duration)
    local animation = {}
    animation.spriteSheet = image;
    animation.quads = {};

    for y = 0, image:getHeight() - height, height do
        for x = 0, image:getWidth() - width, width do
            table.insert(animation.quads, love.graphics.newQuad(x, y, width, height, image:getDimensions()))
        end
    end

    animation.duration = duration or 1
    animation.currentTime = 0

    return animation
end
-- Animation Functions --

-- Player Wall Collision Detection --
local function hitsWall(box)
  for _, wall in ipairs(walls) do
    if box.x < wall.x + wall.w and wall.x < box.x + box.w and box.y < wall.y + wall.h and wall.y < box.y + box.h then
      return true
    end
  end
  return false
end
-- Player Wall Collision Detection --

-- Player Hit Detection --
local function checkForHit(player)
  for i = 0, enemiesNumber - 1 do
    enemyX = enemyNewPos[i][1]
    enemyY = enemyNewPos[i][2]

    for x = 0, 32 do
      for y = 0, 32 do
        if player.x + x > enemyX and player.x < enemyX + 32 then
          if player.y + y > enemyY and player.y < enemyY + 32 then
            return true
          end
        end
      end
    end
  end
  return false
end

local function CheckForHitFire(plyer)
  for _, flame in pairs(fireEnemyNewPos) do
    posX = flame.x
    posY = flame.y

    if flame.size < 0.35 then return false end

    for x = 0, 32 do
      for y = 0, 32 do
        if player.x + x > posX and player.x < posX + 32 then
          if player.y + y > posY and player.y < posY + 32 then
            return true
          end
        end
      end
    end
  end
  return false
end
-- Player Hit Detection --

-- Game Difficulty Change --
local function Difficulty()
  if level < 3 then
    lightsOutSeconds = 0.5
    secondsToWait = 5
    enemiesToSpawn = 2
    player.speed = 200
  elseif level >= 3 and level <= 5 then
    --lightsOutSeconds = 0.5
    secondsToWait = 4
    enemiesToSpawn = 3
    --player.speed = 200
  elseif level >= 5 and level <= 8 then
    --lightsOutSeconds = 0.5
    secondsToWait = 3
    enemiesToSpawn = 4
    --player.speed = 200
  elseif level >= 8 and level <= 11 then
    --lightsOutSeconds = 0.5
    secondsToWait = 2
    enemiesToSpawn = 5
    --player.speed = 200
  elseif level >= 11 and level <= 17 then
    lightsOutSeconds = 0.45
    --secondsToWait = 2
    enemiesToSpawn = 7
    player.speed = 250
  elseif level >= 17 and level <= 25 then
    --lightsOutSeconds = 0.45
    secondsToWait = 1.5
    enemiesToSpawn = 9
    --player.speed = 250
  elseif level >= 25 and level <= 35 then
    lightsOutSeconds = 0.4
    secondsToWait = 1
    enemiesToSpawn = 12
    player.speed = 300
  elseif level >= 35 and level <= 50 then
    --lightsOutSeconds = 0.4
    secondsToWait = 0.75
    enemiesToSpawn = 18
    --player.speed = 300
  else
    lightsOutSeconds = 0.35
    secondsToWait = 0.5
    enemiesToSpawn = 25
    player.speed = 325
  end
end
-- Game Difficulty Change --


--- Key Detection ---
-- Movement --
local function MovementKeyDetection(dt)
  local dx, dy = 0, 0
  -- Left --
  if love.keyboard.isDown("a") then
    dx = -player.speed * dt
    flipSprite = false
  end
  -- Left --
  -- Right --
  if love.keyboard.isDown("d") then
    dx = player.speed * dt
    flipSprite = true
  end
  -- Right --
  -- Up --
  if love.keyboard.isDown("w") then
    dy = -player.speed * dt
  end
  -- Up --
  -- Down --
  if love.keyboard.isDown("s") then
    dy = player.speed * dt
  end
  -- Down --

  return dx, dy
end
-- Movement --

--- Key Detection ---
local mKeyDebound = false
local kKeyDebound = false
local pauseKeyDebounce = false

local function KeyDetection()
  -- Game pausing --
  if love.keyboard.isDown("escape") or love.keyboard.isDown("q") then
    if not pauseKeyDebounce then
      paused = not paused
    end
    pauseKeyDebounce = true
  else
    pauseKeyDebounce = false
  end
  -- Game pausing --

  -- Music Muting --
  if love.keyboard.isDown("m") and mKeyDebound == false then
    mKeyDebound = true
    stopMusic = not stopMusic
  elseif not love.keyboard.isDown("m") then
    mKeyDebound = false
  end
  -- Music Muting --

  -- SFX Muting --
  if love.keyboard.isDown("k") and kKeyDebound == false then
    kKeyDebound = true
    stopSFX = not stopSFX
  elseif not love.keyboard.isDown("k") then
    kKeyDebound = false
  end
  -- SFX Muting --
end
--- Key Detection ---

-- Enemies --
local function HandleEnemies()
  if not positionSet then
    for i = 0, enemiesToSpawn - 1 do
      randomX = math.random(40, WIDTH - 80)
      randomY = math.random(40, HEIGHT - 80)
      enemyNewPos[i] = {randomX, randomY}
      positionSet = true
      enemiesNumber = i + 1
    end
  end
end
-- Enemies --

-- Player Flame --
local maxFlames = 50
local function SpawnFlame()
  for flame = 1, maxFlames do
    if flames[flame] == nil then
      flames[flame] = {x = player.x - player.w / 4, y = player.y - player.h / 2, lifeTime = flameLifeTime, w = 32, h = 32, size = 0, orgX = player.x + player.w / 4, orgY = player.y + player.h / 2}
      break
    end
  end
end
-- Player Flame --

-- Map Function --
function map(value, inMin, inMax, outMin, outMax)
  return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end
-- Map Function --

-- Update Function --
function love.update(dt)
  -- Keyboard Key Detection --
  KeyDetection()
  -- Keyboard Key Detection --

  if paused then
    return
  end

  -- Game Over --
  if gameOver then
    if musicSource:isPlaying() then
      love.audio.stop(musicSource)
    end

    return
  end
  -- Game Over --

  -- Game Music --
  if not musicSource:isPlaying() and not gameOver and not stopMusic then
    love.audio.play(musicSource)
  elseif stopMusic then
    musicSource:setVolume(0)
  elseif stopMusic == false then
    musicSource:setVolume(0.5)
  end
  -- Game Music --

  -- SFX --
  if stopSFX then
    lightAudioSource:setVolume(0)
  else
    lightAudioSource:setVolume(0.5)
  end
  -- SFX --

  seconds = seconds - dt

  if seconds <= 0 then
    if not lightsOut then
      seconds = lightsOutSeconds
      level = level + 1
    else
      seconds = secondsToWait
      positionSet = false
    end
    lightsOut = not lightsOut

    love.audio.play(lightAudioSource)
  end

  -- Game Difficulty Change --
  Difficulty()
  -- Game Difficulty Change --

  -- Player Movement --
  local dx, dy = MovementKeyDetection(dt)

  player.x = player.x + dx
  if hitsWall(player) then
    player.x = player.x - dx
  end

  player.y = player.y + dy
  if hitsWall(player) then
    player.y = player.y - dy
  end
  -- Player Movement --

  -- Player Flame --
  if spawnTime <= 0 then
    spawnTime = spawnFrequency
    SpawnFlame()
  else
    spawnTime = spawnTime - dt
  end

  for flame = 1, maxFlames do
    if flames[flame] ~= nil then
      if flames[flame].lifeTime <= 0 then
        flames[flame].lifeTime = flames[flame].lifeTime - dt * 2
        flames[flame].size = map(flames[flame].lifeTime, 0, -flameLifeTime, 1.5, 0)
        flames[flame].x = flames[flame].orgX - map(flames[flame].size, 0, 1.5, 0, 25)
        flames[flame].y = flames[flame].orgY - map(flames[flame].size, 0, 1.5, 0, 25)
        fireEnemyNewPos[flame] = {x = flames[flame].x, y = flames[flame].y, size = flames[flame].size}
        if flames[flame].lifeTime <= -flameLifeTime then
          flames[flame] = nil
        end
      else
        flames[flame].lifeTime = flames[flame].lifeTime - dt
        flames[flame].size = map(flames[flame].lifeTime, flameLifeTime, 0, 0, 1.5)
        flames[flame].x = flames[flame].orgX - map(flames[flame].size, 0, 1.5, 0, 25)
        flames[flame].y = flames[flame].orgY - map(flames[flame].size, 0, 1.5, 0, 25)
      end
    end
  end

  animations.fire.currentTime = animations.fire.currentTime + dt
  if animations.fire.currentTime >= animations.fire.duration then
      animations.fire.currentTime = animations.fire.currentTime - animations.fire.duration
  end
  -- Player Flame --

  -- Enemies --
  HandleEnemies()
  -- Enemies --

  flameSize = map(seconds, 0, secondsToWait, 1.75, 0.5)

  -- Player Hit Detection --
  if lightsOut then
    if checkForHit(player) then
      gameOver = true
    end
  end

  if CheckForHitFire(player) then
    gameOver = true
  end
  -- Player Hit Detection --

  if gameOver then
    if cupid.load("highscore", 0) < level then
      cupid.save("highscore", level)
    end
  end
end
-- Update Function --

--- Drawing ---
-- Sprite Drawing Function --
local function drawPlayerSprite(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  if flipSprite then
    love.graphics.draw(image, box.x + 32, box.y, 0, -scaleX, scaleY)
  else
    love.graphics.draw(image, box.x, box.y, 0, scaleX, scaleY)
  end
end

local function drawSprite(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  love.graphics.draw(image, box.x, box.y, 0, scaleX, scaleY)
end
-- Sprite Drawing Function --

-- Main Draw Function --
function love.draw()
  -- Clears Screen and sets Background --
  love.graphics.clear(0.25, 0.45, 0.25)
  -- Clears Screen and sets Background --

  -- Game Over Screen --
  if gameOver then
    love.graphics.clear(0, 0, 0)
    love.graphics.setColor(0.65, 0, 0)
    love.graphics.print("Game Over", 225, 25, 0, 5, 5)
    love.graphics.setColor(0.1, 0.4, 0.25)
    love.graphics.rectangle("fill", 225, 350, 350, 75)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Play again", 310, 360, 0, 3, 3)
    love.graphics.print("Levels: ", 310, 250, 0, 3, 3)
    love.graphics.print(level - 1, 450, 250, 0, 3, 3)
    love.graphics.print("Highscore: ", 250, 175, 0, 3, 3)
    love.graphics.print(cupid.load("highscore", 0), 450, 175, 0, 3, 3)
    return
  end
  -- Game Over Screen --

  -- Decorations --
  love.graphics.setColor(1, 1, 1)
  for _, grass in pairs(grassPositions) do
    drawSprite(images.grass, grass)
  end
  -- Decorations --

  -- Player Flame --
  love.graphics.setColor(1, 1, 1)
  for flame = 1, maxFlames do
    if flames[flame] ~= nil then
      if flames[flame].lifeTime > -flameLifeTime then
        --love.graphics.circle("fill", flames[flame].x, flames[flame].y, 25)
        local spriteNum = math.floor(animations.fire.currentTime / animations.fire.duration * #animations.fire.quads) + 1

        if animations.fire.quads[spriteNum] == nil then
          spriteNum = 1
        end

        love.graphics.draw(animations.fire.spriteSheet, animations.fire.quads[spriteNum], flames[flame].x, flames[flame].y, 0, flames[flame].size)
      end
    end
  end

  --for _, flame in pairs(fireEnemyNewPos) do
    --local size = map(flame.size, 1.5, 0, 32, 0)
    --love.graphics.rectangle("fill", flame.x + size / 4, flame.y + size / 4, size, size)
  --end
  -- Player Flame --

  -- Player --
  love.graphics.setColor(1, 1, 1)
  drawPlayerSprite(images.player, player)
  -- Player --

  -- Enemies --
  love.graphics.setColor(0.25, 0.35, 0.5)

  --love.graphics.setColor(0.65, 0, 0)
  love.graphics.setColor(1, 0.5, 0.5)
  for i = 0, enemiesNumber - 1 do
    --love.graphics.rectangle("fill", enemyNewPos[i][1], enemyNewPos[i][2], 32, 32)

    local spriteNum = math.floor(animations.fire.currentTime / animations.fire.duration * #animations.fire.quads) + 1

    if animations.fire.quads[spriteNum] == nil then
      spriteNum = 1
    end

    newPosX = enemyNewPos[i][1] - map(flameSize, 0, 1.5, 0, 25)
    newPosY = enemyNewPos[i][2] - map(flameSize, 0, 1.5, 0, 25)

    love.graphics.draw(animations.fire.spriteSheet, animations.fire.quads[spriteNum], newPosX + 16, newPosY + 12, 0, flameSize)
  end
  -- Enemies --

  -- Walls --
  love.graphics.setColor(0.15, 0.35, 0.15)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end
  -- Walls --

  -- Lights Out / Black Screen --
  if lightsOut then
    love.graphics.clear(0, 0, 0)
  end
  -- Lights Out / Black Screen --

  -- Level Display --
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Level: ", 15, 0, 0, 2, 2)
  love.graphics.print(level, 85, 0, 0, 2, 2)
  -- Level Display --

  if paused then
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Paused", 300, 25, 0, 5, 5)
  end
end
-- Main Draw Function --
--- Drawing ---

-- Play Again Button Mouse Function --
function love.mousepressed(x, y, button, istouch, presses)
  if gameOver then
    if x > 250 and x < 600 then
      if y > 350 and y < 425 then
        enemiesToSpawn = 0
        gameOver = false
        lightsOut = false
        secondsToWait = 5
        seconds = 5
        player.x = 384
        player.y = 284
        level = 0

        positionSet = false
        HandleEnemies()

        for flame = 1, maxFlames do
          if flames[flame] ~= nil then
            flames[flame] = nil
          end
          fireEnemyNewPos[flame] = nil
        end

        GameStart()
      end
    end
  end
end
-- Play Again Button Mouse Function --
