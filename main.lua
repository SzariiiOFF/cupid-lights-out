-- Window Size --
local WIDTH, HEIGHT = 800, 600

local player = { x = 384, y = 284, w = 32, h = 32, speed = 200 }

local enemyNewPos = {}
local enemiesNumber = 0
local images = {}

local lightsOut = false
local secondsToWait = 5
local seconds = 5
local lightsOutSeconds = 0.5
local positionSet = false

local level = 0

local gameOver = false

local enemiesToSpawn = 2

local musicSource
local lightAudioSource

local walls =
{
  {x = 0, y = 0, w = WIDTH, h = 40},
  {x = 0, y = HEIGHT - 40, w = WIDTH, h = 40},
  {x = 0, y = 0, w = 40, h = HEIGHT},
  {x = WIDTH - 40, y = 0, w = 40, h = HEIGHT},
}

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/player.png")

  musicSource = love.audio.newSource("music/song.wav", "static")
  musicSource:setLooping(true)
  musicSource:setVolume(0.5)
  lightAudioSource = love.audio.newSource("sfx/lightFlicking.wav", "stream")

  math.randomseed(os.time())
end

local function drawSprite(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  love.graphics.draw(image, box.x, box.y, 0, scaleX, scaleY)
end

local function hitsWall(box)
  for _, wall in ipairs(walls) do
    if box.x < wall.x + wall.w and wall.x < box.x + box.w and box.y < wall.y + wall.h and wall.y < box.y + box.h then
      return true
    end
  end
  return false
end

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

function love.mousepressed(x, y, button, istouch, presses)
  if gameOver then
    if x > 250 and x < 600 then
      if y > 350 and y < 425 then
        enemiesToSpawn = 2
        gameOver = false
        player.x = 384
        player.y = 284
        level = 0
      end
    end
  end
end

function love.update(dt)
  if gameOver then
    if musicSource:isPlaying() then
      love.audio.stop(musicSource)
    end

    return
  end

  if not musicSource:isPlaying() then
    love.audio.play(musicSource)
  end

  local dx, dy = 0, 0

  if love.keyboard.isDown("a") then dx = -player.speed * dt end
  if love.keyboard.isDown("d") then dx = player.speed * dt end
  if love.keyboard.isDown("w") then dy = -player.speed * dt end
  if love.keyboard.isDown("s") then dy = player.speed * dt end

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

  if level < 3 then
    lightsOutSeconds = 0.5
    secondsToWait = 5
    enemiesToSpawn = 2
  elseif level >= 3 and level <= 5 then
    lightsOutSeconds = 0.5
    secondsToWait = 4
    enemiesToSpawn = 3
  elseif level >= 5 and level <= 8 then
    lightsOutSeconds = 0.5
    secondsToWait = 3
    enemiesToSpawn = 4
  elseif level >= 8 and level <= 11 then
    lightsOutSeconds = 0.5
    secondsToWait = 2
    enemiesToSpawn = 5
  elseif level >= 11 and level <= 17 then
    lightsOutSeconds = 0.45
    secondsToWait = 2
    enemiesToSpawn = 7
  elseif level >= 17 and level <= 25 then
    lightsOutSeconds = 0.45
    secondsToWait = 1.5
    enemiesToSpawn = 7
  elseif level >= 25 and level <= 35 then
    lightsOutSeconds = 0.4
    secondsToWait = 1
    enemiesToSpawn = 10
  elseif level >= 35 and level <= 50 then
    lightsOutSeconds = 0.4
    secondsToWait = 0.75
    enemiesToSpawn = 15
  else
    lightsOutSeconds = 0.25
    secondsToWait = 0.5
    enemiesToSpawn = 25
  end

  player.x = player.x + dx
  if hitsWall(player) then
    player.x = player.x - dx
  end

  player.y = player.y + dy
  if hitsWall(player) then
    player.y = player.y - dy
  end

  if not positionSet then
    local num = 0
    for i = 0, enemiesToSpawn - 1 do
      randomX = math.random(40, WIDTH - 80)
      randomY = math.random(40, HEIGHT - 80)
      enemyNewPos[num] = {randomX, randomY}
      positionSet = true
      num = num + 1
    end
    enemiesNumber = num
  end

  if lightsOut then
    if checkForHit(player) then
      gameOver = true
    end
  end
end

function love.draw()
  love.graphics.clear(0.55, 0.5, 0.7)

  if gameOver then
    love.graphics.clear(0, 0, 0)
    love.graphics.setColor(0.65, 0, 0)
    love.graphics.print("Game Over", 250, 200, 0, 5, 5)
    love.graphics.setColor(0.1, 0.4, 0.25)
    love.graphics.rectangle("fill", 250, 350, 350, 75)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Play again", 330, 360, 0, 3, 3)
    return
  end

  -- Walls --
  love.graphics.setColor(0.25, 0.25, 0.25)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end
  -- Walls --

  -- Player --
  love.graphics.setColor(1, 0.35, 0.5)
  drawSprite(images.player, player)
  -- Player --

  -- Level Display --
  love.graphics.print("Level: ", 300, 0, 0, 2, 2)
  love.graphics.print(level, 375, 0, 0, 2, 2)
  -- Level Display --

  -- Enemies --
  love.graphics.setColor(0.25, 0.35, 0.5)

  love.graphics.setColor(0.65, 0, 0)
  for i = 0, enemiesNumber - 1 do
    love.graphics.rectangle("fill", enemyNewPos[i][1], enemyNewPos[i][2], 32, 32)
  end
  -- Enemies --

  if lightsOut then
    love.graphics.clear(0, 0, 0)
  end
end
