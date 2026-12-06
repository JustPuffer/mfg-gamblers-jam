state = require("state");

function sign(n)
	return n < 0 and -1 or n > 0 and 1 or 0
end


function love.load()
  player = {x = 160, y = 0, hsp = 0, vsp = 0, state = "idle", spd = 1, moveDir = 0, touchingGround = false, jumpStr = -1.5};

  elevatorLayer = {visible = true};
  wallsLayer = {visible = true};
  shaftBackground = {visible = true};
  screenWidth = 320;
  screenHeight = 180;
  gravConst = 0.03;

  

  --fullscreen
  love.window.setMode(screenWidth, screenHeight, {fullscreen = true, fullscreentype = "desktop"}); 
  --make upscaling not look shit
  love.graphics.setDefaultFilter("nearest", "nearest");
   --create canvas for upscaling
  gameCanvas = love.graphics.newCanvas(screenWidth, screenHeight);
  --images
  elevatorImg = love.graphics.newImage("elevator.png");
  wallsImg = love.graphics.newImage("walls.png");
  shaftBgImg = love.graphics.newImage("bgShaft.png");
  player.drawnImg = love.graphics.newImage("tempPlayer.png");
  
  --walls scrolling
  scrollY = 0;
  baseScrollSpd = 1;
  scrollSpd = baseScrollSpd;
  wallsHeight = wallsImg:getHeight();

  --screen shake
  shaking = false;
  shakeIntensity = 10;
  shakeTime = 0;

end

function love.update(dt)
  local _right = love.keyboard.isDown("d") and 1 or 0;
  local _left = love.keyboard.isDown("a") and 1 or 0;
  local _jumpPress = love.keyboard.isDown("space") and 1 or 0;
  
  player.moveDir = _right - _left;
  player.hsp = player.moveDir * player.spd;

  if (_jumpPress == 1) and player.touchingGround then
    player.vsp = player.jumpStr;
    player.touchingGround = false;
  end 
  
  --apply physics
  player.vsp = player.vsp + gravConst;
 
  player.x = player.x + player.hsp;
  if player.x > (screenWidth - 16) then
    player.x = screenWidth - 16;
    player.hsp = 0;
  elseif player.x < 16 then
    player.x = 16;
    player.hsp = 0;
  end 

  player.y = player.y + player.vsp;
  local groundY = (screenHeight / 2) -4;
  if player.y >= groundY then
    player.y = groundY;
    player.vsp = 0;
    player.touchingGround = true;
  else 
    player.touchingGround = false;
  end

  state.update(player);

  scrollY = scrollY + scrollSpd;

  if scrollY >= wallsHeight then
    scrollY = scrollY - wallsHeight;
  end

  if shaking then
    shakeTime = shakeTime - dt;
    if shakeTime <= 0 then
      shaking = false;
      shakeTime = 0;
    end
  end

  if love.math.random(300) == 67 then
    shaking = true;
    shakeTime = 0.25;
  end 
end

function love.draw()
  --draw to canvas
  love.graphics.setCanvas(gameCanvas);
  love.graphics.clear();

  if shaftBackground.visible then
    love.graphics.draw(shaftBgImg, 0, 0);
  end 

  if wallsLayer.visible then
    love.graphics.draw(wallsImg, 0, math.floor(scrollY - wallsHeight));
    --second copy of walls
    love.graphics.draw(wallsImg, 0, math.floor(scrollY));
  end

  if elevatorLayer.visible then
    love.graphics.draw(elevatorImg, screenWidth/2, screenHeight/2 - 32, 0, 1, 1, elevatorImg:getWidth()/2, elevatorImg:getHeight()/2);
    love.graphics.draw(player.drawnImg, player.x, player.y, 0, 1, 1, player.drawnImg:getWidth()/2, player.drawnImg:getWidth()/2);
  end

   

  --end canvas drawing
  love.graphics.setCanvas();

  --upscaling
  local windowWidth, windowHeight = love.graphics.getDimensions();
  local scaleX = windowWidth / screenWidth;
  local scaleY = windowHeight / screenHeight;
  
  local appliedShakingX = 0;
  local appliedShakingY = 0;
  if shaking then
    appliedShakingX = shakeIntensity * love.math.random();
    appliedShakingY = shakeIntensity * love.math.random();
  end 
  love.graphics.draw(gameCanvas, appliedShakingX, appliedShakingY, 0, scaleX, scaleY);

end
