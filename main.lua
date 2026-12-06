function love.load()
  elevatorLayer = {visible = true};
  wallsLayer = {visible = true};
  shaftBackground = {visible = true};
  screenWidth = 320;
  screenHeight = 180;

  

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
